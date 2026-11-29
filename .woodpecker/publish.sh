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

for pkg in packages/*/*.pkg.tar.zst; do
  [[ $pkg == *-debug-* ]] && continue
  curl -X PUT \
    https://code.astros-linux.org/api/packages/AstrOS/arch/repo \
    --user "astros-packages:$FORGEJO_TOKEN" \
    --header "Content-Type: application/octet-stream" \
    --data-binary "@$pkg"
done
