#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# Arguments go to the Playground, such as: ./run.sh --part tearOff --language ja
"$repo_root/build.sh"
open -n "$repo_root/.build/GlassKit Playground.app" --args "$@"
