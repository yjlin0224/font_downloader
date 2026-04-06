#!/bin/sh

# 1. Determine execution mode based on arguments
if [ -z "$1" ]; then
    # No argument provided: Reset workspace and process all fonts
    sh ./_scripts/reset.sh
    PROCESS_ALL=true
else
    # Argument provided: Skip reset and target specific font
    PROCESS_ALL=false
    SPECIFIC_CONFIG="_font_configs/$1.sh"

    # Check if the requested config file exists
    if [ ! -f "$SPECIFIC_CONFIG" ]; then
        echo "[Error] Configuration file not found: $SPECIFIC_CONFIG"
        exit 1
    fi
    echo "Running in single-task mode: $1"
fi

# 2. Iterate through font configurations
for config in _font_configs/*.sh; do
    # Skip if no .sh files are found in the directory
    [ -f "$config" ] || continue

    # If a specific font is requested, skip all other files
    if [ "$PROCESS_ALL" = false ] && [ "$config" != "$SPECIFIC_CONFIG" ]; then
        continue
    fi

    echo "------------------------------------------"
    FILENAME=$(basename "$config")
    echo "Target Config: $FILENAME"

    # Step 2a: Load variables into the current shell session (Parent Shell)
    . "./$config"

    # Step 2b: Determine the appropriate downloader
    DOWNLOAD_SCRIPT="_scripts/download-${FONT_DOWNLOAD_SOURCE}.sh"

    if [ -f "$DOWNLOAD_SCRIPT" ]; then
        # Execute downloader (Sub-shell inherits exported variables)
        sh "$DOWNLOAD_SCRIPT"
    else
        echo "  [Error] No downloader found for source: $FONT_DOWNLOAD_SOURCE"
    fi

    # Step 2c: Clean up variables immediately to prevent bleeding into the next iteration
    . ./_scripts/cleanup.sh

    echo "------------------------------------------"
done

echo "Execution completed."
