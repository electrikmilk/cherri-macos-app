#!/bin/sh
set -e

PATH=/usr/bin:/usr/local/bin:/opt/local/bin:/bin:/opt/homebrew/bin:$PATH
hash -r git
hash -r yarn
hash -r cp

cd "$(dirname "$0")"

# Updating an existing checkout would reset a newly pulled preview to the pinned commit.
if [ ! -f Cherri/PreviewShortcut/package.json ]; then
    git submodule update --init --recursive Cherri/PreviewShortcut
fi

# Build outside the repo: node_modules is thousands of files, which stalls folders synced by iCloud.
build_directory="$(mktemp -d)"
trap 'rm -rf "$build_directory"' EXIT

cp -R Cherri/PreviewShortcut/. "$build_directory"
(cd "$build_directory" && yarn install --frozen-lockfile && yarn build)

cp "$build_directory/dist/main.mjs" Cherri/Preview/main.mjs
cp "$build_directory/dist/main.css" Cherri/Preview/main.css
