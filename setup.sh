#!/bin/bash
set -e
cd "$(dirname "$0")"
python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))' || { echo "Python 3.10 or newer is needed"; exit 1; }
python3 characters/generator/run_batch.py
python3 characters/rulers/build.py
python3 mods/build.py mods/epirus mods/epirus/build
python3 campaign/make_regions.py
python3 -c "import lzma, shutil; shutil.copyfileobj(lzma.open('game/files/rome2_arm64.xz'), open('game/files/rome2_arm64', 'wb'))"
if [ "$(uname)" = Darwin ] && command -v clang > /dev/null; then bash research/probe/build.sh > /dev/null; fi
command -v lua5.1 > /dev/null || command -v luajit > /dev/null || echo "LuaJIT not found; install with: brew install luajit (needed for ./test.sh)"
. tools/config.sh
if command -v ollama > /dev/null; then
  ollama list | grep -q "^$MODEL " || ollama pull "$MODEL"
else
  echo "Ollama is not installed: get it from https://ollama.com, then run: ollama pull $MODEL"
fi
