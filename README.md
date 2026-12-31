# Neovim

[Gallium36 shortcut sheet](cheat-sheet.html) · Print in landscape or practice on screen.

Use `Alt+1…9` for GlazeWM workspaces, `Ctrl+1…9` for Terminal tabs and `;1…9` for Bufferline positions. Use `;b` to search all listed buffers by name.

Tested with Neovim 0.13 development builds on WSL. The leader is `;`.
Link the repository as your Neovim config or link `init.lua`, `lua/`, `after/` and
`snippets/` individually. Lazy reads the lockfile next to the real `init.lua`.

## Setup

- Install Git, a C compiler, curl, tar and the Tree-sitter CLI (0.26.1 or later).
  Open Neovim, run `:Lazy restore` and then `:InstallParsers` once.
- Run `:ConfigHealth` to list missing parsers, language servers and common tools.
  Use `:checkhealth vim.lsp` to check server attachment.
- Server defaults come from nvim-lspconfig. See `lua/config/lsp.lua` for the
  executable list, local preferences and the optional dedicated Node tools directory.
  For WSL, install the servers on Linux. Windows clipboard integration uses
  clip.exe and pwsh.exe. SSH sessions use OSC52.
- `;f` runs `:Format` on a buffer or a selected range. Python uses Ruff for imports
  and formatting, Lua uses StyLua, JSON uses Prettier, JS and TS use prettierd
  or Prettier. Other filetypes can use LSP formatting.
- To check standalone outlines and filetype mapping cleanup, run
  `nvim --headless -i NONE +'luafile tests/smoke.lua' +qa!` from this directory.

## Outline

`Space o` toggles the right sidebar.
`[o` and `]o` move to the previous and next symbols.
Trouble gets first choice. If no document symbols survive its filter, no server
supports the request, or the request takes over two seconds, Aerial uses local
data. Toggle again to retry after a server starts. The dispatch code in
`lua/util/outline.lua` uses Trouble's source and filter modules, so retest it
after upgrading Trouble.

Both sidebars support Enter to jump, `o` to jump and close, `q` to quit,
Ctrl-s and Ctrl-v for splits, and `h` / `l` to close or open a node.
Use `H` / `L` recursively or `zM` / `zR` for the whole tree. Press `?` for help.

Ordinary .txt files use Markdown headings. Special filenames like CMakeLists.txt
keep their own filetypes. JSON and YAML queries include scalar fields.
Dockerfile, DOT, Haskell, Mermaid, MSCGen, Pyrex and Rnoweb use simple line
patterns in `lua/aerial/backends/local_symbols.lua`. These produce flat outlines
and can miss multiline declarations.

## Codex

Use `;cc` to pick a session for the current repository using the Codex session picker.
With a live session, `;cc` hides or shows the same split. For an existing Neovim terminal,
press Ctrl-\\ then Ctrl-n in that terminal and use `;ca` to associate it.
If PowerShell hides the Codex process, choose **Attach** only while Codex is running.
Manual attachment requires a visible split. Use `;cx` before exiting Codex since
Neovim cannot detect when the shell takes over. There is one target
per Neovim instance. Return to the editor with Ctrl-h or Ctrl-l.

| Keys | Action |
| --- | --- |
| `;cc` | Pick a session or toggle the existing split |
| `;ca` / `;cx` | Attach / detach the terminal without closing it |
| `;cn` | Create an unsaved Markdown scratch buffer |
| `;cb` | Paste the entire buffer, including unsaved edits |
| `;cl` in Markdown | Paste the current section and its subsections |
| `2;cl` / `3;cl` | Paste the parent / grandparent section |
| `;cs` in Visual mode | Paste the selection |
| `;c<Enter>` in Normal or Visual mode | Submit the current Codex prompt without pasting the selection again |
| Alt-PageUp / Alt-PageDown | Page through Codex in Normal and Insert modes if forwarded by the terminal |

In Markdown files, ordinary .txt files and prompt scratch buffers, start on a
heading to include the selected section's heading. Start in body text to omit it.
Nested headings stay intact. Counts follow the actual heading hierarchy, even
when levels are skipped. Before the first heading, `;cl` sends the introduction.
With no headings, it sends the whole document. Blank lines at the edges are trimmed.

Close the transcript pager before pasting. Paste shortcuts use bracketed paste
and leave the draft in the editor. They do not press Enter. Terminal history
depends on the application's screen mode. Use the transcript pager if history is empty.

## Git and editing

| Keys | Action |
| --- | --- |
| `[c` / `]c` | Previous / next hunk, preserving native diff navigation |
| `;hp` / `;hs` | Preview / toggle staging a hunk or stage selected lines with `;hs` |
| `;hr` | Discard changes in the current hunk |
| `;hb` | Show line blame |
| `;hd` / `ih` | Diff against index / select the hunk in Visual or operator mode |
| `Space g` | LazyGit |
| `grr` / `gd` / `gi` | References / definition / implementation |
| `;tn` / `;tk` / `;tj` / `;tl` | Select node / expand / shrink / extend to next node on Neovim 0.13 |
| `;Space` | Send a code block or selection to Iron in Python, Lua and Scala |

Filetype-specific bindings live in `after/ftplugin/`. Editor settings and LSP
overrides live in `lua/config/`. Plugin specs live in `lua/plugins/`.
