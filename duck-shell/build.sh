#!/usr/bin/env bash
# Compila o módulo em C++ e deixa o resultado em duck-shell/lib. Não pede administrador.
set -euo pipefail
cd "$(dirname "$0")"; out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
cmake -S module -B "$out" -DCMAKE_BUILD_TYPE=MinSizeRel
cmake --build "$out" --parallel
mkdir -p lib/Duck; install -m 755 "$out/Duck/libduck.so" lib/Duck/; install -m 644 "$out/Duck/qmldir" "$out/Duck/duck.qmltypes" lib/Duck/; install -m 755 "$out/duck-cast" lib/
echo "Pronto: $PWD/lib"
