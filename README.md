# Parameter List

A Fortran library for passing named values between procedures and reading
and writing JSON. A list can contain scalars, vectors, matrices, and nested
lists. See the [user guide](doc/sphinx/parameter_lists.rst) for the API
and the restrictions on values that can be represented in JSON.

## Build and test

Use CMake 3.18 or newer and a modern Fortran compiler.

```sh
cmake -S . -B build
cmake --build build
(cd build && ctest --output-on-failure)
build/examples/parameter_list_example
build/examples/json_input_example examples/input.json
```

To use the library from another CMake project, add this directory with
`add_subdirectory` and link your target to `parameter_list`. This makes
the `parameter_list_type` and `parameter_list_json` modules available.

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
