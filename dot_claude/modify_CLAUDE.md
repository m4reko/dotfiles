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
# Containers

- Always use OrbStack as the container runtime, never Docker Desktop. `docker` / `docker compose` commands should run against OrbStack's daemon; if Docker Desktop is running or set as the active context, switch to OrbStack (`docker context use orbstack`) rather than starting Docker Desktop.

# Herdr

- Herdr app: for spaces/tabs/panes run `herdr-app --skill`; for agents/terminals run `hc --skill`. Before changing app layouts, keys or mods, read `~/.config/herdr-app/AGENTS.md`. The old `herdr` CLI/TUI is a separate, legacy multiplexer.
<!-- /dotfiles -->
{{ if $after }}
{{ $after }}
{{ end -}}
