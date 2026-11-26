#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

http_violations=$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart || true)
material_violations=$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api || true)

if [[ -n "$http_violations" ]]; then
  echo "$http_violations"
fi
if [[ -n "$material_violations" ]]; then
  echo "$material_violations"
fi
if [[ -n "$http_violations" || -n "$material_violations" ]]; then
  exit 1
fi
