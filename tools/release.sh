#!/usr/bin/env bash
# Cuts a release: runs the checks, sets the version, commits, tags and pushes. The pushed tag makes
# .github/workflows/release.yml build it and upload it to CurseForge.
#   tools/release.sh 1.0.0 [--yes]    asks before pushing unless --yes
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${1:-}"
die() { echo "error: $*" >&2; exit 1; }
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "usage: tools/release.sh X.Y.Z [--yes]"
[[ "$(git rev-parse --abbrev-ref HEAD)" == main ]] || die "not on main"
git rev-parse -q --verify "refs/tags/v$VERSION" >/dev/null && die "tag v$VERSION already exists"
[[ "$(grep -m1 '^## ' CHANGELOG.md)" == "## $VERSION" ]] || die "'## $VERSION' must be the first entry in CHANGELOG.md"
grep -q '^## X-Curse-Project-ID: [0-9]' SuitYourself.toc || die "SuitYourself.toc has no CurseForge project ID yet"
tools/check.sh
sed -i "s/^## Version: .*/## Version: $VERSION/" SuitYourself.toc
git add -A
git diff --cached --quiet || git commit -q -m "Release $VERSION"
if [[ "${2:-}" != --yes ]]; then
    read -r -p "Tag v$VERSION and push to origin now? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || exit 0
fi
git tag -a "v$VERSION" -m "Suit Yourself $VERSION"
git push origin main "v$VERSION"
