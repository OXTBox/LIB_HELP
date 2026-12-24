# LIB_HELP

Help for our programs: one small wiki window that any program's Help menu can open, and a catalogue of where each program's help is.

**You need:** An xTalk program such as OXT-Beyond. The pages themselves are plain text and need nothing.

**Start it:**
1. In a stack: `start using stack ".../LIB_HELP/livecode/lib_help.livecodescript"`
2. `Help.Open "BitEditor", ".../LIB_BIT/editor/help/topics.txt"` opens the window, and with a third word (`"Open Pack"`) that page.
3. To see it in use: open the BitEditor (LIB_BIT/editor), Help > What Is a Pack?

**Ask or report:** [Issues](https://github.com/OXTBox/LIB_HELP/issues) for bugs, [Discussions](https://github.com/orgs/OXTBox/discussions) for questions.

---

## More about this project

The window floats over the program. At the left is an index of every page, with a Find box that looks in the titles, then in the search words, then in the text. At the right is the page: coloured words are links, "See also" is under it, and Back returns.

| File | What it is |
|---|---|
| `livecode/lib_help.livecodescript` | the library; how a help file is written is at its top |
| `catalog.tsv` | which program's help is where, and what opens it |
| `tests/check_catalog.py` | checks that those files exist |

**A program's help file stays with the program**, so the two change together. This folder holds the way of showing it, and the list.

### Help for one more program

1. Write `<program>/help/topics.txt`. One page starts with `= Title`; `words:`, `menu:` and `see:` lines may follow, then an empty line and the text. `[[Another Page]]` is a link.
2. Give it a page for every word in its menus (`menu: File > Open Pack...`).
3. Call `Help.Open` from its Help menu, and add its row to `catalog.tsv`.
4. Test it: `Help.Problems(file)` lists links that lead nowhere, and `Help.ForMenu(file, "File > Open Pack...")` names the page of a menu word. `LIB_BIT/editor/tests/lc_help_test.txt` does both for the BitEditor.

The help windows of older programs (the Energy Editor's, for one) are not moved here yet.

License: GPL-3.0 (`LICENSE`).
