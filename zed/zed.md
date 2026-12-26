# Zed

## Working with code
### Editing code
Code completions and edit predictions:
- trigger code completions: `ctrl-space`
- predict an edit at the cursor: `alt-\`
- accept edit prediction: `tab`, `alt-l`
- accept the next word of an edit prediction: `alt-k`
- accept the next line of an edit prediction: `alt-j`

Multibuffers:
- select something and press `ctrl-shift-f` to find in the project
- press `enter` to open the results in a multibuffer
- for multiple cursors, use one of:
  - select a match: `ctrl-d`
  - skip a match: `ctrl-k ctrl-d`
  - select all matches: `ctrl-shift-l`
- just type to replace the selected matches with new text

### Finding and navigation
- command palette: `ctrl-shift-p`
- text finder: `ctrl-alt-f`
- project search: `ctrl-shift-f`
- `editor: go to definition` or `f12`
- `editor: go to type definition`
- `editor: find all references` or `alt-shift-f12`

Go to symbol:
- current file: `ctrl-shift-o`
- entire project: `ctrl-t`

Call hierarchy (with the cursor on a function name):
- `call hierarchy: show incoming calls` or `ctrl-k ctrl-h`
- `call hierarchy: show outgoing calls`

Outline panel:
- modal outline: `ctrl-shift-o` (same as go to symbol in the current file)
- outline panel: `ctrl-shift-b`
  - open selected entry: `space`
  - the outline panel also works with the output of project search, project
    diagnostics and find all references

Project panel:
- open: `ctrl-shift-e`
- outline tree: `ctrl-k ctrl-o`
- expand directory: `right` arrow
- collapse directory: `left` arrow
- expand all directories: `ctrl-right`
- collapse all directories: `ctrl-left`
- preview selected file without giving it a permanent tab: `space`
- open selected file in a new tab: `enter` (configured in my `settings.json`)

Tab switcher:
- open the tab switcher and move to the most recently used tab: `ctrl-tab`
- while holding `ctrl`:
  - move to the next tab: `tab`
  - move to the previous tab: `shift-tab`
  - confirm the selected item and close the tab switcher: release `ctrl`
- also, while the tab switcher is open (with `ctrl` held down):
  - select the next/previous tab: `down`/`up` arrows
  - confirm the selected tab and close the switcher: `enter` (that is,
    `ctrl-enter`, since `ctrl` is held down)
  - close the switcher and return to the tab you started from: `escape`
  - close the selected tab: `backspace` (that is, `ctrl-backspace`)

Terminal:
- toggle the terminal panel: `` ctrl-` ``
- open a new terminal: `ctrl-~`
- open a terminal in the editor area: `workspace: new center terminal`
- scrolling in the terminal:
  - scroll one line up/down: `shift-up`/`shift-down`
  - scroll one page up/down: `shift-page_up`/`shift-page_down`
  - scroll to top/bottom: `shift-home`/`shift-end`
- copy and paste in the terminal:
  - copy: `ctrl-shift-c`
  - paste: `ctrl-shift-v`
- search in the terminal: `ctrl-shift-f`
- toggle `vi`-style navigation in the terminal: `ctrl-shift-space`
- `terminal: open output in editor`
- `terminal: open selection in editor`
