#!/usr/bin/env bash
set -euo pipefail

playground_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec "$playground_dir/../build.sh" "$@"
