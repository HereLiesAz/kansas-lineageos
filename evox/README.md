# Evolution X build

As used for the 12/13/2026 images (manifest branch `bka`, manifest commit 8727324;
project revisions were not pinned).

    mkdir evox && cd evox
    repo init -u https://github.com/Evolution-X/manifest -b bka
    repo sync

Then, with `REPO` as this repository and the current directory the tree root:

    mkdir -p device/motorola
    cp -r $REPO/device/motorola/kansas device/motorola/
    cp $REPO/evox/evolution_kansas.mk device/motorola/kansas/
    patch -p1 < $REPO/evox/lineage_kansas-mk.patch   # WITH_GMS
    patch -p1 < $REPO/evox/config-xml.patch          # display cutout position
    $REPO/scripts/apply-patches.sh .

Pull the IMS blobs as described in the top-level README ("Building"); the build
needs them.

Build and make the images:

- `build.sh`: `m evolution` for `lineage_kansas-bp4a-userdebug`.
- `images.sh`: runs `scripts/release/build-images.sh`.

Both scripts expect the tree at `~/android/evox` and this repository at
`~/kansas-src`; edit the paths otherwise.

Not tried from a fresh clone.
