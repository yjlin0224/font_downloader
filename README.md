# Font Downloader

A modular shell script utility designed for downloading, organizing, and extracting font files from GitHub repositories. Optimized for **Git Bash on Windows** and POSIX-compliant environments.

## Features

* **Modular Architecture**: Separation of download logic (`_scripts/`) and font configurations (`_font_configs/`).
* **Smart Routing**: Automatically detects if only one type of font (hinted or unhinted) is provided and routes files to `_only` folders.
* **GitHub API Integration**: Supports fetching the "Latest" release or searching for specific versions using Tag Patterns.
* **Flexible ZIP Handling**:
    * Supports multiple ZIPs (e.g., separate files for hinted/unhinted).
    * Supports single ZIPs with internal sub-paths (e.g., Noto Sans structure).
* **Execution Modes**:
    * **Full Mode**: Resets the workspace and processes all configurations.
    * **Single-Task Mode**: Skips the reset and processes only a specific font.
* **Environment Isolation**: Automatically unsets environment variables after each font task to prevent cross-contamination.
* **Flattened Extraction**: Uses `unzip -j` to extract font files directly into target folders, ignoring nested directory structures inside ZIPs.

---

## Directory Structure

```text
.
├── run.sh                      # Main orchestrator script
├── _scripts/
│   ├── reset.sh               # Cleans and recreates target directories
│   ├── download-github.sh     # Logic for GitHub API and downloads
│   └── cleanup.sh             # Unsets environment variables
└── _font_configs/             # Store your .sh font configurations here
    ├── Sarasa Gothic.sh       # Example: Multi-zip configuration
    └── Noto Sans.sh           # Example: Single-zip with sub-paths
```

---

## Usage

1. **Requirement**: Ensure you have `curl`, `grep` (with Perl-regex `-P` support), and `unzip` installed.
2. **Full Reset & Download All**:

    ```sh
    sh run.sh
    ```

3. **Download Specific Font (Skips Reset)**:
    Pass the filename (without `.sh` extension) as an argument.

    ```sh
    sh run.sh "Sarasa Gothic"
    ```

4. **Output**:
    * `sources/`: Contains the downloaded `.zip` files.
    * `hinted/` / `unhinted/`: Extracted font files.
    * `hinted_only/` / `unhinted_only/`: Used if only one type of font is configured.

---

## Configuration Guide

To add a new font, create a `.sh` file in `_font_configs/`.

### Available Environment Variables

| Variable | Description | Example |
| :--- | :--- | :--- |
| `FONT_DOWNLOAD_SOURCE` | Downloader type (matches script name in `_scripts/`) | `github` |
| `FONT_GITHUB_REPO` | GitHub repository path | `be5invis/Sarasa-Gothic` |
| `FONT_GITHUB_TAG_NAME_PATTERN` | Regex to find a specific Tag | `NotoSans-v[.0-9]+` |
| `FONT_UNZIP_FILE_PATH_PATTERN` | Pattern for files inside the ZIP | `*.ttc` |
| `FONT_HINTED_ZIP_FILENAME_PATTERN` | Filename regex for Hinted ZIP | `Sarasa-SuperTTC-.*\.zip` |
| `FONT_ZIP_FILENAME_PATTERN` | (Single-ZIP) Filename regex for the ZIP | `NotoSans-v.*\.zip` |
| `FONT_UNZIP_HINTED_FILE_PATH_PATTERN`| (Single-ZIP) Internal path for Hinted | `*/hinted/ttf/*.ttf` |

---

## Technical Logic

The system utilizes Shell's `source` (`.`) and `export` mechanisms to manage the workflow:

1. **Argument Check**: `run.sh` checks if an argument is provided. If empty, it calls `reset.sh`; otherwise, it flags a specific target.
2. **Loading**: `run.sh` uses `. "./$config"` to load variables into the **Parent Shell**.
3. **Execution**: `run.sh` calls `sh "./_scripts/download-github.sh"`. The **Sub-shell** inherits the `export`ed variables.
4. **Cleanup**: `run.sh` calls `. ./_scripts/cleanup.sh` in the **Parent Shell** to wipe variables before the next iteration.

---

## Troubleshooting

* **Regex Compatibility**: The script uses `grep -oP`. Ensure your patterns are Perl-Compatible Regular Expressions (PCRE).
* **Filename Spaces**: Config files and arguments with spaces are supported (wrap them in quotes).
* **Rate Limiting**: GitHub may rate-limit your IP. Consider using a GitHub Token if downloading many fonts frequently.

---

## TODO List

* [ ] **Direct URL Support**: Implement `_scripts/download-url.sh` for non-API direct links.
* [ ] **Extended Compression Support**: Support for `.7z` and `.tar.gz` using `7z`.
    * [ ] <http://cheonhyeong.com/File/TH-Hak-4.0.0.7z>
    * [ ] <https://github.com/lxgw/LxgwXiHei>
    * [ ] <https://github.com/lxgw/LxgwNeoXiHei>
* [ ] **Direct Font Downloads**: Support downloading raw font files (non-archive).
* [ ] **Proxy Configuration**: Support for restricted network environments.
