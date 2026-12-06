# Claude Code Projects — Alfred Workflow

Type `ccp` (configurable) plus a few letters, pick a project folder, and [Claude Code](https://claude.com/claude-code)
starts in a **new Ghostty or Rex window** inside that folder.

## Usage

`ccp <letters>` fuzzy-searches the top-level folders of `~/projects`.
Folders that contain `CLAUDE.md` or `.claude/` rank higher.

| Key | Action |
|---|---|
| ↩ | New terminal window, `cd` into the folder, run `claude` |
| ⌥↩ | Same, but `claude --continue` (resume last session) |
| ⌃↩ | New terminal window in the folder, no Claude |
| ⌘↩ | Reveal the folder in Finder |

## Configuration

In the workflow configuration you can set the **keyword** (default `ccp`), the **projects folder** (default `~/projects`)
and the **terminal** (Ghostty, the default, or [Rex](https://www.superlogical.com/rex)).

## Requirements

- Alfred 5 with Powerpack
- The `claude` CLI on your `PATH`
- [Ghostty](https://ghostty.org) 1.3 or newer, or [Rex](https://www.superlogical.com/rex) 1.0 or newer
- Ghostty older than 1.3: With older versions the workflow falls back to sending ⌘N via
  System Events, which needs **Accessibility** permission for Alfred
  (System Settings → Privacy & Security)

## How it opens the window

Ghostty 1.3 added an [AppleScript dictionary](https://ghostty.org/docs/features/applescript).
The workflow creates a `surface configuration` with the project as working directory and
`claude` as initial input, then calls `new window with configuration`. No keystrokes, no
Accessibility permission. (Plain CLI launches like `open -na` or `ghostty -e` only give you
a tab of the running instance, which is why v1.1 still used ⌘N.)

Rex: the workflow runs Rex's *New Window* action through AppleScript, finds the session that window
created with the `rex` CLI, names it after the project folder and sends `cd … && claude` to its shell.
Each project window is therefore its own Rex session, with its status in the Rex sidebar.

## Install

Download the `.alfredworkflow` from [Releases](../../releases) and double-click it.

## AI disclosure

This workflow was built with the help of Claude Code (an LLM coding assistant).
I use it daily and reviewed and tested it myself.

## License

MIT
