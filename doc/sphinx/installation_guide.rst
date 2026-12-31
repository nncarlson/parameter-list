ParameterList installation guide
================================

ParameterList can be built as a standalone library or compiled as a
dependency of your application. Both CMake and the Fortran Package Manager
(fpm) are supported. A separate library installation is optional.

Prerequisites
-------------

Use a Fortran 2018 compiler. CMake builds require CMake 3.21 or newer.
The fpm build has been tested with fpm 0.13.0.
Tested compilers include GNU Fortran, NAG, Intel ifx, LLVM Flang, and LFortran.

ParameterList uses `fYAJL <https://github.com/nncarlson/fyajl>`_ to read
JSON. With CMake, you can use an existing fYAJL 2.x installation.
By default, CMake searches for one first. If it finds none, it downloads
and builds fYAJL for you. The fpm build fetches fYAJL from GitHub.

If you use an existing fYAJL installation, build ParameterList with the
same Fortran compiler used to build fYAJL. Fortran module files
are compiler-specific. For details on selecting an installation or
building offline, see :ref:`parameter-list-fyajl`.

Getting the source
------------------

Download a release tarball
~~~~~~~~~~~~~~~~~~~~~~~~~~

Visit the
`ParameterList Releases page <https://github.com/nncarlson/parameter-list/releases>`_
and select **Source code (tar.gz)** under **Assets** for the release you
want to build. For example, to unpack the archive for version 1.0.1:

.. code-block:: sh

   tar -xzf parameter-list-1.0.1.tar.gz
   cd parameter-list-1.0.1

Clone the repository
~~~~~~~~~~~~~~~~~~~~

.. code-block:: sh

   git clone https://github.com/nncarlson/parameter-list.git
   cd parameter-list

The default branch contains the development sources. To build from a
release tag, check out that tag before configuring.

CMake
-----

Build, test, and install
~~~~~~~~~~~~~~~~~~~~~~~~

Set ``FC`` to your Fortran compiler before the first configuration.
Then configure, build, and test ParameterList:

.. code-block:: sh

   cmake -S . -B build
   cmake --build build --parallel
   ctest --test-dir build --output-on-failure

To see the result of each individual test case, run
``ctest --test-dir build -V``.

To use an existing fYAJL installation, add
``-DCMAKE_PREFIX_PATH=/path/to/fyajl`` to the first command, replacing
``/path/to/fyajl`` with the fYAJL installation prefix. To make configuration
fail if CMake cannot find fYAJL, also add
``-DPARAMETER_LIST_FYAJL_PROVIDER=SYSTEM``. See :ref:`parameter-list-fyajl`
for other options.

A standalone build produces a shared library by default. For a static
library, configure with ``-DBUILD_SHARED_LIBS=OFF``. Static libraries
use position-independent code by default. To disable it, add
``-DCMAKE_POSITION_INDEPENDENT_CODE=OFF``. Use a separate build directory
when changing compilers.

Installation rules are enabled by default in standalone builds. To disable
them, configure with ``-DPARAMETER_LIST_ENABLE_INSTALL=OFF``.

To install ParameterList, replace
``/path/to/install`` with your installation prefix and run:

.. code-block:: sh

   cmake --install build --prefix /path/to/install

If CMake downloaded fYAJL, this command installs it under the same
prefix as ParameterList. If CMake found an existing fYAJL installation,
it leaves it unchanged.

See Examples_ for instructions on running the programs built by CMake.

Verify the installation
~~~~~~~~~~~~~~~~~~~~~~~

A small CMake consumer is provided in ``test/packaging``. After installing
with CMake, run the following from the ParameterList source directory:

.. code-block:: sh

   cmake -S test/packaging -B build/consumer \
     -DCMAKE_PREFIX_PATH=/path/to/install
   cmake --build build/consumer
   ctest --test-dir build/consumer --output-on-failure

If fYAJL is installed separately and CMake cannot find it, include both
installation prefixes in ``CMAKE_PREFIX_PATH`` as shown in
`Use an installed library`_.

This exercises the installed package's module paths and transitive fYAJL
dependency by building and running a program that reads JSON.

Using ParameterList in your CMake project
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Use an installed library
^^^^^^^^^^^^^^^^^^^^^^^^

Build your application with the same Fortran compiler used to build
ParameterList and fYAJL. Use compatible compiler options across all three
builds. With Intel Fortran, use the same module procedure naming
convention throughout.

Add the following to your application's ``CMakeLists.txt``:

.. code-block:: cmake

   cmake_minimum_required(VERSION 3.21)
   project(MyApp LANGUAGES Fortran)

   find_package(ParameterList CONFIG REQUIRED)
   add_executable(my_app main.F90)
   target_link_libraries(my_app PRIVATE ParameterList::parameter_list)

Your application does not need to link explicitly against fYAJL.
``ParameterList::parameter_list`` supplies the link dependencies and
Fortran module search paths for both libraries.

When you configure the application, CMake must be able to find both
packages. If you installed them under the same prefix, supply that
prefix once:

.. code-block:: sh

   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/install
   cmake --build build

If fYAJL is installed elsewhere and CMake cannot find it automatically,
include both installation prefixes in ``CMAKE_PREFIX_PATH``:

.. code-block:: sh

   cmake -S . -B build \
     '-DCMAKE_PREFIX_PATH=/path/to/parameter-list;/path/to/fyajl'

``find_package(ParameterList)`` never downloads fYAJL.

Build as part of an application
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

Place the ParameterList source tree in ``external/parameter-list`` within
your application. You can use a Git submodule or unpack a release archive
there. Then add the directory to your application's ``CMakeLists.txt``:

.. code-block:: cmake

   cmake_minimum_required(VERSION 3.21)
   project(MyApp LANGUAGES Fortran)

   add_subdirectory(external/parameter-list)
   add_executable(my_app main.F90)
   target_link_libraries(my_app PRIVATE ParameterList::parameter_list)

This builds the library with the application's compiler and makes its
module search paths available through the same target as an installed
package. No separate installation is required. The same embedded-build
behavior applies when the source tree is added through CMake's
``FetchContent`` mechanism.

Embedded builds omit tests, examples, and documentation by default.
They inherit the parent project's ``BUILD_SHARED_LIBS`` and
``CMAKE_POSITION_INDEPENDENT_CODE`` settings.

Static libraries use position-independent code unless the parent disables it.

Embedded builds omit installation rules by default. To install ParameterList
and any fYAJL it fetches with the application, enable installation before
adding ParameterList:

.. code-block:: cmake

   set(PARAMETER_LIST_ENABLE_INSTALL ON)
   add_subdirectory(external/parameter-list)

If you build shared libraries, make sure the installed application
can locate them at runtime.

To include ParameterList's tests in the application's test suite, enable
testing at the top level and set the option before adding the subdirectory:

.. code-block:: cmake

   enable_testing()
   set(PARAMETER_LIST_BUILD_TESTING ON)
   add_subdirectory(external/parameter-list)

The default build includes the test executables unless you use
``EXCLUDE_FROM_ALL``. In that case, build them explicitly before running
CTest.

ParameterList's test names begin with ``parameter_list.``, so they can
be selected with:

.. code-block:: sh

   ctest --test-dir build -R '^parameter_list\.' --output-on-failure

The test option controls embedded builds only; standalone builds always
include the tests.

.. _parameter-list-fyajl:

Choose how CMake obtains fYAJL
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

If the parent project already defines ``fYAJL::fyajl``, ParameterList
reuses that target in every provider mode. The parent is responsible for
supplying a compatible fYAJL 2.x target and arranging for its
installation if needed.

Otherwise, set ``PARAMETER_LIST_FYAJL_PROVIDER`` when configuring:

.. list-table::
   :header-rows: 1
   :widths: 15 85

   * - Setting
     - Behavior
   * - ``AUTO``
     - Default. Search for an installed fYAJL 2.x package; fetch and build
       v2.1.1 if no suitable package is found.
   * - ``SYSTEM``
     - Require an installed fYAJL 2.x package. Do not download it.
   * - ``FETCH``
     - Build fYAJL from source without searching for an installed package.

For example, to reuse an existing installation:

.. code-block:: sh

   cmake -S . -B build \
     -DPARAMETER_LIST_FYAJL_PROVIDER=SYSTEM \
     -DCMAKE_PREFIX_PATH=/path/to/fyajl \
     -DCMAKE_INSTALL_PREFIX=/path/to/install

For an offline CMake build, supply a local fYAJL v2.1.1 source tree:

.. code-block:: sh

   cmake -S . -B build \
     -DPARAMETER_LIST_FYAJL_PROVIDER=FETCH \
     -DFETCHCONTENT_SOURCE_DIR_FYAJL=/path/to/fyajl

The source-tree override avoids downloading fYAJL; the local tree must
already contain the required source.

Installing ParameterList also installs fetched fYAJL and can overwrite an
existing fYAJL installation in the destination prefix. To reuse it,
select ``SYSTEM`` and identify its prefix at configuration time.
Passing a new prefix only to ``cmake --install`` does not change the
dependency selected during configuration.

fpm
---

Use as an application dependency
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

To use a release of ParameterList, add the following dependency to your
application's ``fpm.toml``:

.. code-block:: toml

   [dependencies]
   parameter-list = { git = "https://github.com/nncarlson/parameter-list.git", tag = "v1.0.1" }

Alternatively, specify a local source tree using a path relative to
the application's ``fpm.toml``:

.. code-block:: toml

   [dependencies]
   parameter-list = { path = "external/parameter-list" }

Your application can then use ``parameter_list_type`` and
``parameter_list_json`` directly without a separate installation.

ParameterList's manifest declares fYAJL at Git tag ``v2.1.1``.
The fpm build fetches this dependency automatically, even when
ParameterList itself is a local path dependency.

When compiling a dependency, fpm 0.13.0 uses the application's compiler
flags and ignores the compiler flags in the dependency's manifest.
For LFortran, add the following settings to your application's ``fpm.toml``.

.. code-block:: toml

   [features]
   compiler.lfortran.flags = "--std=f23 --no-implicit-arg-casting"

   [profiles]
   default = ["compiler"]

If you already have a default profile, append ``"compiler"`` to its feature list.

Build and test ParameterList
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

From the ParameterList source directory, build the library and run its tests:

.. code-block:: sh

   fpm build
   fpm test

See Examples_ for instructions on running the programs with fpm.
