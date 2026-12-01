package wger

import (
	"crypto/sha256"
	"fmt"
	"strings"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/training"
)

// RawMuscle models a muscle object returned by wger REST API v2.
type RawMuscle struct {
	ID                int    `json:"id"`
	Name              string `json:"name"`
	NameEN            string `json:"name_en"`
	IsFront           bool   `json:"is_front"`
	ImageURLMain      string `json:"image_url_main"`
	ImageURLSecondary string `json:"image_url_secondary"`
}

// RawEquipment models an equipment object returned by wger REST API v2.
type RawEquipment struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

// RawCategory models an exercise category object returned by wger REST API v2.
type RawCategory struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

// RawImage models an exercise image returned by wger REST API v2.
type RawImage struct {
	ID     int    `json:"id"`
	Image  string `json:"image"`
	IsMain bool   `json:"is_main"`
}

// RawTranslation models a localized exercise translation returned by wger REST API v2.
type RawTranslation struct {
	ID          int    `json:"id"`
	Name        string `json:"name"`
	Description string `json:"description"`
	Language    int    `json:"language"`
}

// RawExerciseInfo models one entry in wger /api/v2/exerciseinfo/.
type RawExerciseInfo struct {
	ID               int              `json:"id"`
	Category         RawCategory      `json:"category"`
	Muscles          []RawMuscle      `json:"muscles"`
	MusclesSecondary []RawMuscle      `json:"muscles_secondary"`
	Equipment        []RawEquipment   `json:"equipment"`
	Images           []RawImage       `json:"images"`
	Translations     []RawTranslation `json:"translations"`
}

// DeterministicWgerUUID derives a stable RFC 4122 UUID from a wger_id using SHA-256.
func DeterministicWgerUUID(wgerID int) uuid.UUID {
	sum := sha256.Sum256([]byte(fmt.Sprintf("iron-wger-exercise:%d", wgerID)))
	var id uuid.UUID
	copy(id[:], sum[:16])
	id[6] = (id[6] & 0x0f) | 0x40
	id[8] = (id[8] & 0x3f) | 0x80
	return id
}

// NormalizeExercise maps a raw wger exerciseinfo entry into IRON's normalized catalog structure.
// Returns (zero, false) if wger_id <= 0 or neither ES nor EN name is available.
func NormalizeExercise(raw RawExerciseInfo) (training.WgerExerciseUpsert, bool) {
	if raw.ID <= 0 {
		return training.WgerExerciseUpsert{}, false
	}

	var nameES, descES, nameEN, descEN string
	for _, tr := range raw.Translations {
		trName := strings.TrimSpace(tr.Name)
		if trName == "" {
			continue
		}
		switch tr.Language {
		case 4: // Spanish in wger
			if nameES == "" {
				nameES = truncateRunes(trName, 120)
				descES = SanitizeDescription(tr.Description)
			}
		case 2: // English in wger
			if nameEN == "" {
				nameEN = truncateRunes(trName, 120)
				descEN = SanitizeDescription(tr.Description)
			}
		}
	}

	if nameES == "" && nameEN == "" {
		return training.WgerExerciseUpsert{}, false
	}

	canonicalName := nameES
	if canonicalName == "" {
		canonicalName = nameEN
	}

	var nameESPtr, nameENPtr *string
	if nameES != "" {
		v := nameES
		nameESPtr = &v
	}
	if nameEN != "" {
		v := nameEN
		nameENPtr = &v
	}

	notesStr := descES
	if notesStr == "" {
		notesStr = descEN
	}
	var notesPtr *string
	if notesStr != "" {
		notesPtr = &notesStr
	}

	cat := mapCategory(raw.Category)
	equip := mapEquipment(raw.Equipment)
	primaryMuscle := mapPrimaryMuscle(raw.Muscles, cat)
	secondary := mapSecondaryMuscles(raw.Muscles, raw.MusclesSecondary, primaryMuscle)
	frontZones, backZones := mapAnatomyZones(raw.Muscles, raw.MusclesSecondary, primaryMuscle, secondary)
	tracking := mapTrackingType(cat, equip)

	visualRefs, mainImg := collectVisualRefs(raw.Images, raw.Muscles, raw.MusclesSecondary)

	return training.WgerExerciseUpsert{
		ID:                DeterministicWgerUUID(raw.ID),
		WgerID:            int32(raw.ID), //nolint:gosec // positive wger id
		Name:              canonicalName,
		NameES:            nameESPtr,
		NameEN:            nameENPtr,
		Category:          cat,
		Equipment:         equip,
		PrimaryMuscle:     primaryMuscle,
		SecondaryMuscles:  secondary,
		FrontAnatomyZones: frontZones,
		BackAnatomyZones:  backZones,
		TrackingType:      tracking,
		Notes:             notesPtr,
		CachedImagePath:   mainImg,
		VisualRefs:        visualRefs,
	}, true
}

func truncateRunes(s string, max int) string {
	r := []rune(strings.TrimSpace(s))
	if len(r) <= max {
		return string(r)
	}
	return strings.TrimSpace(string(r[:max]))
}

func mapCategory(c RawCategory) string {
	switch c.ID {
	case 11:
		return "chest"
	case 12:
		return "back"
	case 9:
		return "legs"
	case 13:
		return "shoulders"
	case 8:
		return "arms"
	case 10:
		return "core"
	case 14:
		return "calves"
	case 15:
		return "cardio"
	}
	n := strings.ToLower(strings.TrimSpace(c.Name))
	switch {
	case strings.Contains(n, "chest") || strings.Contains(n, "pecho"):
		return "chest"
	case strings.Contains(n, "back") || strings.Contains(n, "espalda"):
		return "back"
	case strings.Contains(n, "leg") || strings.Contains(n, "pierna"):
		return "legs"
	case strings.Contains(n, "shoulder") || strings.Contains(n, "hombro"):
		return "shoulders"
	case strings.Contains(n, "arm") || strings.Contains(n, "brazo"):
		return "arms"
	case strings.Contains(n, "abs") || strings.Contains(n, "core"):
		return "core"
	case strings.Contains(n, "calves") || strings.Contains(n, "gemelo"):
		return "calves"
	case strings.Contains(n, "cardio"):
		return "cardio"
	default:
		return "other"
	}
}

func mapEquipment(items []RawEquipment) string {
	for _, eq := range items {
		switch eq.ID {
		case 3:
			return "dumbbells"
		case 1, 2:
			return "barbell"
		case 10:
			return "kettlebell"
		case 4, 6, 7:
			return "bodyweight"
		}
		n := strings.ToLower(eq.Name)
		switch {
		case strings.Contains(n, "dumbbell") || strings.Contains(n, "mancuerna"):
			return "dumbbells"
		case strings.Contains(n, "barbell") || strings.Contains(n, "sz-bar") || strings.Contains(n, "barra"):
			return "barbell"
		case strings.Contains(n, "cable") || strings.Contains(n, "polea"):
			return "cable"
		case strings.Contains(n, "machine") || strings.Contains(n, "máquina") || strings.Contains(n, "smith"):
			return "machine"
		case strings.Contains(n, "kettlebell") || strings.Contains(n, "pesa rusa"):
			return "kettlebell"
		case strings.Contains(n, "bodyweight") || strings.Contains(n, "none") || strings.Contains(n, "pull-up"):
			return "bodyweight"
		}
	}
	if len(items) == 0 {
		return "bodyweight"
	}
	return "other"
}

func mapMuscleGroup(m RawMuscle) (string, bool) {
	switch m.ID {
	case 4:
		return "chest", true
	case 9, 12:
		return "back", true
	case 10:
		return "quads", true
	case 11:
		return "hamstrings", true
	case 8:
		return "glutes", true
	case 7, 15:
		return "legs", true
	case 2:
		return "shoulders", true
	case 1, 13:
		return "biceps", true
	case 5:
		return "triceps", true
	case 3, 6, 14:
		return "core", true
	}
	n := strings.ToLower(m.NameEN + " " + m.Name)
	switch {
	case strings.Contains(n, "pector") || strings.Contains(n, "chest"):
		return "chest", true
	case strings.Contains(n, "lat") || strings.Contains(n, "trap") || strings.Contains(n, "rhomboid") || strings.Contains(n, "back"):
		return "back", true
	case strings.Contains(n, "quad"):
		return "quads", true
	case strings.Contains(n, "hamstring") || strings.Contains(n, "biceps femoris"):
		return "hamstrings", true
	case strings.Contains(n, "glut"):
		return "glutes", true
	case strings.Contains(n, "deltoid") || strings.Contains(n, "shoulder"):
		return "shoulders", true
	case strings.Contains(n, "bicep") || strings.Contains(n, "brachialis"):
		return "biceps", true
	case strings.Contains(n, "tricep"):
		return "triceps", true
	case strings.Contains(n, "abdomin") || strings.Contains(n, "obliq") || strings.Contains(n, "serratus") || strings.Contains(n, "core"):
		return "core", true
	case strings.Contains(n, "calf") || strings.Contains(n, "gastroc") || strings.Contains(n, "soleus") || strings.Contains(n, "leg"):
		return "legs", true
	default:
		return "", false
	}
}

func mapPrimaryMuscle(muscles []RawMuscle, category string) string {
	for _, m := range muscles {
		if grp, ok := mapMuscleGroup(m); ok {
			return grp
		}
	}
	switch category {
	case "chest", "back", "legs", "shoulders", "arms", "core":
		return category
	case "calves":
		return "legs"
	default:
		return "core"
	}
}

func mapSecondaryMuscles(primaryRaw, secondaryRaw []RawMuscle, primaryGroup string) []string {
	seen := map[string]struct{}{primaryGroup: {}}
	out := make([]string, 0)
	add := func(raws []RawMuscle) {
		for _, m := range raws {
			if grp, ok := mapMuscleGroup(m); ok {
				if _, exists := seen[grp]; !exists {
					seen[grp] = struct{}{}
					out = append(out, grp)
				}
			}
		}
	}
	add(primaryRaw)
	add(secondaryRaw)
	return out
}

func mapAnatomyZones(primaryRaw, secondaryRaw []RawMuscle, primaryGroup string, secondary []string) (front, back []string) {
	frontSet := make(map[string]struct{})
	backSet := make(map[string]struct{})

	addMuscle := func(m RawMuscle) {
		switch m.ID {
		case 4:
			frontSet["chest"] = struct{}{}
		case 2:
			frontSet["front_delts"] = struct{}{}
			backSet["rear_delts"] = struct{}{}
		case 1, 13:
			frontSet["biceps"] = struct{}{}
		case 5:
			backSet["triceps"] = struct{}{}
		case 6, 3:
			frontSet["abs"] = struct{}{}
		case 14:
			frontSet["obliques"] = struct{}{}
		case 10:
			frontSet["quads"] = struct{}{}
		case 12, 9:
			backSet["lats"] = struct{}{}
			backSet["upper_back"] = struct{}{}
		case 8:
			backSet["glutes"] = struct{}{}
		case 11:
			backSet["hamstrings"] = struct{}{}
		case 7, 15:
			backSet["calves"] = struct{}{}
		}
	}

	for _, m := range primaryRaw {
		addMuscle(m)
	}
	for _, m := range secondaryRaw {
		addMuscle(m)
	}

	addGroupFallback := func(grp string) {
		switch grp {
		case "chest":
			frontSet["chest"] = struct{}{}
		case "shoulders":
			frontSet["front_delts"] = struct{}{}
			backSet["rear_delts"] = struct{}{}
		case "arms":
			frontSet["biceps"] = struct{}{}
			backSet["triceps"] = struct{}{}
		case "biceps":
			frontSet["biceps"] = struct{}{}
		case "triceps":
			backSet["triceps"] = struct{}{}
		case "core":
			frontSet["abs"] = struct{}{}
		case "back":
			backSet["lats"] = struct{}{}
			backSet["upper_back"] = struct{}{}
		case "quads":
			frontSet["quads"] = struct{}{}
		case "hamstrings":
			backSet["hamstrings"] = struct{}{}
		case "glutes":
			backSet["glutes"] = struct{}{}
		case "legs":
			frontSet["quads"] = struct{}{}
			backSet["hamstrings"] = struct{}{}
			backSet["calves"] = struct{}{}
		}
	}

	if len(frontSet) == 0 && len(backSet) == 0 {
		addGroupFallback(primaryGroup)
		for _, grp := range secondary {
			addGroupFallback(grp)
		}
	}

	return mapKeysSorted(frontSet), mapKeysSorted(backSet)
}

func mapKeysSorted(m map[string]struct{}) []string {
	out := make([]string, 0, len(m))
	for k := range m {
		out = append(out, k)
	}
	// Deterministic order without importing sort just for small slices
	for i := 0; i < len(out); i++ {
		for j := i + 1; j < len(out); j++ {
			if out[j] < out[i] {
				out[i], out[j] = out[j], out[i]
			}
		}
	}
	return out
}

func mapTrackingType(category, equipment string) string {
	if category == "cardio" {
		return "duration"
	}
	if equipment == "bodyweight" {
		return "reps_only"
	}
	return "weight_reps"
}

func collectVisualRefs(images []RawImage, primaryRaw, secondaryRaw []RawMuscle) (refs []string, mainImg *string) {
	seen := make(map[string]struct{})
	refs = make([]string, 0)
	addRef := func(ref string) {
		trimmed := strings.TrimSpace(ref)
		if trimmed == "" {
			return
		}
		if _, exists := seen[trimmed]; !exists {
			seen[trimmed] = struct{}{}
			refs = append(refs, trimmed)
		}
	}

	for _, img := range images {
		addRef(img.Image)
		if img.IsMain && mainImg == nil && strings.TrimSpace(img.Image) != "" {
			v := strings.TrimSpace(img.Image)
			mainImg = &v
		}
	}
	if mainImg == nil && len(images) > 0 && strings.TrimSpace(images[0].Image) != "" {
		v := strings.TrimSpace(images[0].Image)
		mainImg = &v
	}

	for _, m := range primaryRaw {
		addRef(m.ImageURLMain)
	}
	for _, m := range secondaryRaw {
		addRef(m.ImageURLSecondary)
	}
	return refs, mainImg
}
