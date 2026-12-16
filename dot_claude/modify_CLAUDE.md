#!/bin/sh
# Appends each section below to ~/.claude/CLAUDE.md unless its marker line is
# already there, so instructions added on a machine or by a work layer are kept.
set -eu

current=$(cat)
[ -n "$current" ] && printf '%s\n' "$current"
written=$current

# ensure_section <marker>: reads the section from stdin; appends it when no
# line of the file contains <marker>.
ensure_section() {
  section=$(cat)
  if ! printf '%s\n' "$current" | grep -qF "$1"; then
    [ -n "$written" ] && printf '\n'
    printf '%s\n' "$section"
    written=$section
  fi
}

ensure_section 'Always use OrbStack as the container runtime' <<'EOF'
# Containers

- Always use OrbStack as the container runtime, never Docker Desktop. `docker` / `docker compose` commands should run against OrbStack's daemon; if Docker Desktop is running or set as the active context, switch to OrbStack (`docker context use orbstack`) rather than starting Docker Desktop.
EOF

ensure_section 'for spaces/tabs/panes run `herdr-app --skill`' <<'EOF'
# Herdr

- Herdr app: for spaces/tabs/panes run `herdr-app --skill`; for agents/terminals run `hc --skill`. Before changing app layouts, keys or mods, read `~/.config/herdr-app/AGENTS.md`. The old `herdr` CLI/TUI is a separate, legacy multiplexer.
EOF
