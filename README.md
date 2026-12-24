# Parameter List

A Fortran library for passing named values between procedures and reading
and writing JSON. A list can contain scalars, vectors, matrices, and nested
lists. See the [user guide](doc/sphinx/parameter_lists.rst) for the API
and the restrictions on values that can be represented in JSON.

## Build and test

Use CMake 3.21 or newer and a modern Fortran compiler.

```sh
cmake -S . -B build
cmake --build build
(cd build && ctest --output-on-failure)
build/examples/parameter_list_example
build/examples/json_input_example examples/input.json
```

Standalone builds always include tests and examples. Static libraries use
position-independent code by default so you can link them into shared
libraries. Configure with `-DCMAKE_POSITION_INDEPENDENT_CODE=OFF` to disable it.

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

To publish, select GitHub Actions as the source in the repository's Pages
settings and manually run **Publish documentation** on `master`.

## Origins

Extracted from [Petaca](https://github.com/nncarlson/petaca/tree/8f51d4c3079b3580c45f6562e5020a2f08acddaf)
under the [MIT license](LICENSE). The native Fortran JSON parser from
fYAJL is vendored in `src/fyajl_parser_type.F90` with its
[license](src/fyajl-LICENSE).
