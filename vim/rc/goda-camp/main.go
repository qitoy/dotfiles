// Command goda-camp is camp: the helper of cargo-compete (plugin/camp.vim).
//
// Every cargo is run through "direnv exec" in the directory of the source,
// so that the toolchain pinned by the .envrc of the contest is used whatever
// environment the editor was started in.
package main

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"os/exec"
	"path/filepath"
	"strings"

	"github.com/Shougo/goda.vim/host"
	"github.com/Shougo/goda.vim/sdk"
)

type camp struct{}

func (camp) Name() string { return "camp" }

func (camp) Handlers() map[string]sdk.Handler {
	return map[string]sdk.Handler{
		"open":   reported(open),
		"run":    reported(run),
		"test":   reported(test),
		"submit": reported(submit),
	}
}

// reported shows the error of a handler in the editor: the handlers are
// called by goda#notify(), whose errors are only logged.
func reported(f sdk.Handler) sdk.Handler {
	return func(ctx context.Context, h sdk.Host, params []any) (any, error) {
		r, err := f(ctx, h, params)
		if err != nil {
			_ = h.Notify(ctx, "camp#_error", err.Error())
		}
		return r, err
	}
}

// source is a source file of cargo-compete: {contest}/src/bin/{name}.rs.
type source struct {
	dir, name, contest string
}

func parseSource(params []any, rest ...any) (source, error) {
	var path string
	if err := sdk.DecodeArgs(params, append([]any{&path}, rest...)...); err != nil {
		return source{}, err
	}
	if path == "" {
		return source{}, errors.New("no file")
	}
	dir := filepath.Dir(path)
	return source{
		dir:     dir,
		name:    strings.TrimSuffix(filepath.Base(path), filepath.Ext(path)),
		contest: filepath.Base(filepath.Join(dir, "../..")),
	}, nil
}

// argv is the command line running args in dir, with the environment of the
// .envrc of dir when direnv is there.
func argv(dir string, args ...string) []string {
	if _, err := exec.LookPath("direnv"); err != nil {
		return args
	}
	return append([]string{"direnv", "exec", dir}, args...)
}

// cargo runs cargo in dir, and returns its output (stdout and stderr).
func cargo(ctx context.Context, dir string, args ...string) (string, error) {
	a := argv(dir, append([]string{"cargo"}, args...)...)
	cmd := exec.CommandContext(ctx, a[0], a[1:]...)
	cmd.Dir = dir
	var out bytes.Buffer
	cmd.Stdout = &out
	cmd.Stderr = &out
	err := cmd.Run()
	return out.String(), err
}

func open(ctx context.Context, h sdk.Host, params []any) (any, error) {
	s, err := parseSource(params)
	if err != nil {
		return nil, err
	}
	if out, err := cargo(ctx, s.dir, "compete", "open", "--bin", s.name); err != nil {
		return nil, fmt.Errorf("invalid problem page: %w\n%s", err, out)
	}
	return nil, nil
}

func run(ctx context.Context, h sdk.Host, params []any) (any, error) {
	s, err := parseSource(params)
	if err != nil {
		return nil, err
	}
	_, err = h.Call(ctx, "goda_term#start", map[string]any{
		"ui":   "terminal",
		"name": "camp-run",
		"uiParams": map[string]any{
			"terminal": map[string]any{
				"command": argv(s.dir, "cargo", "run", "--bin", s.contest+"-"+s.name),
				"cwd":     s.dir,
				"split":   "horizontal",
			},
		},
	})
	return nil, err
}

// competeTest runs the tests of s, and shows their output when they fail
// or when always.
func competeTest(ctx context.Context, h sdk.Host, s source, always bool) (bool, error) {
	out, err := cargo(ctx, s.dir, "compete", "test", s.name)
	var exit *exec.ExitError
	if err != nil && !errors.As(err, &exit) {
		return false, err
	}
	if always || err != nil {
		lines := strings.Split(strings.TrimRight(out, "\n"), "\n")
		if _, err := h.Call(ctx, "camp#_write", "test-"+s.name, lines); err != nil {
			return false, err
		}
	}
	return err == nil, nil
}

func test(ctx context.Context, h sdk.Host, params []any) (any, error) {
	s, err := parseSource(params)
	if err != nil {
		return nil, err
	}
	_, err = competeTest(ctx, h, s, true)
	return nil, err
}

func submit(ctx context.Context, h sdk.Host, params []any) (any, error) {
	var force bool
	s, err := parseSource(params, &force)
	if err != nil {
		return nil, err
	}
	if !force {
		ok, err := competeTest(ctx, h, s, false)
		if err != nil || !ok {
			return nil, err
		}
		r, err := h.Call(ctx, "confirm", "Submit?", "&Yes\n&No", 0, "Question")
		if err != nil {
			return nil, err
		}
		if n, _ := sdk.Int(r); n != 1 {
			return nil, h.Cmd(ctx, `echo "canceled"`)
		}
	}
	out, err := cargo(ctx, s.dir, "compete", "submit", s.name, "--no-test", "--no-watch")
	if err != nil {
		return nil, fmt.Errorf("submit failed: %w\n%s", err, out)
	}
	return nil, h.Cmd(ctx, `echo "submitted"`)
}

func main() { host.Main(camp{}) }
