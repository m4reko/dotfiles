#!/bin/sh
# chezmoi runs this again whenever the tool list below changes. Versions are
# pinned so a new release is only picked up by changing it here.
set -eu

# chezmoi may run from a shell that has not loaded Homebrew's environment yet,
# as on a fresh Mac, so look in Homebrew's prefixes as well.
PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

if ! command -v uv >/dev/null 2>&1; then
  # A non-zero exit makes chezmoi run this script again on the next apply;
  # exiting 0 would mark it done until its contents change.
  echo "uv is not installed; install it (it is in the Brewfile) and run chezmoi apply again." >&2
  exit 1
fi

# Reports `claude --resume <id>` to Herdr so Claude sessions survive reboots.
uv tool install --quiet 'osc7577==1.0.0'
