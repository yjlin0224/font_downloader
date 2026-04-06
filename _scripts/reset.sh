#!/bin/sh

TARGET_DIRS="sources hinted unhinted hinted_only unhinted_only"

echo "Resetting workspace..."

for dir in $TARGET_DIRS; do
    if [ -d "$dir" ]; then
        rm -rf "$dir"
    fi
    mkdir -p "$dir"
    echo "  [OK] Cleared and recreated: $dir"
done
