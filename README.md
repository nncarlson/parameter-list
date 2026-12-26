[![CI](https://github.com/nncarlson/parameter-list/actions/workflows/ci.yml/badge.svg)](https://github.com/nncarlson/parameter-list/actions/workflows/ci.yml)
[![Docs on GitHub Pages](.github/docs-badge.svg)](https://nncarlson.github.io/parameter-list/)
[![Latest release](https://img.shields.io/github/v/release/nncarlson/parameter-list)](https://github.com/nncarlson/parameter-list/releases/latest)

# ParameterList

ParameterList is a Fortran library providing a hierarchical, type-safe
container of named values for passing configuration options and structured
input data between software components.

Parameter lists can be nested to mirror the structure of an application.
Each procedure can receive its input through a single `parameter_list`
argument and pass relevant sublists to the procedures it calls.

Parameter lists can be constructed directly in Fortran or read from JSON
configuration files using [fYAJL](https://github.com/nncarlson/fyajl), a pure
Fortran parser. Application components need not know how their input was
obtained.

Within an application, parameter lists represent data in terms of Fortran's
own type system. Values have a type, kind, and rank, and arrays are ordinary
Fortran arrays. Parameter lists can also express values outside JSON's native
data model, including complex numbers and values of derived types.

The library is intended for lightweight data such as scalars and small arrays.

ParameterList was inspired by `Teuchos::ParameterList` from the
[Trilinos Teuchos](https://trilinos.github.io/teuchos.html) package and
was originally developed as part of [Petaca](https://github.com/nncarlson/petaca).

## Documentation

- [User Guide](https://nncarlson.github.io/parameter-list/parameter_lists.html): value types, access methods,
  iteration, error handling, and JSON input/output.
- [Installation Guide](https://nncarlson.github.io/parameter-list/installation_guide.html): building with
  CMake or fpm, selecting fYAJL, and using an installed library.
- [Examples](example/): three programs you can build and run with CMake or fpm.

## Capabilities

- **Named, typed values:** store scalars, rank-1 arrays, and rank-2 arrays of
  any intrinsic or derived type. The `get` methods for supported intrinsic
  types check that the stored type, kind, and rank match the requested value.
  Use `get_any` and `select type` for other types.
- **Hierarchical organization:** create nested sublists and pass them to
  individual components.
- **Defaults:** retrieve a value with a default that is inserted into the list
  when the parameter is absent.
- **Iteration:** traverse parameters without knowing their names in advance.
- **JSON input/output:** read parameter lists from strings or streams and
  write them as JSON.

On input, JSON arrays must be homogeneous, rectangular, and of rank one
or two. The reader rejects null values, empty arrays, and arrays of objects.
The writer substitutes `null` for unsupported values, including complex
numbers, derived-type values, and nonfinite real numbers. See the
[User Guide](https://nncarlson.github.io/parameter-list/parameter_lists.html#parameter-list-input-output-using-json)
for the complete mapping and numeric-kind rules.

## Quick Start

```fortran
program example
  use, intrinsic :: iso_fortran_env, only: real64
  use parameter_list_type, only: parameter_list
  implicit none

  type(parameter_list) :: config
  type(parameter_list), pointer :: solver
  ! Lists start empty; sublist() creates the named sublist if needed.
  call config%set('mesh_file', 'mesh.exo')
  solver => config%sublist('solver')
  call solver%set('tolerance', 1.0e-8_real64)

  ! A component can receive just its own settings.
  call configure_solver(solver)

contains

  subroutine configure_solver(settings)
    type(parameter_list), intent(inout) :: settings
    integer :: max_iterations
    real(real64) :: tolerance

    call settings%get('tolerance', tolerance)
    call settings%get('max_iterations', max_iterations, default=100)
    ! max_iterations is now also stored in settings.
  end subroutine configure_solver

end program example
```

The same hierarchy can be supplied as JSON:

```json
{
  "mesh_file": "mesh.exo",
  "solver": {
    "tolerance": 1.0e-8,
    "max_iterations": 100
  }
}
```

See the [examples](example/) for complete programs that read JSON input
and pass a sublist to a procedure.

## Installation

ParameterList requires a Fortran 2018 compiler. For GNU Fortran, we
recommend GCC 15 or newer. Both build systems can obtain fYAJL
automatically for JSON input.

- **CMake** (3.21 or newer) supports standalone installation and embedding
  the source in an application. In either case, link your application to
  `ParameterList::parameter_list`.
- With the **Fortran Package Manager (fpm)**, declare ParameterList as a
  Git or local path dependency in `fpm.toml`.

See the [Installation Guide](https://nncarlson.github.io/parameter-list/installation_guide.html) for build
and test commands, dependency selection, and project integration.

## Questions and Bug Reports

Please use [GitHub Issues](https://github.com/nncarlson/parameter-list/issues)
for usage questions, bug reports, and feature requests. For bug reports,
include a small reproducing example and your compiler and build-system versions.

## License

ParameterList is distributed under the [MIT License](LICENSE).
