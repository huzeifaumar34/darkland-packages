#!/usr/bin/env bash
# Builds a signed APT repository.
#   build-repo.sh <dir with .deb files> <output dir>
# The signing key must already be in the GnuPG keyring ($GNUPGHOME).
set -euo pipefail
in=$(realpath "$1")
mkdir -p "$2"
out=$(realpath "$2")

pool=$out/pool/main
bin=$out/dists/stable/main/binary-arm
mkdir -p "$pool" "$bin"

# -static packages are large and rarely needed; Pages is limited to about 1 GB.
while IFS= read -r -d '' deb; do
    name=$(basename "$deb")
    cp "$deb" "$pool/${name//:/.}" # ':' (epoch) is awkward in URLs
done < <(find "$in" -type f -name '*.deb' ! -name '*-static_*' -print0)

compgen -G "$pool/*.deb" >/dev/null || { echo "no .deb files found" >&2; exit 1; }

cd "$out"
dpkg-scanpackages -m pool > "$bin/Packages"
gzip -9nkf "$bin/Packages"

(
    cd dists/stable
    printf 'Origin: DARKLAND\nLabel: DARKLAND\nSuite: stable\nCodename: stable\n'
    printf 'Components: main\nArchitectures: arm\nDate: %s\n' "$(LC_ALL=C date -Ru)"
    echo 'SHA256:'
    for f in main/binary-arm/Packages main/binary-arm/Packages.gz; do
        printf ' %s %s %s\n' "$(sha256sum "$f" | cut -d' ' -f1)" "$(stat -c%s "$f")" "$f"
    done
) > dists/stable/Release

gpg --batch --yes --clearsign -o dists/stable/InRelease dists/stable/Release
gpg --batch --yes --armor --detach-sign -o dists/stable/Release.gpg dists/stable/Release
gpg --batch --yes --export -o darkland.gpg
gpg --batch --yes --armor --export -o darkland.asc

cat > index.html <<HTML
<!doctype html>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>DARKLAND packages</title>
<h1>DARKLAND packages</h1>
<p>APT repository (32-bit ARM) for <a href="https://github.com/huzeifaumar34/DARKLAND">DARKLAND</a>.</p>
<p>The packages are built from <a href="https://github.com/termux/termux-packages">termux-packages</a>
with the package name changed to <code>dev.darkland</code>, using the workflows in the DARKLAND repository.
Each package keeps its own licence; the source locations and build scripts are in termux-packages.</p>
<p>Public key: <a href="darkland.asc">darkland.asc</a></p>
HTML

size=$(du -sm "$out" | cut -f1)
echo "packages: $(grep -c '^Package:' "$bin/Packages"), size: ${size} MB"
[ "$size" -lt 950 ] || { echo "too large for GitHub Pages" >&2; exit 1; }
