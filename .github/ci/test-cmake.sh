#!/usr/bin/env bash
# Run from the source root with FC, BUILD_TYPE, and BUILD_SHARED set.
set -euo pipefail
work=$(mktemp -d "${RUNNER_TEMP:-/tmp}/parameter-list.XXXXXXXX")
echo "Testing in $work"
export CMAKE_BUILD_TYPE="$BUILD_TYPE"

build_and_test() {
    cmake --build "$1" --parallel
    ctest --test-dir "$1" --output-on-failure --no-tests=error "${@:2}"
}

check_install() {
    local prefix="$work/$1-install"
    cmake --install "$work/$1" --prefix "$prefix"
    cmake -S test/packaging -B "$work/$1-consumer" \
        -DCMAKE_PREFIX_PATH="$prefix${2:+;$2}"
    build_and_test "$work/$1-consumer"
}

echo "::group::Standalone build with downloaded fYAJL"
cmake -S . -B "$work/standalone" -DBUILD_SHARED_LIBS="$BUILD_SHARED" \
    -DPARAMETER_LIST_FYAJL_PROVIDER=FETCH
build_and_test "$work/standalone"
check_install standalone
echo "::endgroup::"

echo "::group::Standalone build with preinstalled fYAJL"
cmake -S . -B "$work/system" -DBUILD_SHARED_LIBS="$BUILD_SHARED" \
    -DPARAMETER_LIST_FYAJL_PROVIDER=SYSTEM \
    -DCMAKE_PREFIX_PATH="$work/standalone-install"
build_and_test "$work/system"
check_install system "$work/standalone-install"
test ! -d "$work/system-install/lib/cmake/fYAJL"
echo "::endgroup::"

# Reuse the downloaded sources, but build fYAJL as part of the parent.
embedded_options=(
    "-DBUILD_SHARED_LIBS=$BUILD_SHARED"
    -DPARAMETER_LIST_FYAJL_PROVIDER=FETCH
    "-DFETCHCONTENT_SOURCE_DIR_FYAJL=$work/standalone/_deps/fyajl-src"
)
echo "::group::Embedded library, installation and optional tests"
cmake -S test/embedding -B "$work/embedded" "${embedded_options[@]}"
build_and_test "$work/embedded"
cmake --install "$work/embedded" --prefix "$work/default-install"
test ! -s "$work/embedded/install_manifest.txt"
cmake -S test/embedding -B "$work/embedded" -DPARAMETER_LIST_ENABLE_INSTALL=ON
build_and_test "$work/embedded"
check_install embedded
cmake -S test/embedding -B "$work/embedded" -DPARAMETER_LIST_BUILD_TESTING=ON
build_and_test "$work/embedded" -R '^parameter_list[.]'
echo "::endgroup::"

echo "::group::Embedded library with EXCLUDE_FROM_ALL"
cmake -S test/embedding -B "$work/excluded" "${embedded_options[@]}" \
    -DEXCLUDE_PARAMETER_LIST=ON -DPARAMETER_LIST_ENABLE_INSTALL=ON
build_and_test "$work/excluded"
cmake --install "$work/excluded" --prefix "$work/excluded-install"
test ! -s "$work/excluded/install_manifest.txt"
echo "::endgroup::"
