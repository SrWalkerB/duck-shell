#!/usr/bin/env bash
# Compila o módulo em C++ (duck-shell/module) na VM do Arch e guarda o resultado pronto em duck-shell/lib.
# Assim nem o PC nem a VM do Fedora precisam de compilador.
set -euo pipefail
cd "$(dirname "$0")/.."
tar c -C duck-shell module | scripts/vm.sh -n "${BUILD_VM:-kwin}" ssh 'set -e; rm -rf ~/duck-src; mkdir -p ~/duck-src; tar x -C ~/duck-src; cd ~/duck-src
  cmake -S module -B build -DCMAKE_BUILD_TYPE=MinSizeRel -DPORTABLE=ON >log 2>&1 && cmake --build build -j8 >>log 2>&1 || { grep -m12 -A6 "rror" log >&2; exit 1; }
  grep -i "warning:" log >&2 || true; tar c -C build Duck/qmldir Duck/libduck.so Duck/duck.qmltypes duck-cast' > duck-shell/module.tar
rm -rf duck-shell/lib.new; mkdir duck-shell/lib.new; tar x -C duck-shell/lib.new -f duck-shell/module.tar; rm duck-shell/module.tar
rm -rf duck-shell/lib; mv duck-shell/lib.new duck-shell/lib; ls -l duck-shell/lib duck-shell/lib/Duck
