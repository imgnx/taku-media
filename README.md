
# `taku-media`

A `sh` script to gather media files (ie. from your `~/Downloads`) for organization.

## Usage:

`$0 [--from <source_directory>] [--to <destination_directory>] [-a] [-i] [-v] [           ]`
                  
## Options: 

### `--from <dir>`
 Source directory to search (default: current directory) 

### `--to <dir>`
 Destination directory to copy results (optional)

### `-a`
 Include audio files

### `-i`
 Include image files

### `-v`
 Include video files

### `-r`
 Search recursively (include subdirectories; default is current directory only)

### Behavior:
- Default (`--from` optional)
      - Print matching file paths only (no copying)

- When `--to` is supplied with one media type (`-a`, `-i`, or `-v`):
      - Print and copy directly into `<dir>`

- `--to` **and more than one media type** (`-aiv`)
      - Print and copy into `<dir>/<audio|image|video>`

                         No media type is defined
      - Treated as `-aiv` — searching for **all media types**.