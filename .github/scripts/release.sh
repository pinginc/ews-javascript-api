#!/usr/bin/env bash
set -euo pipefail

export SEMANTIC_RELEASE_PACKAGE
SEMANTIC_RELEASE_PACKAGE=$(node -p "require('./package.json').name")

if ! npm view "$SEMANTIC_RELEASE_PACKAGE" version >/dev/null 2>&1; then
  echo "::error::$SEMANTIC_RELEASE_PACKAGE is not on npm. Publish the first version by hand and add this workflow as its trusted publisher."
  exit 1
fi
if ! git rev-parse --verify --quiet refs/tags/v0.15.3 >/dev/null; then
  echo "::error::Tag v0.15.3 is missing. Tag the commit that matches the npm 0.15.3 tarball before releasing."
  exit 1
fi

export RELEASE_TOOLS="$RUNNER_TEMP/library-release-tools"
npm install --prefix "$RELEASE_TOOLS" --no-save --package-lock=false \
  'semantic-release@^25' 'conventional-changelog-conventionalcommits@^9' \
  '@semantic-release/commit-analyzer@^13' '@semantic-release/release-notes-generator@^14' \
  '@semantic-release/changelog@^7' '@semantic-release/git@^11' \
  '@semantic-release/github@^12' '@semantic-release/npm@^13'
unset NPM_TOKEN NODE_AUTH_TOKEN
node "$RELEASE_TOOLS/node_modules/semantic-release/bin/semantic-release.js" \
  --ci --extends ./.github/release.config.cjs
