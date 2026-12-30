#!/usr/bin/env bash
# Checks that apt can resolve the given packages using only the built repository.
#   check-repo.sh <repository dir> <package>...
set -euo pipefail
site=$(realpath "$1"); shift
t=$(mktemp -d); mkdir -p "$t/lists/partial" "$t/cache/archives/partial"; : > "$t/status"
echo "deb [signed-by=$site/darkland.gpg] file://$site stable main" > "$t/list"
opts=(-o APT::Architecture=arm -o APT::Architectures=arm -o Dir::Etc::sourcelist="$t/list"
      -o Dir::Etc::sourceparts=- -o Dir::State::lists="$t/lists" -o Dir::State::status="$t/status"
      -o Dir::Cache="$t/cache" -o APT::Sandbox::User="$(id -un)")
apt-get "${opts[@]}" update
apt-get "${opts[@]}" install --simulate "$@"
