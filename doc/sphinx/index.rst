Parameter List for Fortran
==========================

Use a parameter list to pass named values between Fortran procedures or
load a hierarchy of settings from JSON.

Build and run the examples
--------------------------

From the repository root, run the following commands with CMake and a
Fortran compiler on your path.

.. code-block:: console

   $ cmake -S . -B build
   $ cmake --build build
   $ build/examples/parameter_list_example
   $ build/examples/json_input_example examples/input.json

The first program creates a list and prints its parameter names.
The second reads a JSON file and writes the resulting list as JSON.

Install and use the library
---------------------------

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
