#!/usr/bin/env bash
# Builds the DLL once, which is the one build for every Mono game; gate's test step runs the suite against it.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
dotnet restore --locked-mode
dotnet build MortarBepInExBridge.slnx -c Release --no-restore
