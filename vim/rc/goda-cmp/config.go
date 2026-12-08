package main

import "github.com/Shougo/goda-cmp.vim/cmp"

func configure(b *cmp.Builder) {
	// around and buffer pick up the word being typed too.
	wordMatchers := []string{"matcherfuzzy", "matchernottyped"}

	b.PatchGlobal(cmp.Config{
		UI:              "pum",
		ContextFiletype: "treesitter",
		Sources:         []string{"nvimlsp", "around", "buffer"},
		CmdlineSources: map[string][]string{
			":": {"cmdline", "cmdlinehistory", "around"},
		},
		SourceOptions: map[string]cmp.SourceOption{
			"_": {
				IgnoreCase: new(true),
				// ASCII words only: Japanese is not completed.
				KeywordPattern: `\w+`,
				Matchers:       []string{"matcherfuzzy"},
				Sorters:        []string{"sorterfuzzy"},
				Converters:     []string{"converterremoveoverlap"},
			},
			"nvimlsp": {
				Mark:                   "| LSP",
				ForceCompletionPattern: `(\.|:|->|"\w+/*).?`,
			},
			"around": {Mark: "| A", Matchers: wordMatchers},
			"buffer": {Mark: "| B", Matchers: wordMatchers},
			"vim":    {Mark: "| vim"},
			"cmdline": {
				IgnoreCase:             new(false),
				Mark:                   "| cmd",
				ForceCompletionPattern: `\S/\S*`,
			},
			"cmdlinehistory": {Mark: "| history"},
			"shellnative":    {Mark: "| zsh"},
		},
		AutoCompleteEvents: []string{
			"InsertEnter",
			"TextChangedI",
			"TextChangedP",
			"CmdlineEnter",
			"CmdlineChanged",
		},
	})

	b.PatchFiletype("vim", cmp.Config{
		Sources: []string{"vim", "around"},
	})

	b.PatchFiletype("nix", cmp.Config{
		SourceOptions: map[string]cmp.SourceOption{
			"_": {KeywordPattern: `(\w|-)*`},
		},
	})

	// goda-term: shell only. No completion in terminals, where the popup
	// would cover pagers such as less.
	b.PatchFiletype("goda-term-shell", cmp.Config{
		SpecialBufferCompletion: new(true),
		SourceOptions: map[string]cmp.SourceOption{
			"_": {KeywordPattern: `[0-9a-zA-Z_./#:-]*`},
		},
		Sources: []string{"shellnative", "around"},
	})
}
