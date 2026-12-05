// Command goda-cmp is the configuration of goda-cmp.vim.
package main

import (
	"github.com/Shougo/goda-cmp-ext/ext/filter/converterremoveoverlap"
	"github.com/Shougo/goda-cmp-ext/ext/source/around"
	"github.com/Shougo/goda-cmp-ext/ext/source/buffer"
	"github.com/Shougo/goda-cmp-ext/ext/source/cmdline"
	"github.com/Shougo/goda-cmp-ext/ext/source/cmdlinehistory"
	"github.com/Shougo/goda-cmp-ext/ext/source/shellnative"
	"github.com/Shougo/goda-cmp-ext/ext/source/vim"
	"github.com/Shougo/goda-cmp-ui-pum.vim/ext/ui/pum"
	"github.com/Shougo/goda-cmp.vim/cmp"
	"github.com/airRnot1106/goda-cmp-ext-nvimlsp.vim/ext/source/nvimlsp"
	"github.com/delphinus/goda-cmp-ext-fuzzy.vim/ext/filter/matcherfuzzy"
	"github.com/delphinus/goda-cmp-ext-fuzzy.vim/ext/filter/matchernottyped"
	"github.com/delphinus/goda-cmp-ext-fuzzy.vim/ext/filter/sorterfuzzy"
)

func main() {
	b := cmp.New()

	b.AddUI(pum.New())

	// The LSP clients Neovim has attached (vim.lsp.config in nvim.toml).
	b.AddSource(nvimlsp.New(nvimlsp.Params{
		EnableResolveItem:        true,
		EnableAdditionalTextEdit: true,
	}))
	b.AddSource(around.New(around.Params{}))
	b.AddSource(buffer.New(buffer.Params{BufNameStyle: "basename"}))
	b.AddSource(cmdline.New())
	b.AddSource(cmdlinehistory.New(cmdlinehistory.Params{}))
	b.AddSource(vim.New())
	b.AddSource(shellnative.New(shellnative.Params{Shell: "zsh"}))

	b.AddFilter(matcherfuzzy.New())
	b.AddFilter(matchernottyped.New())
	b.AddFilter(sorterfuzzy.New())
	b.AddFilter(converterremoveoverlap.New())

	configure(b)

	b.Main()
}
