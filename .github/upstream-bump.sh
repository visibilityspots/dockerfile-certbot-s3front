#!/usr/bin/env bash
# Bring certbot in this repo to the latest PyPI release, in place.
#
# The image follows certbot: the `certbot==` pin in requirements.txt is its
# version. The other pins stay as they are. Called by the upstream-watch workflow
# (visibilityspots/github-workflows) from the repo root; prints the version.
#
#   .github/upstream-bump.sh             latest certbot
#   .github/upstream-bump.sh 5.9.0       a given release (workflow test runs)
#   .github/upstream-bump.sh --current   print the version in the repo, change nothing
set -euo pipefail

cur_version=$(sed -n 's/^certbot==//p' requirements.txt | head -n 1)
[ -n "$cur_version" ] || { echo "cannot read certbot== from requirements.txt" >&2; exit 2; }
[ "${1:-}" = --current ] && { echo "$cur_version"; exit 0; }

if [ -n "${1:-}" ]; then
  version=$1
else
  version=$(curl -fsSL https://pypi.org/pypi/certbot/json | jq -r .info.version)
  [ "$(printf '%s\n%s\n' "$cur_version" "$version" | sort -V | tail -n 1)" = "$version" ] || version=$cur_version
fi
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "unexpected certbot version: $version" >&2; exit 2; }

if [ "$version" != "$cur_version" ]; then
  sed -i "s/^certbot==.*/certbot==${version}/" requirements.txt
  grep -qx "certbot==${version}" requirements.txt || { echo "certbot pin not bumped" >&2; exit 3; }
fi

echo "$version"
