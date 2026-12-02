package platform_test

import (
	"os"
	"path/filepath"
	"strings"
	"testing"

	"gopkg.in/yaml.v3"
)

func TestOpenAPI31ContractIntegrity(t *testing.T) {
	contractPath := filepath.Clean(filepath.Join("..", "..", "..", "contracts", "openapi.yaml"))
	raw, err := os.ReadFile(contractPath)
	if err != nil {
		t.Fatalf("read openapi.yaml at %s: %v", contractPath, err)
	}

	var rootNode yaml.Node
	if err := yaml.Unmarshal(raw, &rootNode); err != nil {
		t.Fatalf("invalid YAML syntax in openapi.yaml: %v", err)
	}
	assertNoDuplicateYAMLKeys(t, &rootNode, "$")

	var doc map[string]any
	if err := yaml.Unmarshal(raw, &doc); err != nil {
		t.Fatalf("decode openapi.yaml map: %v", err)
	}

	if version, ok := doc["openapi"].(string); !ok || version != "3.1.0" {
		t.Fatalf("expected openapi 3.1.0, got %v", doc["openapi"])
	}

	paths, ok := doc["paths"].(map[string]any)
	if !ok || len(paths) == 0 {
		t.Fatal("expected non-empty paths object in openapi.yaml")
	}

	requiredPaths := []string{
		"/health",
		"/auth/register",
		"/auth/login",
		"/auth/refresh",
		"/auth/logout",
		"/auth/oauth",
		"/auth/oauth/google",
		"/auth/oauth/apple",
		"/auth/forgot-password",
		"/auth/reset-password",
		"/users/me",
		"/users/me/handle",
		"/users/handles/availability",
		"/users/me/meal-slots",
		"/users/me/goals",
		"/users/me/weights",
		"/users/me/preferences",
		"/sync/push",
		"/sync/pull",
		"/nutrition/foods/search",
		"/nutrition/foods/catalog",
		"/nutrition/foods/barcode/{barcode}",
		"/nutrition/foods",
		"/nutrition/recipes",
		"/nutrition/diary",
		"/nutrition/water/logs",
		"/training/exercises",
		"/training/exercises/catalog",
		"/training/plans",
		"/training/workouts",
		"/training/sessions",
		"/training/stats/heatmap",
		"/social/feed",
		"/social/posts/{postId}",
		"/social/posts/{postId}/likes",
		"/social/posts/{postId}/comments",
		"/social/posts/{postId}/clone-routine",
		"/social/athletes/{handle}/follow",
	}

	for _, p := range requiredPaths {
		if _, exists := paths[p]; !exists {
			t.Errorf("missing required OpenAPI path %q", p)
		}
	}

	walkAndValidateRefs(t, doc, doc)
}

func assertNoDuplicateYAMLKeys(t *testing.T, node *yaml.Node, path string) {
	t.Helper()
	if node == nil {
		return
	}
	if node.Kind == yaml.MappingNode {
		seen := make(map[string]struct{}, len(node.Content)/2)
		for i := 0; i < len(node.Content); i += 2 {
			k := node.Content[i].Value
			v := node.Content[i+1]
			if _, dup := seen[k]; dup {
				t.Fatalf("duplicate YAML key %q at %s", k, path)
			}
			seen[k] = struct{}{}
			assertNoDuplicateYAMLKeys(t, v, path+"."+k)
		}
		return
	}
	for _, child := range node.Content {
		assertNoDuplicateYAMLKeys(t, child, path)
	}
}

func walkAndValidateRefs(t *testing.T, root map[string]any, cur any) {
	t.Helper()
	switch typed := cur.(type) {
	case map[string]any:
		if refVal, hasRef := typed["$ref"]; hasRef {
			refStr, ok := refVal.(string)
			if !ok || !strings.HasPrefix(refStr, "#/") {
				t.Fatalf("invalid $ref %v", refVal)
			}
			target := any(root)
			for _, seg := range strings.Split(strings.TrimPrefix(refStr, "#/"), "/") {
				m, isMap := target.(map[string]any)
				if !isMap {
					t.Fatalf("unresolvable $ref %q at segment %q", refStr, seg)
				}
				next, exists := m[seg]
				if !exists {
					t.Fatalf("broken $ref %q: missing %q", refStr, seg)
				}
				target = next
			}
		}
		for _, v := range typed {
			walkAndValidateRefs(t, root, v)
		}
	case []any:
		for _, elem := range typed {
			walkAndValidateRefs(t, root, elem)
		}
	}
}
