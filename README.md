# darkland-packages

APT repository (32-bit ARM) for [DARKLAND](https://github.com/huzeifaumar34/DARKLAND),
published at <https://huzeifaumar34.github.io/darkland-packages/>.

Add a line to `sources.txt` to publish the `.deb` files of another DARKLAND build.

## Use it inside DARKLAND

```
curl -fsSLo $PREFIX/etc/apt/trusted.gpg.d/darkland.gpg https://huzeifaumar34.github.io/darkland-packages/darkland.gpg
echo "deb https://huzeifaumar34.github.io/darkland-packages stable main" > $PREFIX/etc/apt/sources.list
apt update
```

The packages are built from [termux-packages](https://github.com/termux/termux-packages)
with the package name changed to `dev.darkland`. Each keeps its own licence.
