package wger

import (
	"html"
	"regexp"
	"strings"
)

var (
	blockCloseRe = regexp.MustCompile(`(?i)<\s*/\s*(p|div|li|h[1-6]|tr)\s*>|<\s*br\s*/?\s*>`)
	listItemRe   = regexp.MustCompile(`(?i)<\s*li[^>]*>`)
	htmlTagRe    = regexp.MustCompile(`<[^>]*>`)
	multiSpaceRe = regexp.MustCompile(`[ \t\r\f\v]+`)
	multiNLRe    = regexp.MustCompile(`\n{3,}`)
)

// SanitizeDescription strips HTML markup from wger exercise descriptions, decodes entities,
// normalizes whitespace, and truncates safely to max 1000 UTF-8 runes.
func SanitizeDescription(raw string) string {
	if strings.TrimSpace(raw) == "" {
		return ""
	}
	s := blockCloseRe.ReplaceAllString(raw, "\n")
	s = listItemRe.ReplaceAllString(s, "- ")
	s = htmlTagRe.ReplaceAllString(s, " ")
	s = html.UnescapeString(s)
	s = strings.ReplaceAll(s, "\u00a0", " ")

	lines := strings.Split(s, "\n")
	cleaned := make([]string, 0, len(lines))
	for _, line := range lines {
		trimmed := strings.TrimSpace(multiSpaceRe.ReplaceAllString(line, " "))
		if trimmed != "" {
			cleaned = append(cleaned, trimmed)
		}
	}
	out := strings.Join(cleaned, "\n")
	out = multiNLRe.ReplaceAllString(out, "\n\n")
	out = strings.TrimSpace(out)

	runes := []rune(out)
	if len(runes) > 1000 {
		out = strings.TrimSpace(string(runes[:997])) + "..."
	}
	return out
}
