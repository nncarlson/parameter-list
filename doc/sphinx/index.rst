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

.. toctree::
   :maxdepth: 2

   parameter_lists
