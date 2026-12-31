#!/bin/sh
# Installs clamp for Linux x86-64 into ~/.local/bin, or into $CLAMP_DIR. It checks the program's SHA-256 first.
set -eu
from=https://github.com/mansoor-mamnoon/clamp/releases/latest/download
to=${CLAMP_DIR:-$HOME/.local/bin}
if [ "$(uname -s) $(uname -m)" != "Linux x86_64" ]; then
  echo "There is only a program for Linux x86-64 so far. On a Mac, use the Docker image:" >&2
  echo "  https://github.com/mansoor-mamnoon/clamp#install" >&2
  exit 1
fi
folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
cd "$folder"
curl -fsSLO "$from/clamp-x86_64-linux"
curl -fsSLO "$from/SHA256SUMS"
grep ' clamp-x86_64-linux$' SHA256SUMS | sha256sum -c - >/dev/null
mkdir -p "$to"
install -m 755 clamp-x86_64-linux "$to/clamp"
echo "installed $("$to/clamp" --version) in $to"
case ":$PATH:" in *":$to:"*) ;; *) echo "$to is not on your PATH" ;; esac
