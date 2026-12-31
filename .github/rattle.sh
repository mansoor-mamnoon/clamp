#!/bin/sh
# Installs the Rattle compiler for a CI run: rattle.sh linux.tar.xz | windows.zip
set -eu
version=v0.1.0-preview.4
case $1 in
  linux.tar.xz) sum=28c8ecdd1abdf68c17d87b962b176458b3c00cf6e19b6eb7bab692b1baa77ef8 ;;
  windows.zip) sum=3baf9be958781dfadeec90360c65c1978fa14f7f7686e62362973bbb6ccbb90a ;;
esac
cd "$RUNNER_TEMP"
curl -fsSL --retry 3 -o "rattle.$1" "https://github.com/rattle-foundation/rattle/releases/download/$version/rattle-x86_64-$1"
echo "$sum  rattle.$1" | sha256sum -c -
case $1 in
  *.zip) "$SYSTEMROOT/System32/tar.exe" -xf "rattle.$1" && cygpath -w "$PWD/rattle-x86_64-windows" >> "$GITHUB_PATH" ;;
  *) tar -xf "rattle.$1" && echo "$PWD/rattle-x86_64-linux" >> "$GITHUB_PATH" ;;
esac
