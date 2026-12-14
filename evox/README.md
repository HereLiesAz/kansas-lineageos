# Evolution X build

Differences from the LineageOS build, as used for the 12/13/2026 images:

- `evolution_kansas.mk`: copy into `device/motorola/kansas/`.
- `lineage_kansas-mk.patch`, `config-xml.patch` (display cutout position): apply
  with `patch -p1` from the tree root.
- `build.sh`, `images.sh`: the build and image scripts.
