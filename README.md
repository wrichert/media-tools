# media-tools

A small collection of scripts for working with media files.

## `fetch_media.sh`

Organize photos and videos into date-based directories using ExifTool.

### Requirements

- `bash`
- [`exiftool`](https://exiftool.org/)
  - macOS: `brew install exiftool`
  - Debian/Ubuntu: `sudo apt install libimage-exiftool-perl`

### Usage

```sh
./fetch_media.sh [--dry-run] [PATH_OR_GLOB]...
```

Examples:

```sh
./fetch_media.sh '/media/nikon/DCIM/*'
./fetch_media.sh --dry-run '/media/nikon/DCIM/*'
./fetch_media.sh /media/nikon/DCIM/100NIKON
```

With no arguments, the script defaults to `/media/nikon/DCIM/*`.

Each argument may be a directory or a glob pattern. Multiple arguments and
newline-separated patterns in a single argument are accepted.

### What it does

For each matching directory, files ending in `mpg`, `mts`, `avi`, `jpg`,
`jpeg`, `mov`, and `mp4` are renamed into date-based subdirectories using the
`CreateDate` metadata field, falling back to `FileModifyDate` when
`CreateDate` is missing. Companion files `*.mp4.thm` and `*.mp4.tnl` are
treated as `mp4` and `jpg`, and `*.m4v` files are treated as `mp4`.

The resulting names use:

```text
%Y-%m-%d/%Y-%m-%d_%H-%M-%S[-N].<extension>
```

Date directories are created relative to the current working directory, so
run the script from the directory where you want the organized folders to
appear.

### Warning

**This script renames and moves your files in place.** Back up your media
before running it, and use `--dry-run` first to preview the `exiftool`
commands without changing any files.

Note that `--dry-run` does not move files, so commands for both `CreateDate`
and `FileModifyDate` may be shown for the same files.

### Options

- `-n`, `--dry-run` — Print the `exiftool` commands instead of running them.
- `-h`, `--help` — Show help and exit.

## `copy_panasonic_videos.sh`

Copy Panasonic AVCHD `.mts` clips from an SD card into the current directory,
naming each copy with the source file's modification timestamp.

### Requirements

- `bash`
- `cp` and `date` (uses `date -r FILE`, which works on both GNU and BSD/macOS
  `date` when the option comes before the format string)

### Usage

```sh
./copy_panasonic_videos.sh [SD_STREAM_DIR] [PREFIX]
```

Defaults:

- `SD_STREAM_DIR`: `/media/CAM_SD/PRIVATE/AVCHD/BDMV/STREAM/`
- `PREFIX`: `Familie_`

Examples:

```sh
./copy_panasonic_videos.sh
./copy_panasonic_videos.sh /path/to/AVCHD/BDMV/STREAM/ holiday_
```

Files are copied into the current directory as `<PREFIX>YYYY-MM-DD_HH-MM-SS.mts`.
`cp -via` is used, so existing files are not overwritten without confirmation.

## `sync-bilder-wd.sh`

Sync a photo directory to another location with `rsync`.

### Requirements

- `bash`
- `rsync`

### Usage

```sh
./sync-bilder-wd.sh DEST
./sync-bilder-wd.sh [SOURCE] DEST
```

With one argument, `SOURCE` defaults to `~/Bilder/`.

Example:

```sh
./sync-bilder-wd.sh /media/DRIVE_ID/photos/Bilder
```

## `find_duplicates.sh`

Search recursively from the current directory for files named `x.y` and
`x-1.y` that have the same size. This is useful for spotting files that ended
up with a collision suffix (for example `..._P0000001-1.jpg` next to
`..._P0000001.jpg`).

### Requirements

- `zsh`
- macOS/BSD `stat` (uses `stat -f "%z"`)

### Usage

```sh
cd /path/to/media
/path/to/media-tools/find_duplicates.sh
```

The script only reports matches; it does not delete or modify files.

## License

MIT — see [LICENSE](LICENSE).
