package main

import (
	"bufio"
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"slices"
	"strings"

	"github.com/Shougo/goda-fi-ext/ext/kind/url"
	"github.com/Shougo/goda-fi-ext/ext/kind/word"
	"github.com/Shougo/goda-fi.vim/fi"
	"github.com/Shougo/goda.vim/sdk"
)

// {{{ uiselect: vim.ui.select() (lua/ui_select.lua)

type uiSelectSource struct{}

type uiSelectParams struct {
	Items []string `json:"items"`
}

type uiSelectAction struct {
	Index int `json:"index"`
}

func (uiSelectSource) Name() string { return "uiselect" }
func (uiSelectSource) Kind() string { return "uiselect" }

func (uiSelectSource) Gather(_ context.Context, _ sdk.Host, a fi.GatherArgs, emit func([]fi.Item) error) error {
	var p uiSelectParams
	if err := fi.Decode(a.SourceParams, &p); err != nil {
		return err
	}
	items := make([]fi.Item, len(p.Items))
	for i, s := range p.Items {
		items[i] = fi.Item{
			Word:   s,
			Action: uiSelectAction{Index: i + 1},
		}
	}
	return emit(items)
}

type uiSelectKind struct{}

func (uiSelectKind) Name() string { return "uiselect" }

func (uiSelectKind) Actions() map[string]fi.Action {
	return map[string]fi.Action{
		"select": {
			Description: "Choose the item.",
			Run: func(ctx context.Context, h sdk.Host, a fi.ActionArgs) (fi.ActionResult, error) {
				if len(a.Items) == 0 {
					return fi.ActionResult{}, nil
				}
				action, ok := a.Items[0].Action.(uiSelectAction)
				if !ok {
					return fi.ActionResult{}, fmt.Errorf("uiselect: invalid item")
				}
				_, err := h.Call(ctx, "luaeval",
					"require('ui_select').choose(_A)", action.Index)
				return fi.ActionResult{}, err
			},
		},
	}
}

// }}}

// {{{ clip: the texts copied by :Clip (plugin/clip.vim)

type clipSource struct{}

func (clipSource) Name() string { return "clip" }
func (clipSource) Kind() string { return "word" }

func (clipSource) Gather(_ context.Context, _ sdk.Host, _ fi.GatherArgs, emit func([]fi.Item) error) error {
	data, err := os.ReadFile("/tmp/vimclip")
	if os.IsNotExist(err) {
		return nil
	} else if err != nil {
		return err
	}
	var items []fi.Item
	for line := range strings.Lines(string(data)) {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		var text string
		if err := json.Unmarshal([]byte(line), &text); err != nil {
			return err
		}
		items = append(items, fi.Item{
			Word:   text,
			Action: word.ActionData{Text: text},
		})
	}
	slices.Reverse(items)
	return emit(items)
}

// }}}

// {{{ cliphist: the history of cliphist

type cliphistSource struct{}

func (cliphistSource) Name() string { return "cliphist" }
func (cliphistSource) Kind() string { return "cliphist" }

func (cliphistSource) Gather(ctx context.Context, _ sdk.Host, _ fi.GatherArgs, emit func([]fi.Item) error) error {
	out, err := exec.CommandContext(ctx, "cliphist", "list").Output()
	if err != nil {
		return err
	}
	var items []fi.Item
	sc := bufio.NewScanner(bytes.NewReader(out))
	for sc.Scan() {
		line := sc.Text()
		if line == "" {
			continue
		}
		_, display, _ := strings.Cut(line, "\t")
		items = append(items, fi.Item{Word: line, Display: display})
	}
	if err := sc.Err(); err != nil {
		return err
	}
	return emit(items)
}

// cliphistKind decodes the items, and pastes them as the kind word.
type cliphistKind struct{}

func (cliphistKind) Name() string { return "cliphist" }

func (cliphistKind) Actions() map[string]fi.Action {
	actions := map[string]fi.Action{}
	for name, action := range word.New().Actions() {
		actions[name] = fi.Action{
			Description: action.Description,
			Run: func(ctx context.Context, h sdk.Host, a fi.ActionArgs) (fi.ActionResult, error) {
				items := make([]fi.Item, len(a.Items))
				for i, item := range a.Items {
					text, err := exec.CommandContext(ctx, "cliphist", "decode", item.Word).Output()
					if err != nil {
						return fi.ActionResult{}, err
					}
					item.Action = word.ActionData{Text: string(text)}
					items[i] = item
				}
				a.Items = items
				return action.Run(ctx, h, a)
			},
		}
	}
	return actions
}

// }}}

// {{{ camp_summaries: the submissions of cargo-compete (plugin/camp.vim)

type campSummariesSource struct{}

type campSummariesParams struct {
	BinNameOrAlias string `json:"bin_name_or_alias"`
}

func (campSummariesSource) Name() string { return "camp_summaries" }
func (campSummariesSource) Kind() string { return "url" }

func (campSummariesSource) Gather(ctx context.Context, _ sdk.Host, a fi.GatherArgs, emit func([]fi.Item) error) error {
	var p campSummariesParams
	if err := fi.Decode(a.SourceParams, &p); err != nil {
		return err
	}
	args := []string{"compete", "retrieve", "submission-summaries"}
	if p.BinNameOrAlias != "" {
		args = append(args, p.BinNameOrAlias)
	}
	cmd := exec.CommandContext(ctx, "cargo", args...)
	cmd.Dir = a.Context.Cwd
	out, err := cmd.Output()
	if err != nil {
		return err
	}
	var result struct {
		Summaries []struct {
			Task struct {
				DisplayName string `json:"display_name"`
			} `json:"task"`
			Status string `json:"status"`
			Detail string `json:"detail"`
		} `json:"summaries"`
	}
	if err := json.Unmarshal(out, &result); err != nil {
		return err
	}
	items := make([]fi.Item, len(result.Summaries))
	for i, s := range result.Summaries {
		items[i] = fi.Item{
			Word:   s.Task.DisplayName + " | " + s.Status,
			Action: url.ActionData{URL: s.Detail},
		}
	}
	return emit(items)
}

// }}}
