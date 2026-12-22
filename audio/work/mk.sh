#!/bin/sh
# Erzeugt ../audio.s aus engine.s, songs.py und build.py
set -e
cd "$(dirname "$0")"
python3 build.py
