<img src="assets/icon.svg" width="64" height="64" alt="Markdown B icon">

# Markdown B

A minimalist, distraction-free, single-file live Markdown editor for macOS written in Blood — inspired by DHH's Omarchy writer.

One file at a time. Pure `.md` on disk. Live formatting as you type. Nothing else.

## Highlights

- **Just the editor** — no split panes, no toolbars, no sidebars, no tabs.
- **Live in-place formatting** — headings, lists, task checkboxes, quotes, rules, code blocks, and inline styles render immediately while you write.
- **Clean Markdown on disk** — opens and saves plain `.md` files with full round-trip fidelity and an unsaved-changes guard on close, open, or new document.
- **Native macOS experience** — built with Blood's native UI stack, CoreText measurement, and full IME / dead-key support (accents, quotes, and backticks on US-International and ABNT2 layouts).
- **Zero clutter** — subtle syntax markers appear only on the active block and stay hidden everywhere else.

## Live Markdown Syntax

| Input | Result |
| --- | --- |
| `# ` / `## ` / `### ` | Heading H1–H3 |
| `- ` / `* ` / `+ ` | Bullet list |
| `1. ` | Ordered list |
| `- [ ] ` / `- [x] ` | Interactive task checkbox |
| `> ` | Blockquote |
| ```` ``` ```` or ```` ```lang ```` + `Space` / `Enter` | Fenced code block |
| `---` or `***` + `Enter` | Horizontal rule |
| `**bold**` | **Bold** |
| `*italic*` | *Italic* |
| `***bold italic***` | ***Bold italic*** |
| `` `code` `` | Inline code |
| `~~strike~~` | ~~Strikethrough~~ |

### Exiting a Code Block

Leave a code block and return to regular Markdown in whichever way feels natural:

- Press **`↓`** on the last line or **`→`** at the end of a trailing code block.
- **Click below** the code block card.
- Press **`Esc`** (with no active selection).
- Press **`Enter` 3×** at the end of the block (or **2×** on an empty code block).
- Press **`Shift+Enter`** or **`Cmd+Enter`**.
- Type closing ```` ``` ```` and press **`Enter`**.
- When a code block is at the very top of the document, press **`↑`**, **`←`**, or **click above** it to insert a paragraph above.

## Keyboard Shortcuts

| Shortcut | Action |
| --- | --- |
| `Cmd+S` | Save |
| `Cmd+Shift+S` | Save As |
| `Cmd+O` | Open `.md` file |
| `Cmd+N` | New document |
| `Cmd+W` | Close window |
| `Cmd+B` | Toggle `**bold**` |
| `Cmd+I` | Toggle `*italic*` |
| `Cmd+E` | Toggle `` `inline code` `` |
| `Cmd+Z` / `Cmd+Shift+Z` | Undo / Redo |
| `Tab` / `Shift+Tab` | Indent / outdent inside code blocks |
| `Esc` / `Shift+Enter` / `Cmd+Enter` | Exit code block |

## Requirements & Install

- macOS 15+
- Blood compiler (`blood` in `PATH` or `~/.blood/bin/blood`)

Clone and install `/Applications/Markdown B.app` along with the `~/.local/bin/markdown-b` CLI symlink:

```sh
git clone https://github.com/joaovictorlongo/markdown-b.git
cd markdown-b
./scripts/install.sh
```

Launch with:

```sh
open -a "Markdown B"
markdown-b notes.md
```

## Development

```sh
blood test
blood check
blood lint
blood build markdown_b.main -o ./markdown-b
./markdown-b notes.md
```

### Project Layout

- `src/inline.blood` — inline Markdown scanner (`**bold**`, `*italic*`, `` `code` ``, `~~strike~~`)
- `src/doc.blood` — block document model, Markdown parse/serialize, undo/redo, live triggers
- `src/layout.blood` — incremental per-block layout cache, CoreText offsets, word wrap, hit-testing
- `src/app.blood` — application state, key/pointer dispatch, file I/O, IME cursor sync
- `src/view.blood` — minimal dark editor view, virtualized list, composing preview, unsaved modal
- `src/main.blood` — native macOS entry point
- `scripts/install.sh` — builds and installs `/Applications/Markdown B.app` and `~/.local/bin/markdown-b`
- `scripts/make_icon.swift` — generates `assets/AppIcon.icns` from the minimalist icon design

## Contributing

The `main` branch is protected. Please create a branch and open a Pull Request for all changes, keeping `blood test`, `blood check`, and `blood lint` passing.

## License

Released under the [MIT License](LICENSE).
