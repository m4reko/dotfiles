---
name: dotfiles-add
description: Add a setting, section or file from this machine to the dotfiles repos (chezmoi). Use when asked to add, save, sync or track a config, setting, CLAUDE.md section, shell line, package or file in the dotfiles.
argument-hint: what to add, e.g. "the Testing section of ~/.claude/CLAUDE.md"
---

Add this to the dotfiles: $ARGUMENTS

If nothing follows the colon above, add what I asked for in the conversation.

The dotfiles are two chezmoi layers:

- **Personal**, public: source `~/.local/share/chezmoi` (github.com/m4reko/dotfiles), commands `chezmoi …`.
- **Work**, private: source `~/.local/share/chezmoi-work`, commands `chezmoi --source ~/.local/share/chezmoi-work --config ~/.config/chezmoi-work/chezmoi.toml …`. Only exists on work machines (`work = true` in `~/.config/chezmoi/chezmoi.toml`).

1. **Pick the layer.** Anything about my employer goes in the work layer: its name, internal repos, hosts, plugins or marketplaces, colleagues, work email, work-only tools. Everything else goes in the personal layer. The personal repo is public, so when in doubt, ask me. Never put secrets (tokens, keys, passwords) in either layer.

2. **Find how the target is managed** (`chezmoi managed`, and the source files) and change the source the matching way:

   | Target | Source | How to add |
   | --- | --- | --- |
   | `~/.claude/CLAUDE.md` | `dot_claude/modify_CLAUDE.md` | add the text inside that layer's marker block (`<!-- dotfiles -->` / `<!-- dotfiles-work -->`), as in the file on this machine |
   | `~/.claude/settings.json` | `dot_claude/modify_settings.json` | add the key to the JSON in the `jq` merge |
   | `~/.zshrc` | personal `modify_dot_zshrc` | add the line to `$lines` (inside `if .work` for work-only lines) |
   | `~/.config/git/config` | personal `dot_config/git/config.tmpl` | edit the template; keep `{{ .email }}` |
   | another file already managed as a plain copy | e.g. `dot_claude/executable_statusline.sh` | `chezmoi re-add <target>` (work layer: with the flags above) |
   | a file not managed yet | — | `chezmoi add <target>` in the chosen layer; if installers or programs also write to it, make it a `modify_` file instead |
   | a Homebrew package | personal `Brewfile.tmpl` or work `Brewfile` | add a `brew`/`cask` line |

   Edit the files in the source directory directly; don't run `chezmoi edit`, which opens an editor.

3. **Check it:** `chezmoi diff` (and the work-layer diff when relevant) should show no change for what was added, since this machine already has it; a work-layer script shows up in every personal diff and is expected. For a new file, the diff shows it being added. Fix anything else the diff shows before going on.

4. **Show me** the changed source files and the `git diff` of the repo, and ask before committing. After I approve, commit in that repo with a message that says what was added and push.

If what I asked for is ambiguous (which lines, which layer, whether a setting belongs on every machine), ask before editing.
