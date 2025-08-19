#!/bin/bash
# Defaults
SOURCE_DIRECTORY="."
DESTINATION_DIRECTORY=""
FLAGS=()
TO_SET=false
RECURSIVE=true

usage() {
  cat <<EOF
Usage: $0 [--from <source_directory>] [--to <destination_directory>] [-a] [-i] [-v] [-r]

Options:
  --from <dir>   Source directory to search (default: current directory)
  --to <dir>     Destination directory to copy results (optional)
  -a             Include audio files
  -i             Include image files
  -v             Include video files
  -r             Search recursively (default: current directory only)

Behavior:
  - Without --to: print matching file paths only (no copying)
  - With --to and one media flag: print and copy directly into <dir>
  - With --to and multiple media flags: print and copy into <dir>/<Music|Pictures|Movies>
  - By default searches current directory only; use -r to search subdirectories
EOF
}

# Parse args
while [[ $# -gt 0 ]]; do
    case "$1" in
        --from)
            [[ -z "${2:-}" ]] && echo "Error: --from requires a directory" && usage && exit 1
        SOURCE_DIRECTORY="$2"; shift 2 ;;
        --to)
            [[ -z "${2:-}" ]] && echo "Error: --to requires a directory" && usage && exit 1
        DESTINATION_DIRECTORY="$2"; TO_SET=true; shift 2 ;;
        -a|-i|-v|-r)
        FLAGS+=("$1"); shift ;;
        -h|--help)
        usage; exit 0 ;;
        *)
        echo "Unknown argument: $1"; usage; exit 1 ;;
    esac
done

# Validate source
if [[ ! -d "$SOURCE_DIRECTORY" ]]; then
    echo "Error: Source directory not found: $SOURCE_DIRECTORY"
    exit 1
fi

# Default to all if no flags passed
if [[ ${#FLAGS[@]} -eq 0 ]]; then
    FLAGS=("-a" "-i" "-v")
fi

# Check for recursive flag and set search depth
RECURSIVE=false  # Default to non-recursive (current directory only)
FILTERED_FLAGS=()
for flag in "${FLAGS[@]}"; do
    if [[ "$flag" == "-r" ]]; then
        RECURSIVE=true
    else
        FILTERED_FLAGS+=("$flag")
    fi
done
FLAGS=("${FILTERED_FLAGS[@]}")

# Determine single vs multiple
MULTIPLE=false
[[ ${#FLAGS[@]} -gt 1 ]] && MULTIPLE=true

# Finder functions (null-delimited)
find_audio() { 
    local search_dir="$1"
    local depth_arg=""
    if [[ "$RECURSIVE" == "false" ]]; then
        depth_arg="-maxdepth 1"
    fi
    find "$search_dir" $depth_arg -type f \( -iname "*.mp3" -o -iname "*.wav" -o -iname "*.mid" -o -iname "*.m4a" -o -iname "*.flac" -o -iname "*.aac" \) -print0
}
find_image() { 
    local search_dir="$1"
    local depth_arg=""
    if [[ "$RECURSIVE" == "false" ]]; then
        depth_arg="-maxdepth 1"
    fi
    find "$search_dir" $depth_arg -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.kra" -o -iname "*.png" -o -iname "*.gif" -o -iname "*.bmp" -o -iname "*.tiff" -o -iname "*.webp" -o -iname "*.svg" \) -print0
}
find_video() { 
    local search_dir="$1"
    local depth_arg=""
    if [[ "$RECURSIVE" == "false" ]]; then
        depth_arg="-maxdepth 1"
    fi
    find "$search_dir" $depth_arg -type f \( -iname "*.mp4" -o -iname "*.mov" -o -iname "*.mkv" -o -iname "*.avi" -o -iname "*.flv" -o -iname "*.webm" \) -print0
}

# Process a media kind: always print, optionally copy
process_media() {
    local kind="$1" src="$2"
    case "$kind" in
        audio)
            echo -e "\033[1;48;5;11;30mSearching for audio files in $src\033[0m:";
            find_audio "$src" | while IFS= read -r -d '' file; do
                echo "$file"  # always print
                if $TO_SET; then
                    local target_dir
                    if $MULTIPLE; then
                        target_dir="$DESTINATION_DIRECTORY/Music"
                    else
                        target_dir="$DESTINATION_DIRECTORY"
                    fi
                    mkdir -p "$target_dir"
                    cp -p "$file" "$target_dir/"
                fi
            done
        ;;
        image)
            echo -e "\033[1;48;5;12;30mSearching for image files in $src\033[0m:";
            find_image "$src" | while IFS= read -r -d '' file; do
                echo "$file"  # always print
                if $TO_SET; then
                    local target_dir
                    if $MULTIPLE; then
                        target_dir="$DESTINATION_DIRECTORY/Pictures"
                    else
                        target_dir="$DESTINATION_DIRECTORY"
                    fi
                    mkdir -p "$target_dir"
                    cp -p "$file" "$target_dir/"
                fi
            done
        ;;
        video)
            echo -e "\033[1;48;5;13;30mSearching for video files in $src\033[0m:";
            find_video "$src" | while IFS= read -r -d '' file; do
                echo "$file"  # always print
                if $TO_SET; then
                    local target_dir
                    if $MULTIPLE; then
                        target_dir="$DESTINATION_DIRECTORY/Movies"
                    else
                        target_dir="$DESTINATION_DIRECTORY"
                    fi
                    mkdir -p "$target_dir"
                    cp -p "$file" "$target_dir/"
                fi
            done
        ;;
    esac
}

# Execute based on flags
for FLAG in "${FLAGS[@]}"; do
    case "$FLAG" in
        -a) process_media audio "$SOURCE_DIRECTORY" ;;
        -i) process_media image "$SOURCE_DIRECTORY" ;;
        -v) process_media video "$SOURCE_DIRECTORY" ;;
        *) echo "Invalid flag: $FLAG. Use -a, -i, or -v."; exit 1 ;;
    esac
done
