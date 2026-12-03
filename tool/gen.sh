#!/usr/bin/env bash
# Regenerate freezed / json_serializable / riverpod / auto_route output.
#
# build_runner builds the package it is invoked from. Running it at the repo
# root (the workspace root) silently writes 0 outputs, so each package is run
# explicitly.
set -euo pipefail
cd "$(dirname "$0")/.."

for pkg in ultimate_shared ultimate_server ultimate_client; do
  echo "==> codegen: $pkg"
  (cd "packages/$pkg" && dart run build_runner build)
done
