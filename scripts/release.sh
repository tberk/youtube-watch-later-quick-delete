#!/usr/bin/env bash
# Prepares a release: bumps the version, dates the changelog, runs the checks,
# commits, tags and builds the zip in dist/. Asks before pushing.
#
# Usage: ./scripts/release.sh 1.3.0
set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }

cd "$(dirname "$0")/.."

version=${1:-}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "usage: $0 x.y.z"
tag="v$version"
repo_url="https://github.com/tberk/youtube-watch-later-quick-delete"

for cmd in git jq node npx perl zip; do
  command -v "$cmd" >/dev/null || die "$cmd is required"
done

# The release must start from a clean main that matches origin.
[[ $(git branch --show-current) == main ]] || die "switch to main first"
[[ -z $(git status --porcelain) ]] || die "working tree is not clean"
git fetch --quiet --tags origin main
[[ $(git rev-parse HEAD) == $(git rev-parse origin/main) ]] ||
  die "main is not in sync with origin/main"
! git rev-parse --quiet --verify "refs/tags/$tag" >/dev/null ||
  die "tag $tag already exists"

current=$(jq -r .version manifest.json)
[[ $version != "$current" ]] || die "manifest.json is already at $version"
newest=$(printf '%s\n%s\n' "$current" "$version" | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)
[[ $newest == "$version" ]] || die "$version is lower than the current $current"

# There must be release notes waiting under [Unreleased].
notes=$(awk '/^## \[Unreleased\]/{f=1; next} /^## \[/{f=0} f' CHANGELOG.md | grep -c '[^[:space:]]' || true)
[[ $notes -gt 0 ]] || die "CHANGELOG.md has nothing under [Unreleased]"

echo "==> Running checks"
node --check src/content.js
for f in manifest.json _locales/*/messages.json; do jq empty "$f"; done
npx --yes web-ext@8 lint --self-hosted --ignore-files 'docs/**' 'store/**' 'scripts/**'

echo "==> Bumping $current -> $version"
V="$version" perl -pi -e 's/^(\s*"version":\s*)"[^"]*"/$1"$ENV{V}"/' manifest.json
[[ $(jq -r .version manifest.json) == "$version" ]] || die "could not update manifest.json"

V="$version" PREV="$current" DATE="$(date +%Y-%m-%d)" URL="$repo_url" perl -0pi -e '
  s/^## \[Unreleased\]\n\n/## [Unreleased]\n\n## [$ENV{V}] - $ENV{DATE}\n\n/m
    or die "no [Unreleased] heading\n";
  s{^\[Unreleased\]: .*$}{[Unreleased]: $ENV{URL}/compare/v$ENV{V}...HEAD\n[$ENV{V}]: $ENV{URL}/compare/v$ENV{PREV}...v$ENV{V}}m
    or die "no [Unreleased] link\n";
' CHANGELOG.md

git add manifest.json CHANGELOG.md
git commit --quiet -m "chore(release): $version"
# Annotated, so it is pushed alongside the commit (git push --follow-tags).
git tag -a "$tag" -m "$tag"

echo "==> Packaging"
zip_path=$(./scripts/package.sh)

echo
git --no-pager show --stat --oneline HEAD
echo
echo "Committed and tagged $tag. Zip: $zip_path"
echo

read -r -p "Push main and $tag to origin now? [y/N] " answer
if [[ $answer =~ ^[Yy]$ ]]; then
  git push --atomic origin main "$tag"
  echo
  echo "Pushed. The release workflow will attach the zip to:"
  echo "  $repo_url/releases/tag/$tag"
else
  echo "Not pushed. When ready:"
  echo "  git push --atomic origin main $tag"
  echo "To undo instead:"
  echo "  git tag -d $tag && git reset --hard HEAD~1"
fi
