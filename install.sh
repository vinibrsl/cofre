#!/bin/sh
set -eu

die() {
  printf 'install: %s\n' "$*" >&2
  exit 1
}

prefix="${PREFIX:-$HOME/.local}"
bindir="$prefix/bin"
repo_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
target="$repo_dir/bin/cofre"
link="$bindir/cofre"

case "$prefix" in
  /*) ;;
  *) die "PREFIX must be an absolute path: $prefix" ;;
esac

command -v gpg >/dev/null 2>&1 || die "gpg not found on PATH"
[ -f "$target" ] || die "missing file: $target"
[ -x "$target" ] || die "not executable: $target"

mkdir -p "$bindir"

if [ -e "$link" ] || [ -L "$link" ]; then
  [ -L "$link" ] || die "$link exists and is not a symlink"
  rm "$link"
fi

ln -s "$target" "$link"

printf 'installed %s -> %s\n' "$link" "$target"

case ":$PATH:" in
  *":$bindir:"*) ;;
  *) printf 'warning: %s is not on PATH\n' "$bindir" >&2 ;;
esac
