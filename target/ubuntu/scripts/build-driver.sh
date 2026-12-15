#!/bin/bash

. $GITHUB_ACTION_PATH/scripts/conf.sh

set -e
set -x

# Ubuntu's libdrm has no omap on x86. Build it outside the cached ~/x11, so that
# it never replaces the system libdrm for the xserver build.
if grep -qs libdrm_omap configure.ac; then
    export X11_PREFIX="$HOME/drm-omap"
    . $GITHUB_ACTION_PATH/scripts/util.sh
    mkdir -p "$X11_BUILD_DIR"
    ( cd "$X11_BUILD_DIR" && build_meson drm $(fdo_mirror drm) main "" -Domap=enabled )
fi

export CFLAGS="$CFLAGS -Wall"

./autogen.sh # --prefix=$X11_PREFIX
make -j # install
