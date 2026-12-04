// Command goda-term is the configuration of goda-term.vim.
package main

import (
	"github.com/Shougo/goda-term-ui-terminal.vim/ext/ui/terminal"
	"github.com/Shougo/goda-term.vim/term"
)

func main() {
	b := term.New()
	b.AddUI(terminal.New())
	b.PatchGlobal(term.Options{
		UIParams: map[string]term.Params{
			"terminal": {
				"promptPattern": `% `,
			},
		},
	})
	b.Main()
}
