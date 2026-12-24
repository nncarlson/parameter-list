Parameter List for Fortran
==========================

Use a parameter list to pass named values between Fortran procedures or
load a hierarchy of settings from JSON.

Build with fpm
--------------

Run these commands from the source directory with the Fortran Package
Manager (tested with fpm 0.13.0). The first build fetches fYAJL from Git
at tag ``v2.1.1``.

.. code-block:: console

   $ fpm build
   $ fpm test
   $ fpm run --example parameter_list_example
   $ fpm run --example json_input_example -- examples/input.json
   $ fpm install --profile release --prefix /path/to/install

To use a local checkout from an fpm application, specify its path relative
to the application's ``fpm.toml``.

.. code-block:: toml

   [dependencies]
   parameter-list = { path = "external/parameter-list" }

Build and run the examples with CMake
-------------------------------------

From the repository root, run the following commands with CMake and a
Fortran compiler on your path.

.. code-block:: console

   $ cmake -S . -B build
   $ cmake --build build
   $ build/examples/parameter_list_example
   $ build/examples/json_input_example examples/input.json

The first program creates a list and prints its parameter names.
The second reads a JSON file and writes the resulting list as JSON.

Choosing fYAJL with CMake
-------------------------

Parameter List uses the parent's ``fYAJL::fyajl`` target when available.
Otherwise, ``PARAMETER_LIST_FYAJL_PROVIDER`` controls how CMake obtains fYAJL.

* ``AUTO`` (default) searches for an installed fYAJL 2.x and fetches v2.1.1
  if the search fails.
* ``SYSTEM`` requires an installed package and never downloads fYAJL.
* ``FETCH`` builds from source. For offline builds, also set
  ``FETCHCONTENT_SOURCE_DIR_FYAJL`` to a local checkout of v2.1.1.

A standalone installation includes fetched fYAJL and may overwrite a copy in
the destination prefix. To reuse an existing installation, configure with
``-DPARAMETER_LIST_FYAJL_PROVIDER=SYSTEM -DCMAKE_PREFIX_PATH=/path/to/fyajl``.
Use a compatible Fortran compiler for both libraries.

Install and use the library with CMake
--------------------------------------

Install the standalone build with ``cmake --install build --prefix /path/to/install``.
The default library is static. For a shared library, configure the build with
``-DBUILD_SHARED_LIBS=ON``.

Use a compatible Fortran compiler and pass ``-DCMAKE_PREFIX_PATH=/path/to/install``
when configuring your application. The imported target supplies the library
and the Fortran module search path.

.. code-block:: cmake

   find_package(ParameterList CONFIG REQUIRED)
   add_executable(myapp main.F90)
   target_link_libraries(myapp PRIVATE ParameterList::parameter_list)

.. toctree::
   :maxdepth: 2

   parameter_lists
