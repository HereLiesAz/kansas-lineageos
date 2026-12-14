cd ~/kansas-src/scripts/release
rm -rf /tmp/evox-rel
./build-images.sh --tree ~/android/evox --out /tmp/evox-rel --init-boot ~/android/evox/out/target/product/kansas/init_boot.img --product kansas
echo DONE_EXIT=$?