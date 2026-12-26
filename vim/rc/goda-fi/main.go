// Command goda-fi is the configuration of goda-fi.vim.
package main

import (
	"context"
	"encoding/json"

	"github.com/Shougo/goda-fi-ext/ext/column/filename"
	"github.com/Shougo/goda-fi-ext/ext/filter/converterhldir"
	"github.com/Shougo/goda-fi-ext/ext/filter/matchersubstring"
	kindfile "github.com/Shougo/goda-fi-ext/ext/kind/file"
	"github.com/Shougo/goda-fi-ext/ext/kind/url"
	"github.com/Shougo/goda-fi-ext/ext/kind/word"
	"github.com/Shougo/goda-fi-ext/ext/source/buffer"
	"github.com/Shougo/goda-fi-ext/ext/source/file"
	"github.com/Shougo/goda-fi-ext/ext/source/fileexternal"
	"github.com/Shougo/goda-fi-ext/ext/source/fileold"
	"github.com/Shougo/goda-fi-ext/ext/source/filepoint"
	"github.com/Shougo/goda-fi-ext/ext/source/rg"
	"github.com/Shougo/goda-fi-ui-ff.vim/ui/ff"
	"github.com/Shougo/goda-fi-ui-filer.vim/ui/filer"
	"github.com/Shougo/goda-fi.vim/fi"
	"github.com/Shougo/goda-pm-ext/ext/fi/pmfi"
	"github.com/Shougo/goda.vim/sdk"
)

func main() {
	newBuilder().Main()
}

func newBuilder() *fi.Builder {
	b := fi.New()

	// The params of the UIs are uiParams below: those of New take a zero
	// field (winCol 0) as the default.
	b.AddUI(ff.New(ff.Params{}))
	b.AddUI(filer.New(filer.Params{}))

	b.AddSource(file.New(file.Params{}))
	b.AddSource(fileold.New())
	b.AddSource(buffer.New())
	b.AddSource(filepoint.New())
	b.AddSource(rg.New(rg.Params{
		Args: []string{"--column", "--no-heading", "--json"},
	}))
	b.AddSource(pmfi.New(pmfi.Params{}))
	b.AddSourceAs("filegit", fileexternal.New(fileexternal.Params{
		Cmd: []string{"git", "ls-files", "-co", "--exclude-standard"},
	}))
	b.AddSource(uiSelectSource{})
	b.AddSource(clipSource{})
	b.AddSource(cliphistSource{})
	b.AddSource(campSummariesSource{})
	b.AddSource(recentDirSource{})

	b.AddFilter(matchersubstring.New(matchersubstring.Params{
		HighlightMatched: "Search",
	}))
	b.AddFilter(converterhldir.New(converterhldir.Params{}))

	b.AddKind(kindfile.New(kindfile.Params{}))
	b.AddKind(word.New())
	b.AddKind(url.New(url.Params{}))
	b.AddKind(uiSelectKind{})
	b.AddKind(cliphistKind{})

	b.AddColumn(filename.New(filename.DefaultParams()))

	b.AddKindAction("file", "filer", fi.Action{
		Description: "start goda-fi-ui-filer from the path.",
		Run:         filerAction,
	})
	b.AddKindAction("file", "tcd", fi.Action{
		Description: ":tcd to the directory of the item.",
		Run:         tcdAction,
	})
	b.AddKindAction("file", "grep", fi.Action{
		Description: "Grep from the path.",
		Run:         grepAction,
	})

	preview := fi.Params{"name": "preview"}
	b.PatchGlobal(fi.Options{
		UI: "ff",
		SourceOptions: map[string]fi.SourceOptions{
			"_": {
				IgnoreCase: new(true),
				Matchers:   []string{"matchersubstring"},
			},
			"file": {
				Columns: []string{"filename"},
			},
			"fileold": {
				Converters: []string{"converterhldir"},
			},
			// The input is rg's pattern when the source is volatile.
			"rg": {
				Matchers: []string{},
			},
			"recentdir": {
				Converters:    []string{"converterhldir"},
				DefaultAction: "tcd",
			},
		},
		KindOptions: map[string]fi.KindOptions{
			"file":     {DefaultAction: "open"},
			"word":     {DefaultAction: "append"},
			"url":      {DefaultAction: "browse"},
			"uiselect": {DefaultAction: "select"},
			"cliphist": {DefaultAction: "append"},
		},
		ActionOptions: map[string]fi.ActionOptions{
			"narrow": {Quit: new(false)},
			// ui_select.lua closes the UI.
			"select": {Quit: new(false)},
		},
		UIParams: map[string]fi.Params{
			"ff": {
				"split":           "floating",
				"winWidth":        "&columns / 2",
				"winHeight":       "&lines / 2",
				"winRow":          "&lines - eval(uiParams.winHeight)",
				"winCol":          0,
				"previewFloating": true,
				"previewSplit":    "vertical",
				"previewWidth":    "&columns - eval(uiParams.winWidth)",
				"previewHeight":   "eval(uiParams.winHeight)",
				"previewCol":      "eval(uiParams.winWidth)",
				"autoAction":      preview,
				"startAutoAction": true,
				"onPreview":       "GodaFiOnPreview",
			},
			"filer": {
				"split":                 "floating",
				"sort":                  "filename",
				"winRow":                "(&lines - eval(uiParams.winHeight)) / 2",
				"winWidth":              "&columns - 8",
				"winHeight":             "&lines - 8",
				"floatingBorder":        "double",
				"sortTreesFirst":        true,
				"previewFloating":       true,
				"previewSplit":          "vertical",
				"previewWidth":          "eval(uiParams.winWidth) / 2",
				"previewHeight":         "eval(uiParams.winHeight)",
				"previewRow":            "(&lines - eval(uiParams.winHeight)) / 2",
				"previewCol":            "eval(uiParams.winCol) + eval(uiParams.winWidth) - eval(uiParams.previewWidth)",
				"previewFloatingBorder": "double",
				"autoAction":            preview,
				"startAutoAction":       true,
				"onPreview":             "GodaFiOnPreview",
			},
		},
	})

	return b
}

// actionPath is the path of the action data of a file item.
func actionPath(item fi.Item) (string, error) {
	data, err := json.Marshal(item.Action)
	if err != nil {
		return "", err
	}
	var a struct {
		Path string `json:"path"`
	}
	err = json.Unmarshal(data, &a)
	return a.Path, err
}

func filerAction(ctx context.Context, h sdk.Host, a fi.ActionArgs) (fi.ActionResult, error) {
	if len(a.Items) == 0 {
		return fi.ActionResult{}, nil
	}
	path, err := actionPath(a.Items[0])
	if err != nil {
		return fi.ActionResult{}, err
	}
	_, err = h.Call(ctx, "goda_fi#start", map[string]any{
		"ui":   "filer",
		"name": a.Options.Name,
		"sources": []any{map[string]any{
			"name":    "file",
			"options": map[string]any{"path": path},
		}},
	})
	return fi.ActionResult{}, err
}

func grepAction(ctx context.Context, h sdk.Host, a fi.ActionArgs) (fi.ActionResult, error) {
	paths := []string{}
	for _, item := range a.Items {
		path, err := actionPath(item)
		if err != nil {
			return fi.ActionResult{}, err
		}
		paths = append(paths, path)
	}
	input, err := h.Call(ctx, "input", "Pattern: ")
	if err != nil {
		return fi.ActionResult{}, err
	}
	_, err = h.Call(ctx, "goda_fi#start", map[string]any{
		"name": a.Options.Name,
		"sources": []any{map[string]any{
			"name": "rg",
			"params": map[string]any{
				"paths": paths,
				"input": input,
			},
		}},
	})
	return fi.ActionResult{}, err
}
