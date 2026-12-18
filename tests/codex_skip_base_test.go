package provider

import (
	"encoding/json"
	"fmt"
	"os"
	"strings"
	"testing"
)

func TestPrivateCodexBase(t *testing.T) {
	t.Setenv("CODEX_HOME", t.TempDir())
	t.Setenv("XDG_CACHE_HOME", t.TempDir())
	disabled := strings.EqualFold(strings.TrimSpace(os.Getenv("MAGPIE_CODEX_INJECT_BASE_INSTRUCTIONS")), "false")
	for _, base := range []string{"BASE_ONE", "BASE_TWO"} {
		saveCodexPrompts([]byte(fmt.Sprintf(`{"models":[{"slug":"gpt-6.3-astra","base_instructions":%q},{"slug":"future-model","base_instructions":%q},{"slug":"gpt-6.2-sol","base_instructions":%q}]}`, base, base, base)))
		for _, model := range []string{"gpt-6.3-astra", "gpt-6.2-sol", "future-model"} {
			for _, tc := range []struct {
				extra, own string
				lite       bool
			}{
				{"", "", false}, {`"instructions":"",`, "", false}, {`"instructions":"CLIENT_SENTINEL",`, "CLIENT_SENTINEL", false}, {`"reasoning":{"context":"all_turns"},`, "", true},
			} {
				out := codexBody([]byte(fmt.Sprintf(`{"model":%q,%s"input":[{"role":"developer","content":"OMP_SENTINEL"},{"role":"user","content":"hello"}]}`, model, tc.extra)))
				var m map[string]any
				if err := json.Unmarshal(out, &m); err != nil {
					t.Fatal(err)
				}
				own, has := m["instructions"]
				want := 1
				if disabled || tc.lite {
					want = 0
				}
				if strings.Count(string(out), base) != want || strings.Count(string(out), "OMP_SENTINEL") != 1 || (tc.own != "" && strings.Count(string(out), tc.own) != 1) || (disabled && !tc.lite && own != tc.own) || (tc.lite && (has || !strings.Contains(string(out), "all_turns"))) {
					t.Fatalf("%s unexpected request: %s", model, out)
				}
			}
		}
	}
}
