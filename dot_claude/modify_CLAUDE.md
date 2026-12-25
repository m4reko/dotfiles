{{- /* chezmoi:modify-template */ -}}
{{- /* Rewrites only the text between the dotfiles markers; the rest of the
       file belongs to the machine and to the work layer's own block. */ -}}
{{- $begin := "<!-- dotfiles -->" -}}
{{- $end := "<!-- /dotfiles -->" -}}
{{- $before := .chezmoi.stdin -}}
{{- $after := "" -}}
{{- if and (contains $begin .chezmoi.stdin) (contains $end .chezmoi.stdin) -}}
{{-   $before = first (splitList $begin .chezmoi.stdin) -}}
{{-   $after = last (splitList $end .chezmoi.stdin) -}}
{{- end -}}
{{- $before = trimAll "\n" $before -}}
{{- $after = trimAll "\n" $after -}}
{{- if $before }}{{ $before }}

{{ end -}}
<!-- dotfiles -->
# Comments

A comment must make sense to someone opening the file for the first time,
with no knowledge of what the code looked like before your change. The diff
and the commit message are where change history belongs — never a comment.

Write a comment only when it adds context that cannot be read from the code:
- why a non-obvious approach was chosen, or what was tried and failed
- external constraints (API quirks, spec requirements, upstream bugs)
- invariants or preconditions a caller must uphold
- links to a spec, ticket, or issue

Never write:
- change narration: "previously", "used to", "changed from X to Y",
  "now uses", "instead of", "no longer", "as before"
- edit labels: "new", "updated", "refactored", "moved here from",
  "renamed from", "removed X"
- migration notes for code that no longer exists in the repo
- restatements of the code: `// increment the counter` above `counter + 1`
- TODOs about your own change being incomplete — finish it or say so in
  your response to me

Before writing any comment, ask: would this still be true and useful in six
months to someone who never saw the old code? If not, delete it.

This applies to docstrings too — describe current behavior, not what changed.

The same rule applies to names: no "new", "old", "v2", or "legacy" in identifiers unless a genuinely separate version coexists in the codebase.

# Containers

- Always use OrbStack as the container runtime, never Docker Desktop. `docker` / `docker compose` commands should run against OrbStack's daemon; if Docker Desktop is running or set as the active context, switch to OrbStack (`docker context use orbstack`) rather than starting Docker Desktop.

# Herdr

- Herdr app: for spaces/tabs/panes run `herdr-app --skill`; for agents/terminals run `hc --skill`. Before changing app layouts, keys or mods, read `~/.config/herdr-app/AGENTS.md`. The old `herdr` CLI/TUI is a separate, legacy multiplexer.
<!-- /dotfiles -->
{{ if $after }}
{{ $after }}
{{ end -}}
