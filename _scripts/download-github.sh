#!/bin/sh

# 1. Determine how to fetch Release data (Latest vs. Specific Tag)
if [ -n "$FONT_GITHUB_TAG_NAME_PATTERN" ]; then
    echo "Searching for tag matching: $FONT_GITHUB_TAG_NAME_PATTERN"

    # Fetch tag list and find the first match
    TAG_LIST=$(curl -fsSL "https://api.github.com/repos/${FONT_GITHUB_REPO}/tags")
    MATCHED_TAG=$(echo "$TAG_LIST" | grep -oP "(?<=\"name\": \")${FONT_GITHUB_TAG_NAME_PATTERN}(?=\")")

    if [ -z "$MATCHED_TAG" ]; then
        echo "  [Error] No tag found matching pattern: $FONT_GITHUB_TAG_NAME_PATTERN"
        exit 1
    fi

    echo "  [OK] Found Tag: $MATCHED_TAG"
    API_URL="https://api.github.com/repos/${FONT_GITHUB_REPO}/releases/tags/${MATCHED_TAG}"
else
    # Default to the latest release
    API_URL="https://api.github.com/repos/${FONT_GITHUB_REPO}/releases/latest"
fi

# 2. Fetch Release JSON data
RELEASE_DATA=$(curl -fsSL "$API_URL")
if [ -z "$RELEASE_DATA" ]; then
    echo "  [Error] Could not fetch Release data from $API_URL"
    exit 1
fi

# 3. Determine target directory names (Handle "_only" logic)
HAS_HINTED=0
HAS_UNHINTED=0

# Check if any hinted/unhinted patterns are defined
[ -n "$FONT_HINTED_ZIP_FILENAME_PATTERN" ] || [ -n "$FONT_UNZIP_HINTED_FILE_PATH_PATTERN" ] && HAS_HINTED=1
[ -n "$FONT_UNHINTED_ZIP_FILENAME_PATTERN" ] || [ -n "$FONT_UNZIP_UNHINTED_FILE_PATH_PATTERN" ] && HAS_UNHINTED=1

H_DIR="hinted"
U_DIR="unhinted"

# If only one type is present, redirect to the "_only" folder
if [ "$HAS_HINTED" -eq 1 ] && [ "$HAS_UNHINTED" -eq 0 ]; then
    H_DIR="hinted_only"
elif [ "$HAS_HINTED" -eq 0 ] && [ "$HAS_UNHINTED" -eq 1 ]; then
    U_DIR="unhinted_only"
fi

# 4. Core download and extraction function
extract_logic() {
    zip_p="$1"
    file_p="$2"
    target_f="$3"

    if [ -z "$zip_p" ] || [ -z "$file_p" ]; then return; fi

    # Find the browser download URL using regex
    URL=$(echo "$RELEASE_DATA" | grep -oP "(?<=\"browser_download_url\": \").+\/${zip_p}(?=\")")

    if [ -n "$URL" ]; then
        FILE_NAME=$(basename "$URL")
        DEST_PATH="sources/$FILE_NAME"

        # Check if file exists to prevent redundant downloads (e.g., Noto Sans case)
        if [ ! -f "$DEST_PATH" ]; then
            echo "  Downloading: $FILE_NAME"
            curl -RLo "$DEST_PATH" "$URL"
        fi

        if [ -f "$DEST_PATH" ]; then
            echo "  Extracting $file_p to $target_f/..."
            # -j: junk paths (flatten), -o: overwrite
            unzip -jo "$DEST_PATH" "$file_p" -d "$target_f"
        fi
    else
        echo "  [Warning] No URL found for zip pattern: $zip_p"
    fi
}

# 5. Execution based on structure type
# Case A: Single ZIP for both (e.g., Noto Sans)
if [ -n "$FONT_ZIP_FILENAME_PATTERN" ]; then
    extract_logic "$FONT_ZIP_FILENAME_PATTERN" "$FONT_UNZIP_HINTED_FILE_PATH_PATTERN" "$H_DIR"
    extract_logic "$FONT_ZIP_FILENAME_PATTERN" "$FONT_UNZIP_UNHINTED_FILE_PATH_PATTERN" "$U_DIR"

# Case B: Separate ZIPs (e.g., Sarasa Gothic)
else
    extract_logic "$FONT_HINTED_ZIP_FILENAME_PATTERN" "$FONT_UNZIP_FILE_PATH_PATTERN" "$H_DIR"
    extract_logic "$FONT_UNHINTED_ZIP_FILENAME_PATTERN" "$FONT_UNZIP_FILE_PATH_PATTERN" "$U_DIR"
fi
