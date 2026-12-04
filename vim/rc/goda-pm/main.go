// Command goda-pm is the configuration of goda-pm.vim.
package main

import (
	"context"
	"path/filepath"

	"github.com/Shougo/goda-pm-ext-lazy.vim/ext/lazy"
	"github.com/Shougo/goda-pm-ext/ext/installer"
	"github.com/Shougo/goda-pm-ext/ext/local"
	"github.com/Shougo/goda-pm-ext/ext/protocol/git"
	"github.com/Shougo/goda-pm-ext/ext/toml"
	"github.com/Shougo/goda-pm.vim/pm"
)

func main() {
	b := pm.New()
	b.AddProtocol(git.New())
	b.AddExt(installer.New())
	b.SetConfig(config)
	b.Main()
}

func config(ctx context.Context, c *pm.ConfigArgs) (*pm.ConfigReturn, error) {
	c.Options.InlineVimrcs = []string{
		"$VIM_DIR/settings.vim",
		"$VIM_DIR/mappings.vim",
		"$VIM_DIR/ftrc.vim",
		"$VIM_DIR/nvim.lua",
	}
	c.Options.ExtParams["installer"] = pm.Params{
		"checkDiff":    true,
		"maxProcesses": 5,
	}
	c.Options.Protocols = []string{"git"}

	// The plugins by name: a later one replaces an earlier one.
	recordPlugins := map[string]pm.Plugin{}
	var names []string
	record := func(p pm.Plugin) {
		if _, ok := recordPlugins[p.Name()]; !ok {
			names = append(names, p.Name())
		}
		recordPlugins[p.Name()] = p
	}
	ftplugins := map[string]string{}
	var hooksFiles []string
	var multipleHooks []pm.MultipleHook

	for _, f := range []struct {
		path    string
		options pm.Plugin
	}{
		{"$VIM_RC/plugins.toml", pm.Plugin{"lazy": false}},
		{"$VIM_RC/lazy.toml", pm.Plugin{"lazy": true}},
		{"$VIM_RC/ddc.toml", pm.Plugin{"lazy": true}},
		{"$VIM_RC/goda.toml", pm.Plugin{"lazy": true, "depends": "goda.vim"}},
		{"$VIM_RC/nvim.toml", pm.Plugin{"lazy": true}},
	} {
		t, err := toml.Load(ctx, c.Host, f.path, f.options)
		if err != nil {
			return nil, err
		}
		for _, p := range t.Plugins {
			record(p)
		}
		pm.MergeFtplugins(ftplugins, t.Ftplugins)
		multipleHooks = append(multipleHooks, t.MultipleHooks...)
		if t.HooksFile != "" {
			hooksFiles = append(hooksFiles, t.HooksFile)
		}
	}

	// The plugins built by Nix (home-manager/nvim): the options of the
	// TOML files of the same name go on.
	localPlugins, err := local.Load(
		ctx,
		c.Host,
		"~/.cache/goda-pm/_generated",
		pm.Plugin{},
		nil,
	)
	if err != nil {
		return nil, err
	}
	for _, p := range localPlugins {
		// Not a plugin: the dictionary of goda-skk (rc/goda-skk/main.go).
		if p.Name() == "skk-dict" {
			continue
		}
		if old, ok := recordPlugins[p.Name()]; ok {
			p = pm.Merge(old, p)
		}
		record(p)
	}

	plugins := make([]pm.Plugin, 0, len(names))
	for _, n := range names {
		plugins = append(plugins, recordPlugins[n])
	}
	lazyResult, err := lazy.MakeState(ctx, c.Host, plugins)
	if err != nil {
		return nil, err
	}

	// $VIM_DIR/*.vim, $VIM_RC/*
	var checkFiles []string
	for _, f := range []struct{ dir, pattern string }{
		{"$VIM_DIR", "*.vim"},
		{"$VIM_RC", "*"},
	} {
		dir, err := c.Expand(ctx, f.dir)
		if err != nil {
			return nil, err
		}
		matches, err := filepath.Glob(filepath.Join(dir, f.pattern))
		if err != nil {
			return nil, err
		}
		checkFiles = append(checkFiles, matches...)
	}

	return &pm.ConfigReturn{
		CheckFiles:    checkFiles,
		Ftplugins:     ftplugins,
		HooksFiles:    hooksFiles,
		MultipleHooks: multipleHooks,
		Plugins:       lazyResult.Plugins,
		StateLines:    lazyResult.StateLines,
	}, nil
}
