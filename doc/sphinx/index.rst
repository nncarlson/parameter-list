ParameterList
=============

ParameterList is a Fortran library for organizing and exchanging structured
data between software components.

A *parameter list* is a collection of named values. Values may be scalars,
vectors, matrices, or other parameter lists. This hierarchy can mirror the
structure of an application. Each procedure can receive its input through
a single ``parameter_list`` argument and pass relevant sublists to the
procedures it calls.

Parameter lists can be constructed directly in Fortran or read from JSON
configuration files. In either case, values are accessed through the same
type-safe interface using ordinary Fortran data types and arrays.

The library is intended for lightweight data such as configuration options,
numerical parameters, and small arrays.

Documentation
-------------

* The :doc:`Installation Guide <installation_guide>` explains how to build
  and install ParameterList with CMake or use it as a dependency with the
  Fortran Package Manager (fpm).
* The :doc:`User Guide <parameter_lists>` explains how to create and
  manipulate parameter lists, access and iterate over their contents,
  handle errors, and read and write parameter lists in JSON format.
* The Examples_ show how to build, read, and use a parameter list.

The `source code <https://github.com/nncarlson/parameter-list>`_ and
`issue tracker <https://github.com/nncarlson/parameter-list/issues>`_
are available on GitHub.

.. toctree::
   :hidden:
   :maxdepth: 1
   :caption: Contents:

   Installation Guide <installation_guide>
   User Guide <parameter_lists>
