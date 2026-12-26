#!/bin/bash
# Обёртка git для CI: CocoaPods клонирует поды через абсолютный путь
# (/usr/local/bin/git). Повтор clone/fetch переживает curl 56 / early EOF.
set -u

real="__REAL_GIT__"
cmd="${1:-}"

case "$cmd" in
  clone|fetch|pull|ls-remote) ;;
  *) exec "$real" "$@" ;;
esac

dest=""
if [[ "$cmd" == "clone" ]]; then
  for arg in "$@"; do
    dest="$arg"
  done
fi

attempt=1
max=6
while true; do
  if "$real" "$@"; then
    exit 0
  fi
  status=$?
  if [[ "$attempt" -ge "$max" ]]; then
    exit "$status"
  fi
  echo "git $cmd failed (attempt $attempt/$max), retry" >&2
  if [[ -n "$dest" && "$dest" != -* && "$dest" != "." && "$dest" != "/" && "$dest" != *"://"* && -e "$dest" ]]; then
    rm -rf "$dest"
  fi
  sleep $((attempt * 4))
  attempt=$((attempt + 1))
done
