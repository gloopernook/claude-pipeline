#!/usr/bin/env bash
# Keeps the pipeline in this repo and in ~/.claude in step. Works on macOS and in Git Bash on Windows.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target="${CLAUDE_HOME:-$HOME/.claude}"

files() {
    (cd "$repo" && find agents commands skills -type f | sort)
}

status() {
    local changed=0
    while read -r file; do
        if [ ! -f "$target/$file" ]; then
            echo "missing   $file"
            changed=1
        elif ! cmp -s "$repo/$file" "$target/$file"; then
            echo "differs   $file"
            changed=1
        fi
    done < <(files)
    [ "$changed" -eq 0 ] && echo "in sync"
    return 0
}

install() {
    local backup="$target/.pipeline-backup/$(date +%Y%m%d-%H%M%S)"
    while read -r file; do
        if [ -f "$target/$file" ] && ! cmp -s "$repo/$file" "$target/$file"; then
            mkdir -p "$(dirname "$backup/$file")"
            cp "$target/$file" "$backup/$file"
            echo "backed up $file"
        fi
        if ! cmp -s "$repo/$file" "$target/$file" 2>/dev/null; then
            mkdir -p "$(dirname "$target/$file")"
            cp "$repo/$file" "$target/$file"
            echo "installed $file"
        fi
    done < <(files)
    [ -d "$backup" ] && echo "Backups in $backup"
    return 0
}

collect() {
    while read -r file; do
        if [ -f "$target/$file" ] && ! cmp -s "$repo/$file" "$target/$file"; then
            cp "$target/$file" "$repo/$file"
            echo "collected $file"
        fi
    done < <(files)
    echo "Review with: git -C \"$repo\" diff"
}

case "${1:-}" in
    status) status ;;
    install) install ;;
    collect) collect ;;
    *)
        echo "Usage: $0 status | install | collect"
        echo "  status   show which pipeline files differ between this repo and $target"
        echo "  install  copy the repo's files into $target (changed local files are backed up first)"
        echo "  collect  copy changed files from $target back into this repo"
        exit 1
        ;;
esac
