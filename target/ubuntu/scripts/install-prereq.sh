#!/bin/bash

set -e

. $GITHUB_ACTION_PATH/scripts/conf.sh
. $GITHUB_ACTION_PATH/scripts/util.sh

mkdir -p $X11_BUILD_DIR
cd $X11_BUILD_DIR

# 2.4.121 is the minimum: a newer system libdrm must win, Mesa's dri.pc may need it
if ! pkg-config --atleast-version=2.4.121 libdrm; then
build_meson drm         $(fdo_mirror drm)           libdrm-2.4.121      ""  -Dfreedreno=enabled
fi
build_meson libxcvt     $(fdo_mirror libxcvt)       libxcvt-0.1.0
build_ac    xorgproto   $(fdo_mirror xorgproto)     xorgproto-2024.1
