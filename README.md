# dotfiles

Personal dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## Set up a new machine

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply m4reko
```

That installs chezmoi, clones this repo to `~/.local/share/chezmoi` and applies it. On macOS it
also runs `brew bundle` with the [`Brewfile`](Brewfile.tmpl) if Homebrew is installed (install
[Homebrew](https://brew.sh) first to get the apps and tools too).

`init` asks once per machine which Claude Code release channel to install (`stable` →
`claude-code`, `latest` → `claude-code@latest`) and keeps the answer in
`~/.config/chezmoi/chezmoi.toml`. To change it later, edit `claudeCodeChannel` in that file.

It also asks whether this is a work machine. If so, every apply ends by applying a private work
layer (a second chezmoi instance in `~/.local/share/chezmoi-work`): the first time it signs in
with `gh` if needed and clones it, and `chezmoi update` pulls it too. The answer is `work` in the
same file.

## What it manages

| Target | How |
| --- | --- |
| `~/.config/git/config` | name, email, `push.autoSetupRemote`, `git pushf` (force-with-lease) |
| `~/.config/git/ignore` | global gitignore for personal Claude Code files |
| `~/.zshrc` | adds the direnv hook; the rest of the file is left alone |
| `~/.claude/CLAUDE.md` | adds global instructions for Claude Code; the rest is left alone |
| `~/.claude/settings.json` | merges preferences and plugins in; other keys are left alone |
| `~/.claude/statusline.sh` | status line: context use, branch, folder, usage limits |
| `~/.claude/commands/fork-right.md`, `~/.claude/scripts/herdr-fork-right.sh` | `/fork-right`: fork the session into a new pane in the Herdr app |

`~/.zshrc`, `CLAUDE.md` and `settings.json` are `modify_` scripts: they add to the existing file
instead of replacing it, because installers and Claude Code write to those files too. They only
add or overwrite; removing something here does not remove it from machines that already have it.

Git identity lives in `~/.config/git/config`, which `~/.gitconfig` overrides, so a machine can
use a different email in `~/.gitconfig`.

## Day to day

```sh
chezmoi diff        # what apply would change
chezmoi apply       # apply it
chezmoi update      # pull this repo and apply
chezmoi re-add      # copy local edits of plain files back into the repo
chezmoi cd          # shell in the repo
```
