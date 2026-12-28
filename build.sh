#!/bin/sh
# Packs the widget into better-icon-tasks.plasmoid
set -e
cd "$(dirname "$0")/package"
rm -f ../better-icon-tasks.plasmoid
zip -qr ../better-icon-tasks.plasmoid .
echo "Created better-icon-tasks.plasmoid"
