#!/usr/bin/env bash
set -euo pipefail
PKG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PKG_DIR"
mkdir -p build

LITORCH_ROOT="${LITORCH_ROOT:-$(cd "$PKG_DIR/../.." && pwd)}"
LITORCH_INCLUDE_DIR="${LITORCH_INCLUDE_DIR:-$LITORCH_ROOT/include}"
LITORCH_SRC_DIR="${LITORCH_SRC_DIR:-$LITORCH_ROOT/src}"
LITORCH_TORCH_PREFIX="${LITORCH_TORCH_PREFIX:-}"
LITORCH_CXX_STD="${LITORCH_CXX_STD:-c++20}"
LITORCH_CXX11_ABI="${LITORCH_CXX11_ABI:-1}"

UNAME_S="$(uname -s)"
CXX="${CXX:-$([ "$UNAME_S" = "Darwin" ] && echo clang++ || echo g++)}"
if [ "$UNAME_S" = "Darwin" ]; then
    SHARED_FLAGS="-dynamiclib -undefined dynamic_lookup"
    TORCH_RPATH="-Wl,-rpath,$LITORCH_TORCH_PREFIX/lib"
else
    SHARED_FLAGS="-shared"
    TORCH_RPATH="-Wl,-rpath,$LITORCH_TORCH_PREFIX/lib"
fi

CXXFLAGS="-std=${LITORCH_CXX_STD} -O3 -fPIC -D_GLIBCXX_USE_CXX11_ABI=${LITORCH_CXX11_ABI}"
CORE_INC="-I${LITORCH_SRC_DIR} -I${LITORCH_INCLUDE_DIR}"
TORCH_INC=""
TORCH_LD=""
TORCH_LIBS=""
if [ -n "$LITORCH_TORCH_PREFIX" ] && [ -d "$LITORCH_TORCH_PREFIX/include" ]; then
    TORCH_INC="-isystem ${LITORCH_TORCH_PREFIX}/include -isystem ${LITORCH_TORCH_PREFIX}/include/torch/csrc/api/include"
    TORCH_LD="-L${LITORCH_TORCH_PREFIX}/lib ${TORCH_RPATH}"
    TORCH_LIBS="-ltorch -ltorch_cpu -lc10"
fi

if [ "$UNAME_S" = "Darwin" ]; then
    echo "[music] Compiling build/liblitorch_music_macos.so..."
    # shellcheck disable=SC2086
    "$CXX" $CXXFLAGS $SHARED_FLAGS $CORE_INC $TORCH_INC native/music_macos.cpp $TORCH_LD $TORCH_LIBS -framework AudioToolbox -framework CoreAudio -framework CoreMIDI -framework CoreFoundation -pthread -o build/liblitorch_music_macos.so
else
    echo "[music] Compiling build/liblitorch_music.so..."
    # shellcheck disable=SC2086
    "$CXX" $CXXFLAGS $SHARED_FLAGS $CORE_INC $TORCH_INC native/music_linux.cpp -lasound -pthread -o build/liblitorch_music.so
fi
