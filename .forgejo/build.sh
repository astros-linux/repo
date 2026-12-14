#!/bin/bash
set -e
shopt -s nullglob

for pkgbuild in packages/*/PKGBUILD; do
  dir="$(dirname "$pkgbuild")"
  [[ -n ${BEFORE-} ]] && git diff --quiet "$BEFORE" HEAD -- "$dir" && continue
  if [ -d "$dir/keys/pgp" ]; then
    sudo -u builder -H gpg --import "$dir"/keys/pgp/*
  fi
  (cd "$dir" && sudo -u builder -H makepkg -s --noconfirm)
done
