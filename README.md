# Parameter List

A Fortran library for passing named values between procedures and reading
and writing JSON. A list can contain scalars, vectors, matrices, and nested
lists. See the [user guide](doc/sphinx/parameter_lists.rst) for the API
and the restrictions on values that can be represented in JSON.

## Build with fpm

The Fortran Package Manager (tested with fpm 0.13.0) reads the package
version from `VERSION` and fetches fYAJL from Git at tag `v2.1.1`.
Run these commands from the repository root.

```sh
fpm build
fpm test
fpm run --example parameter_list_example
fpm run --example json_input_example -- example/input.json
fpm install --profile release --prefix /path/to/install
```

To use a local checkout in another fpm project, add this dependency to
the application's `fpm.toml`. The path is relative to that manifest.

```toml
[dependencies]
parameter-list = { path = "external/parameter-list" }
```

The application can use `parameter_list_type` and `parameter_list_json`
directly. Run `(cd test/packaging && fpm run)` from this repository to
check a sample application that parses JSON through the dependency.

## Build and test with CMake

Use CMake 3.21 or newer and a modern Fortran compiler.

```sh
cmake -S . -B build
cmake --build build
(cd build && ctest --output-on-failure)
build/example/parameter_list_example
build/example/json_input_example example/input.json
```

Standalone builds always include tests and examples. Static libraries use
position-independent code by default so you can link them into shared
libraries. Configure with `-DCMAKE_POSITION_INDEPENDENT_CODE=OFF` to disable it.

### Select the JSON parser dependency

Parameter List uses [fYAJL](https://github.com/nncarlson/fyajl) for JSON input.
If the parent project already defines `fYAJL::fyajl`, Parameter List uses that
target in every mode. Otherwise, choose a provider at configuration time with
`-DPARAMETER_LIST_FYAJL_PROVIDER=<mode>`.

| Mode | Behavior |
| --- | --- |
| `AUTO` (default) | Look for an installed fYAJL 2.x package, then fetch v2.1.1 if missing. |
| `SYSTEM` | Require an installed fYAJL 2.x package. Never download it. |
| `FETCH` | Build fYAJL from source without searching for an installed package. |

Use `-DCMAKE_PREFIX_PATH=/path/to/fyajl` to locate an installation built
with a compatible Fortran compiler. To build offline from a local checkout
of v2.1.1, use `FETCH` with `-DFETCHCONTENT_SOURCE_DIR_FYAJL=/path/to/fyajl`.

CMake installs fetched fYAJL alongside Parameter List. This can
replace an existing fYAJL in the destination prefix. To reuse that installation,
set `CMAKE_INSTALL_PREFIX` at configure time and select `SYSTEM`. A prefix passed
only to `cmake --install` does not affect the earlier dependency search.

## Install and use the library with CMake

After a standalone build, install to a prefix of your choice.

```sh
cmake --install build --prefix /path/to/install
```

The default standalone build produces a shared library. Configure with
`-DBUILD_SHARED_LIBS=OFF` for a static library. The installation includes the
Fortran modules, CMake package files, and licenses. Use a compatible Fortran
compiler and module naming convention in the consuming project.

```cmake
find_package(ParameterList CONFIG REQUIRED)
add_executable(myapp main.F90)
target_link_libraries(myapp PRIVATE ParameterList::parameter_list)
```

Pass `-DCMAKE_PREFIX_PATH=/path/to/install` when configuring the application.
If fYAJL is installed separately, include its prefix in `CMAKE_PREFIX_PATH`
as well. The Parameter List package locates fYAJL automatically.
To verify an installation with the sample consumer, run these commands from
the Parameter List source directory.

```sh
cmake -S test/packaging -B build/consumer -DCMAKE_PREFIX_PATH=/path/to/install
cmake --build build/consumer
ctest --test-dir build/consumer --output-on-failure
```

## Embed in a CMake project

Add the source tree to your project and link the library to your application.

```cmake
add_subdirectory(external/parameter-list)
add_executable(myapp main.F90)
target_link_libraries(myapp PRIVATE ParameterList::parameter_list)
```

The library supplies the module search path for `parameter_list_type` and
`parameter_list_json`. Embedded builds inherit the parent's settings for
position-independent code and build only the library by default.

Installing the parent project also installs ParameterList and any fYAJL
it fetched. Use `add_subdirectory(external/parameter-list EXCLUDE_FROM_ALL)`
to omit both from the parent installation.

To include the tests, set `PARAMETER_LIST_BUILD_TESTING` to `ON` before
`add_subdirectory()`. You can then run them from the library's build directory
with `ctest`. To include them in the parent's test suite, also call
`enable_testing()` in the top-level project.

CTest names start with `parameter_list.`. For example, the test
`parameter_list.json` runs the executable `parameter_list_json`.

With Intel Fortran, use the same module procedure naming convention for the
library and application. If you use `-standard-semantics` or an explicit naming
option, set it in the toolchain or with `add_compile_options()` before
`add_subdirectory()` and `add_executable()`.

## Documentation

Run these commands in a Python virtual environment and open
`build/html/index.html`.

```sh
python -m pip install -r doc/sphinx/requirements.txt
sphinx-build -W -b html -d build/doctrees doc/sphinx build/html
```

To include the documentation in a standalone CMake build, activate the
same environment before configuring so CMake can find `sphinx-build`.

```sh
cmake -S . -B build -DBUILD_HTML=ON
cmake --build build
```

Use `cmake --build build --target parameter-list-doc` to rebuild only the
documentation. Both approaches produce `build/html/index.html`.
`BUILD_HTML` defaults to `OFF` and applies only to standalone builds.

To publish, select GitHub Actions as the source in the repository's Pages
settings and manually run **Publish documentation** on `master`.

## Versioning

Published releases follow [Semantic Versioning](https://semver.org/).
Tag each release as `vX.Y.Z`, matching the numeric version in `VERSION`.
Immediately after a release, update `VERSION` on `master` to the next
intended release number.

Sphinx displays the numeric version at a matching release tag. Other
checkouts include a development suffix and the short commit ID, for example
`1.1.0-dev+gabcdef1`. Source archives without Git metadata display only the
number in `VERSION`, so use a release tag to identify published source.

## Origins

Extracted from [Petaca](https://github.com/nncarlson/petaca/tree/8f51d4c3079b3580c45f6562e5020a2f08acddaf)
under the [MIT license](LICENSE).
