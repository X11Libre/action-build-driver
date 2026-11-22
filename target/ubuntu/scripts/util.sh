. $GITHUB_ACTION_PATH/scripts/conf.sh

fdo_mirror() {
    local name="$1"
    echo -n "https://github.com/X11Libre/mirror.fdo.$name.git"
}

# run a network command, retrying on transient failures
retry() {
    local _retry_n=1
    until "$@"; do
        if [ $_retry_n -ge 5 ]; then
            echo "giving up after $_retry_n attempts: $*"
            return 1
        fi
        echo "attempt $_retry_n failed, retrying in 10s: $*"
        _retry_n=$((_retry_n + 1))
        sleep 10
    done
}

clone_source() {
    local pkgname="$1"
    local url="$2"
    local ref="$3"
    local commit="$4"

    if [ ! -f $pkgname/.git/config ]; then
        echo "need to clone $pkgname"
        if [ "$commit" ]; then
            retry git clone $url $pkgname --branch=$ref
        else
            retry git clone $url $pkgname --branch=$ref --depth 1
        fi
    else
        echo "already cloned $pkgname"
    fi

    if [ "$commit" ]; then
        ( cd $pkgname && git checkout -f "$commit" )
    fi
}

build_meson() {
    local pkgname="$1"
    local url="$2"
    local ref="$3"
    local commit="$4"
    shift
    shift
    shift
    shift || true
    if [ -f $X11_PREFIX/$pkgname.DONE ]; then
        echo "package $pkgname already built"
    else
        clone_source "$pkgname" "$url" "$ref" "$commit"
        (
            cd $pkgname
            meson "$@" build -Dprefix=$X11_PREFIX
            ninja -j${CI_CONCURRENT:-4} -C build install
        )
        touch $X11_PREFIX/$pkgname.DONE
    fi
}

build_ac() {
    local pkgname="$1"
    local url="$2"
    local ref="$3"
    local commit="$4"
    shift
    shift
    shift
    shift || true
    if [ -f $X11_PREFIX/$pkgname.DONE ]; then
        echo "package $pkgname already built"
    else
        clone_source "$pkgname" "$url" "$ref" "$commit"
        (
            cd $pkgname
            ./autogen.sh --prefix=$X11_PREFIX
            make -j${CI_CONCURRENT:-4} install
        )
        touch $X11_PREFIX/$pkgname.DONE
    fi
}

build_drv_ac() {
    local pkgname="$1"
    local url="$2"
    local ref="$3"
    local commit="$4"
    shift
    shift
    shift
    shift || true
    clone_source "$pkgname" "$url" "$ref" "$commit"
    (
        cd $pkgname
        ./autogen.sh # --prefix=$X11_PREFIX
        make -j${CI_CONCURRENT:-4} # install
    )
}
