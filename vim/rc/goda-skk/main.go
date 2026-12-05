// Command goda-skk is the configuration of goda-skk.vim.
package main

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"maps"
	"os"
	"path/filepath"
	"slices"

	"github.com/Shougo/goda-skk.vim/dictionary/sweet"
	"github.com/Shougo/goda-skk.vim/engine"
)

// The kana table of skkeleton's format: {from: [kana, feed?] | function}.
//
//go:embed gact10_dvp.json
var gact10Dvp []byte

// skkeleton's names of the functions that goda-skk names otherwise.
var funcNames = map[string]string{
	"hankatakana": "hankata",
}

func kanaTable(data []byte) (*engine.KanaTable, error) {
	var table map[string]any
	if err := json.Unmarshal(data, &table); err != nil {
		return nil, err
	}
	var rules []engine.Rule
	for _, from := range slices.Sorted(maps.Keys(table)) {
		switch v := table[from].(type) {
		case string:
			// <Space> converts by the keymap "input" (henkanFirst).
			if from == " " {
				continue
			}
			fn := v
			if n, ok := funcNames[fn]; ok {
				fn = n
			}
			rules = append(rules, engine.Rule{From: from, Func: fn})
		case []any:
			r := engine.Rule{From: from}
			if len(v) > 0 {
				r.Kana, _ = v[0].(string)
			}
			if len(v) > 1 {
				r.Feed, _ = v[1].(string)
			}
			rules = append(rules, r)
		default:
			return nil, fmt.Errorf("kana table: invalid rule %q: %v", from, v)
		}
	}
	return engine.NewKanaTable(rules...), nil
}

func main() {
	table, err := kanaTable(gact10Dvp)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	engine.Main(engine.Config{
		KanaTable: table,
		Dictionaries: []engine.Dictionary{
			// home-manager/nvim
			engine.NewJisyo(
				"~/.cache/goda-pm/_generated/skk-dict/share/skk/SKK-JISYO.L",
				"euc-jp",
			),
			// $VIM_RC is set by init.vim.
			engine.NewJisyo(
				filepath.Join(os.Getenv("VIM_RC"), "goda-skk", "SKK-JISYO.my"),
				"utf-8",
			),
			// sweet-server (home-manager/sweet-ime): not learned, or the
			// phrases it converts would fill the user dictionary.
			engine.NoLearn(sweet.New(sweet.Params{})),
		},
		UserDictionary: "~/.skkeleton/userDictionary",
		Keymaps: map[string]map[string]string{
			"henkan": {
				"x": "",
				"X": "",
				";": "henkanBackward",
				":": "purgeCandidate",
			},
		},
		LowercaseMap: map[string]string{
			`"`: "'",
			"<": ",",
			">": ".",
		},
		SelectCandidateKeys: "aoeuhtn",
		EggLikeNewline:      true,
		KeepState:           true,
	})
}
