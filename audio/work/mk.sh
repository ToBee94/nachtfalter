#!/bin/sh
# Erzeugt ../audio.s (Karte 1) und ../audio2.s (Karte 2)
set -e
cd "$(dirname "$0")"
python3 build.py
SATZ=2 python3 build.py
