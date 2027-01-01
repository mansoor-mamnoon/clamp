#!/bin/sh
# Writes the notices of all code and data that is in the program: licenses.sh FILE
set -eu
{
  echo "clamp is under the MIT license, in LICENSE. The program also has code and data of others:"
  for part in \
    "vendor/NOTICE-RATTLE|Rattle: its standard library, and the DEFLATE decoder in vendor/. Notice of the project" \
    "vendor/LICENSE-APACHE|Rattle: license" \
    "vendor/LICENSE-ZLIB|zlib, which one file of the decoder adapts" \
    "vendor/LICENSE-ZLIB-NG.md|zlib-ng, which vendor/common/src/output.rt is close to" \
    "licenses/LICENSE-UNICODE|Unicode Character Database, which core/src/tables.rt is made from" \
    "vendor/NOTICE|Rattle: notice of its rattle/ folder"
  do
    printf '\n\n======== %s (%s)\n\n' "${part#*|}" "${part%%|*}"
    cat "${part%%|*}"
  done
} > "$1"
