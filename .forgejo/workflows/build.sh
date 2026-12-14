#!/bin/bash
set -e
shopt -s nullglob

for pkgbuild in packages/*/PKGBUILD; do
  dir="$(dirname "$pkgbuild")"
  [[ ${CI_PIPELINE_FILES:-[]} == "[]" || $CI_PIPELINE_FILES == *"\"$dir/"* ]] || continue
  if [ -d "$dir/keys/pgp" ]; then
    sudo -u builder -H gpg --import "$dir"/keys/pgp/*
  fi
  (cd "$dir" && sudo -u builder -H makepkg -s --noconfirm)
done
