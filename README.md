# dotfiles

Personal dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## Set up a new machine

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply m4reko
```

That installs chezmoi, clones this repo to `~/.local/share/chezmoi` and applies it. On macOS it
also runs `brew bundle` with the [`Brewfile`](Brewfile.tmpl) if Homebrew is installed (install
[Homebrew](https://brew.sh) first to get the apps and tools too).

`init` asks once per machine for the git commit email (default: the personal address) and which
Claude Code release channel to install (`stable` → `claude-code`, `latest` →
`claude-code@latest`), and keeps the answers in `~/.config/chezmoi/chezmoi.toml`. To change them
later, edit `email` or `claudeCodeChannel` in that file.

It also asks whether this is a work machine. If so, every apply ends by applying a private work
layer (a second chezmoi instance in `~/.local/share/chezmoi-work`): the first time it signs in
with `gh` if needed and clones it, and `chezmoi update` pulls it too. The answer is `work` in the
same file.

## What it manages

| Target | How |
| --- | --- |
| `~/.config/git/config` | name, the email asked at init, `push.autoSetupRemote`, `git pushf` (force-with-lease) |
| `~/.config/git/ignore` | global gitignore for personal Claude Code files |
| `~/.zshrc` | adds the direnv hook, and on work machines the `chezmoi-work` alias; the rest of the file is left alone |
| `~/.claude/CLAUDE.md` | global instructions for Claude Code, between `<!-- dotfiles -->` markers; the rest is left alone |
| `~/.claude/settings.json` | merges preferences and plugins in; other keys are left alone |
| `~/.claude/statusline.sh` | status line: context use, branch, folder, usage limits |
| `~/.claude/commands/fork-right.md`, `~/.claude/scripts/herdr-fork-right.sh` | `/fork-right`: fork the session into a new pane in the Herdr app |
| `~/.claude/commands/dotfiles-add.md` | `/dotfiles-add`: have Claude add a setting, section or file from this machine to the right layer |

`~/.zshrc`, `CLAUDE.md` and `settings.json` are `modify_` files: they change the existing file
instead of replacing it, because installers, Claude Code and the work layer write to those files
too. `~/.zshrc` lines and `settings.json` keys are only added or overwritten, so removing one here
does not remove it from machines that already have it. In `CLAUDE.md`, everything between the
markers is rewritten on every apply: edits there belong in the repo, and text removed from the
repo is removed from the file.


## Day to day

```sh
chezmoi diff        # what apply would change
chezmoi apply       # apply it
chezmoi update      # pull this repo and apply
chezmoi re-add      # copy local edits of plain files back into the repo (or use /dotfiles-add)
chezmoi cd          # shell in the repo
```
