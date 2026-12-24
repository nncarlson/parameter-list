Parameter List for Fortran
==========================

Parameter List lets Fortran procedures exchange named values through a
single argument. A list can hold scalars, vectors, matrices, and nested
lists. You can build a list in Fortran or read it from JSON.

.. code-block:: fortran

   use parameter_list_type

   type(parameter_list) :: settings
   integer :: steps

   call settings%set('steps', 100)
   call settings%get('steps', steps)

The :doc:`installation guide <installation_guide>` covers fpm and CMake.
The :doc:`user guide <parameter_lists>` explains how to access values,
iterate over a list, and read and write JSON.

Source code and issue reporting are available on
`GitHub <https://github.com/nncarlson/parameter-list>`_.

.. toctree::
   :maxdepth: 1
   :caption: Contents:

   Installation Guide <installation_guide>
   User Guide <parameter_lists>
