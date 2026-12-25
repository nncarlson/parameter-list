# ParameterList examples

These three programs use settings for placing a picture on a page.
Read them in order to see how to build a parameter list, read one from
JSON, and pass part of it to a procedure.

1. [parameter_list_example.F90](parameter_list_example.F90) builds a list
   in Fortran and prints the top-level parameter names. Look for `font`
   in the output. The program never calls `set` for it. Calling `get`
   with a default adds the missing parameter to the list.
2. [json_input_example.F90](json_input_example.F90) reads a JSON file
   and writes the resulting list back as JSON. Compare `origin` in
   [input.json](input.json) with the Fortran `point` in the first program.
   The JSON reader represents the coordinates as a vector of two
   `real(real64)` values.
3. [picture_example.F90](picture_example.F90) reads the same file and
   passes just the `picture` sublist to `place_picture`. That procedure
   uses the origin, size, and an optional scale factor to compute the
   upper right corner. It needs no knowledge of the page settings.

## Running the examples

Run the commands from the top of the ParameterList source tree.

### CMake

After a standalone build in `build/`, run

```sh
build/example/parameter_list_example
build/example/json_input_example example/input.json
build/example/picture_example
```

### fpm

```sh
fpm run --example parameter_list_example
fpm run --example json_input_example -- example/input.json
fpm run --example picture_example
```

## Try changing the scale

With the supplied input, `place_picture` uses a default scale of `1.0`.
Add `"scale": 2.0,` immediately before `"size"` in the `picture` object
in [input.json](input.json). Run `picture_example` again without rebuilding.

The lower left corner stays at `(1, 2)` and the upper right corner moves
from `(5, 5)` to `(9, 8)`. Use `2.0` because the procedure expects a real
value. The JSON reader treats `2` as an integer.
