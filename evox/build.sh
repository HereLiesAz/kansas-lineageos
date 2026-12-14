cd ~/android/evox
export CCACHE_DIR=$HOME/.ccache-evox
export LC_ALL=C USE_CCACHE=1 CCACHE_EXEC=$(which ccache) WITH_GMS=false
source build/envsetup.sh >/dev/null 2>&1
lunch lineage_kansas-bp4a-userdebug > $HOME/lunch.out 2>&1
m evolution -j8
echo BUILD_EXIT=$?