========================
ParameterList User Guide
========================

Introduction
============

A *parameter list* is a collection of named values. Each value may be a
scalar, vector, or matrix of any Fortran intrinsic or derived type. A
value may also be another parameter list, called a *sublist*. Sublists
can be nested to any depth.

The module ``parameter_list_type`` defines the ``parameter_list`` derived
type and its associated procedures. Use :ref:`set <plist-set>` to define a
parameter by name and :ref:`get <plist-get>` or :ref:`get_any <plist-get-any>`
to retrieve its value. The
``parameter_list_iterator`` derived type provides access to the contents
of a list without prior knowledge of the parameter names.

Parameter lists are intended for lightweight data such as configuration
options, numerical parameters, and small arrays.

A parameter list lets a procedure accept heterogeneous data through a
single argument. By organizing parameters into sublists, an application
can distribute input data through its call tree, passing each procedure
the sublist relevant to it.

Parameter lists are particularly useful when several procedures share a
common abstract interface but require different input parameters. Each
implementation can retrieve the parameters it needs without changing
the interface.

Relationship to JSON
--------------------

The module ``parameter_list_json`` provides procedures for reading and
writing parameter lists in JSON format.

The hierarchical structure of a parameter list corresponds naturally to
that of a JSON object. Named values correspond to object members, and
sublists correspond to nested objects.

The two data models differ in their treatment of arrays. JSON permits
heterogeneous and jagged arrays. Parameter lists represent arrays as
ordinary Fortran arrays whose elements have the same type and kind.
Applications can therefore retrieve vectors and matrices directly,
without reconstructing them from individual JSON values.

Conversely, parameter lists can contain values that JSON cannot represent
natively, including complex numbers and values of derived types.

Within a Fortran application, parameter lists provide a representation
that is both consistent with the language's type system and capable of
expressing values outside JSON's native model.

Creating and using a parameter list
===================================

Suppose an application needs a mesh file and a solver tolerance. We can
construct the parameter list directly in Fortran.

.. code-block:: fortran

   use iso_fortran_env, only: real64
   use parameter_list_type

   type(parameter_list) :: plist
   type(parameter_list), pointer :: solver

   call plist%set('mesh_file', 'mesh.exo')
   solver => plist%sublist('solver')
   call solver%set('tolerance', 1.0e-8_real64)

The call to :ref:`sublist <plist-sublist>` creates an empty sublist
named ``solver``. We can
create the same hierarchy by reading the following file, ``input.json``.

.. code-block:: json

   {
     "mesh_file": "mesh.exo",
     "solver": { "tolerance": 1.0e-8 }
   }

To read the file, use the following code in place of the first example.

.. code-block:: fortran

   use parameter_list_type
   use parameter_list_json

   type(parameter_list), pointer :: plist
   character(:), allocatable :: errmsg
   integer :: unit

   open(newunit=unit, file='input.json', status='old', &
        action='read', access='stream', form='unformatted')
   call parameter_list_from_json_stream(unit, plist, errmsg)
   close(unit)
   if (.not.associated(plist)) error stop errmsg

In either case, the same code retrieves the solver settings.

.. code-block:: fortran

   block
     use iso_fortran_env, only: real64
     type(parameter_list), pointer :: settings
     real(real64) :: tolerance
     integer :: max_iterations

     settings => plist%sublist('solver')
     call settings%get('tolerance', tolerance)
     call settings%get('max_iterations', max_iterations, default=100)
   end block

Both approaches give a tolerance of ``1.0e-8_real64``. Since
``max_iterations`` is absent, ``get`` inserts it into the sublist and
returns the default value of 100.

If you read the list from the file, call ``deallocate(plist)`` when you
have finished using it.

See Examples_ for complete programs that read a JSON file and pass a
sublist to a procedure.

The parameter_list derived type
===============================
The derived type ``parameter_list`` implements the parameter list data
structure.  It has the following properties.

* Scalar assignment is defined for ``parameter_list`` variables with the
  expected semantics. The left-hand side is first deleted, and then defined
  with the same parameters and values as the right-hand side, becoming an
  independent copy. See `Copy semantics`_ for derived-type values.
* The structure constructor ``parameter_list()`` evaluates to an empty
  parameter list, and ``parameter_list`` variables come into existence as
  empty parameter lists.
* ``parameter_list`` objects are properly finalized when they are deallocated
  or otherwise cease to exist.

Parameter names
---------------

A parameter name is a character string. Names are compared using Fortran
character equality, so comparisons are case-sensitive and trailing blanks
are insignificant. For example, ``'size'`` and ``'Size'`` are distinct names,
whereas ``'size'`` and ``'size '`` refer to the same parameter.

Names may contain spaces and punctuation. When constructing the JSON
Pointer path of a sublist, ParameterList escapes ``~`` and ``/`` in the
sublist name. See :ref:`set_path <plist-set-path>`.

Copy semantics
--------------

``set`` stores a copy of the supplied value. Both ``get`` and ``get_any``
return copies. For derived-type values, use ``get_any``. These copies have
the semantics of Fortran sourced allocation.

Allocatable components are copied independently. Pointer components,
whether direct or indirect, retain their association with the original
targets. The targets themselves are not copied.

The same rules apply to stored values when assigning one parameter list
to another. The list structure, including all sublists, is copied
independently.

.. caution::

   If a pointer target is modified, the change is visible through all
   copies that reference it. Deallocating the target invalidates those
   references.

Error handling
--------------

The ``set``, ``get``, ``get_any``, and ``sublist`` procedures accept two
optional output arguments.

* ``stat`` is a default integer, assigned zero on success and a nonzero
  value on error.
* ``errmsg`` is a deferred-length allocatable character variable, assigned
  an explanatory message if an error occurs.

If ``stat`` is absent, an error causes the library to write a diagnostic
to the preconnected error unit and terminate execution. Supplying
``errmsg`` alone does not prevent termination.

In this example, the caller checks the status and uses the returned
message to terminate execution if the lookup fails.

.. code-block:: fortran

   integer :: n, stat
   character(:), allocatable :: errmsg

   call plist%get('max_iterations', n, stat, errmsg)
   if (stat /= 0) error stop errmsg

Type-bound subroutines
----------------------

In the signatures below, ``plist`` is a ``parameter_list`` object. Square
brackets enclose optional arguments.

.. _plist-set:

.. method-doc::

   call plist%set(name, value [,stat [,errmsg]])

   Define a parameter with the specified ``name`` and assign it the specified
   ``value``, which may be a scalar or rank-1 or rank-2 array of any type.
   The list stores a copy of the value. See `Copy semantics`_ for
   derived-type values.
   If the parameter already exists, it must not be a sublist parameter and
   its existing value must have the same rank as ``value``, but not
   necessarily the same type; its value is overwritten with ``value``.

.. _plist-get:

.. method-doc::

   call plist%get(name, value [,stat [,errmsg]] [,default])

   Retrieve the value of the parameter ``name``. A copy of the value is
   returned in ``value``, which may be a scalar, or rank-1 or rank-2 array
   of the following intrinsic types: ``integer(int32)``, ``integer(int64)``,
   ``real(real32)``, ``real(real64)``, ``complex(real32)``, ``complex(real64)``,
   default ``logical``, and default ``character``.
   The kind parameters are those from the intrinsic module
   ``iso_fortran_env``. An array ``value`` must be allocatable and
   a character ``value`` must be deferred-length allocatable. In these latter
   cases, ``value`` is allocated with the proper size/length to hold the
   parameter value. If present, the optional argument ``default`` must have
   the same type, kind, and rank as ``value``. If the named parameter does
   not exist, it is created with the value prescribed by ``default``, and
   that value is returned in ``value``. It is an error if the named parameter
   does not exist and ``default`` is not present, if the named parameter is a
   sublist, or if the type, kind, and rank of ``value`` does not match the
   stored value. Use ``get_any`` when the type of the parameter value is not
   one of those handled by this method.

.. _plist-get-any:

.. method-doc::

   call plist%get_any(name, value [,stat [,errmsg]] [,default])

   Retrieves a copy of the value of the parameter ``name`` in ``value``,
   an allocatable ``class(*)`` scalar, vector, or matrix. Unlike ``get``,
   ``get_any`` can retrieve values of any intrinsic or derived type. Use
   a ``select type`` construct to access the returned value according to
   its dynamic type.

   If present, ``default`` must have the same rank as ``value``. If the
   named parameter does not exist, it is created with the value of
   ``default``, which is also returned in ``value``.

   It is an error if the named parameter does not exist and ``default``
   is absent, if the named parameter is a sublist, or if the rank of
   ``value`` differs from that of the stored value.

.. note::
   Arrays returned by ``get`` and ``get_any`` have lower bounds of 1,
   regardless of the lower bounds of the array supplied to ``set``.

.. _plist-set-path:

.. method-doc::

   call plist%set_path(path)

   Sets the path of the parameter list to the supplied `JSON Pointer
   <https://www.rfc-editor.org/rfc/rfc6901>`_. This subroutine is not normally
   needed, because the path of a parameter list has an automatically defined
   JSON Pointer value: a local ``parameter_list`` variable has the empty
   string as its root path, and the path of a parameter list created by
   ``sublist`` appends ``/`` and the sublist parameter name to its parent
   path. Within a name, ``~`` is escaped as ``~0`` and ``/`` as ``~1``.

Type-bound functions
--------------------

.. _plist-sublist:

.. method-doc::

   sublist => plist%sublist(name [,stat [,errmsg]])

   Returns a ``type(parameter_list)`` pointer to the named parameter
   sublist.  The parameter is created with an empty sublist value if it
   does not already exist. It is an error if the parameter exists but is
   not a sublist.

   The parent list owns the sublist. Changes made through the returned
   pointer modify the sublist in place. The caller must not deallocate
   the pointer target. Destroying the parent list or replacing its contents
   by assignment invalidates the pointer.

.. _plist-is-parameter:

.. method-doc::

   flag = plist%is_parameter(name)

   Returns true if there is a parameter with the given ``name``;
   otherwise false.

.. _plist-is-sublist:

.. method-doc::

   flag = plist%is_sublist(name)

   Returns true if there is a sublist parameter with the given ``name``;
   otherwise false.

.. _plist-is-scalar:

.. method-doc::

   flag = plist%is_scalar(name)

   Returns true if there is a scalar-valued parameter with the given ``name``;
   otherwise false.

.. _plist-is-vector:

.. method-doc::

   flag = plist%is_vector(name)

   Returns true if there is a vector-valued parameter with the given ``name``;
   otherwise false.

.. _plist-is-matrix:

.. method-doc::

   flag = plist%is_matrix(name)

   Returns true if there is a matrix-valued parameter with the given ``name``;
   otherwise false.

.. _plist-count:

.. method-doc::

   n = plist%count()

   Returns the number of parameters stored in the parameter list.

.. _plist-path:

.. method-doc::

   path = plist%path()

   Returns the path of the parameter list; see :ref:`set_path <plist-set-path>`.

The parameter_list_iterator derived type
========================================
Parameter values in a ``parameter_list`` can be accessed directly when their
names are known. The ``parameter_list_iterator`` type provides an iterator for
traversing the parameters, visiting each parameter exactly once. A
``parameter_list_iterator`` is positioned either at a specific parameter of its
associated list or at the *end position*.

Scalar assignment is defined for
``parameter_list_iterator`` objects. After assignment, the left-hand side
refers to the same parameter list and position as the right-hand side.
Subsequent changes to one iterator do not affect the
other. An iterator object is normally defined by assignment from a structure
constructor expression; see below.

An iterator is associated with a particular ``parameter_list``. If the
underlying parameter list is modified (for example, by adding or removing
parameters), any associated iterators become invalid. Further use of such
iterators results in undefined behavior.

The order in which parameters are visited is unspecified. Applications
must not rely on any particular iteration order.

Constructor
-----------

.. _parameter-list-iterator:

.. method-doc::

   iter = parameter_list_iterator(plist [,sublists_only])

   Returns an iterator positioned at the first parameter of ``plist``.
   If ``sublists_only=.true.``, the iterator visits only sublists.
   If there are no parameters to visit, the iterator starts at the
   end position.

Constructor expressions are used to initialize iterator objects:

.. code-block:: fortran

   type(parameter_list) :: plist
   type(parameter_list_iterator) :: iter
   iter = parameter_list_iterator(plist)

Type-bound subroutine
---------------------

.. _iter-next:

.. method-doc::

   call iter%next()

   Advances the iterator to the next parameter or to the end position
   if no parameters remain. If the iterator is already at the end
   position, the call has no effect.

Type-bound functions
--------------------

With the exception of :ref:`at_end() <iter-at-end>` and :ref:`count() <iter-count>`,
the following functions require that the iterator be positioned at a parameter.

.. _iter-at-end:

.. method-doc::

   flag = iter%at_end()

   Returns true if the iterator is at the end position and false otherwise.

.. _iter-name:

.. method-doc::

   name = iter%name()

   Returns the name of the current parameter.

.. _iter-is-sublist:

.. method-doc::

   flag = iter%is_sublist()

   Returns true if the current parameter value is a sublist; otherwise false.

.. _iter-is-scalar:

.. method-doc::

   flag = iter%is_scalar()

   Returns true if the current parameter has a scalar value; otherwise
   false.

.. _iter-is-vector:

.. method-doc::

   flag = iter%is_vector()

   Returns true if the current parameter has a rank-1 array value; otherwise
   false.

.. _iter-is-matrix:

.. method-doc::

   flag = iter%is_matrix()

   Returns true if the current parameter has a rank-2 array value; otherwise
   false.

.. note::

   The pointers returned by ``sublist``, ``scalar``, ``vector``, ``matrix``, and
   ``value`` refer to objects owned by the parameter list. The caller must
   not deallocate their targets. Advancing the iterator leaves these
   pointers valid. Replacing a stored value can invalidate pointers to it.
   Destroying the list or replacing its contents by assignment invalidates
   all pointers into the list.

.. _iter-sublist:

.. method-doc::

   sublist => iter%sublist()

   Returns a ``parameter_list`` pointer associated with the current parameter
   value if it is a sublist; otherwise it returns a ``null()`` pointer.

.. _iter-scalar:

.. method-doc::

   scalar => iter%scalar()

   Returns a ``class(*)`` pointer to the current parameter value if it is a
   scalar value; otherwise it returns a ``null()`` pointer.

.. _iter-vector:

.. method-doc::

   vector => iter%vector()

   Returns a ``class(*)`` rank-1 array pointer to the current parameter value
   if it is a vector value; otherwise it returns a ``null()`` pointer.

.. _iter-matrix:

.. method-doc::

   matrix => iter%matrix()

   Returns a ``class(*)`` rank-2 array pointer to the current parameter value
   if it is a matrix value; otherwise it returns a ``null()`` pointer.

.. _iter-count:

.. method-doc::

   n = iter%count()

   Returns the number of remaining parameters, including the current one.
   Returns zero at the end position. If the iterator was constructed
   with ``sublists_only=.true.``, only sublists are counted.

.. _iter-value:

.. method-doc::

   value => iter%value()

   Returns a ``class(parameter_value)`` pointer to the object holding
   the current parameter value. The abstract type ``parameter_value``
   has four concrete extensions:

   * ``any_scalar`` — a scalar of any intrinsic or derived type
   * ``any_vector`` — a rank-1 array of any intrinsic or derived type
   * ``any_matrix`` — a rank-2 array of any intrinsic or derived type
   * ``parameter_list`` — a sublist

   Use a ``select type`` construct to distinguish among these types and
   access the stored value.

   When the category of the parameter value is known, use ``scalar``,
   ``vector``, ``matrix``, or ``sublist`` to access it directly.

Parameter list input/output using JSON
======================================

This section describes the JSON subset supported by ``parameter_list_json``.
JSON is a widely used data interchange format. A parameter list whose primitive
values are of intrinsic types (integer, real, character, logical) can be
represented quite naturally as JSON text, subject to the following restrictions:

* A parameter list is represented by a JSON *object*, which is an unordered
  list of comma-separated *name* : *value* pairs enclosed in braces
  (``{`` and ``}``).

* A parameter name and value are represented by a *name* : *value* pair
  of the object:

  * A *name* is a string enclosed in double quotes.
  * A *value* may be a string (in double quotes), an integer, a real
    number, or a boolean (the tokens ``true`` or ``false``).
  * A *value* may also be a JSON *array*, which is an ordered list of
    comma-separated *values* enclosed in brackets (``[`` and ``]``). To
    represent an array parameter value, the values in a JSON array are
    restricted to scalars of the same primitive type or such JSON arrays
    themselves. Nesting, however, is limited to 1 level (rank-2 arrays)
    and the sub-arrays must all have the same length. The resulting array
    must correspond to a rank-1 or rank-2 Fortran array of intrinsic type.
    JSON generally allows jagged arrays of any JSON values, possibly of
    differing types.
  * A *value* may also be a JSON object that represents a parameter sublist.
  * The reader rejects null values (the token ``null``).
  * 0-sized arrays are not allowed.

* Stream input allows comments, including text from ``//`` to the end of the
  line.

For rank-2 arrays, each inner JSON array represents a column of the
Fortran matrix. For example, the :math:`2 \times 3` matrix

.. math::

   \begin{pmatrix}
   1 & 3 & 5 \\
   2 & 4 & 6
   \end{pmatrix}

constructed in Fortran as

.. code-block:: fortran

   integer :: a(2,3)
   a = reshape([1, 2, 3, 4, 5, 6], [2, 3])

has the JSON representation

.. code-block:: json

   [[1, 2], [3, 4], [5, 6]]

The ``parameter_list_json`` module provides the following procedures for
creating a parameter list object from JSON text and for producing a JSON
text representation of a parameter list object.

.. note::

   JSON does not preserve Fortran kind information. ParameterList stores
   JSON booleans as default-kind logicals, integers as default-kind
   integers, and real numbers as ``real(real64)``.

   fYAJL passes integers to ParameterList as ``integer(int64)``.
   ParameterList checks that each value fits in a default integer before
   converting it. An out-of-range value causes an input error, including
   when it occurs in an array.

The procedures
:ref:`parameter_list_from_json_stream <parameter-list-from-json-stream>` and
:ref:`parameter_list_from_json_string <parameter-list-from-json-string>`
allocate a new parameter list and return
a pointer to it in the ``type(parameter_list)`` pointer argument ``plist``.
The caller is responsible for deallocating the list when it is no longer
needed. On error, ``plist`` is unassociated and the deferred-length
allocatable character argument ``errmsg`` contains an explanatory message.

.. _parameter-list-from-json-stream:

.. method-doc::

   call parameter_list_from_json_stream(unit, plist, errmsg)

   Reads one complete JSON object from ``unit``, which must be connected
   for unformatted stream access. The stream may contain whitespace and
   comments before and after the object.

.. _parameter-list-from-json-stream-with-path:

.. method-doc::

   call parameter_list_from_json_stream(unit, name, plist, errmsg)

   Sets the root path to the JSON Pointer supplied in ``name`` before reading
   the stream. For example, with ``name='/solver'``, a sublist called
   ``options`` has the path ``/solver/options``. The default root path is the
   empty string. Changing the root path later leaves existing sublist paths
   unchanged.

.. _parameter-list-from-json-string:

.. method-doc::

   call parameter_list_from_json_string(string, plist, errmsg)

   Reads one complete JSON object from the character variable ``string``.

.. _parameters-from-json-stream:
.. _parameters-from-json-string:

.. method-doc::

   call parameters_from_json_stream(unit, plist, stat, errmsg)
   call parameters_from_json_string(string, plist, stat, errmsg)

   Both procedures read one JSON object and add its parameters to the
   existing list ``plist``. The first reads from a unit connected for
   unformatted stream access and accepts comments. The second reads from
   the character variable ``string`` and does not accept comments.

   Each name must be unique within its containing list. A name that
   already exists in the list or appears twice in the same JSON object
   causes an error. The existing value is preserved.

   On success, the integer ``stat`` is zero. On error, ``stat`` is nonzero
   and the deferred-length allocatable character argument ``errmsg``
   contains an explanatory message. Parameters added before the error
   remain in ``plist``.

.. _parameter-list-to-json:

.. method-doc::

   call parameter_list_to_json(plist, unit [,real_fmt] [,compact])

   Writes the JSON text representation of the parameter list ``plist``
   to ``unit``, which must be connected for formatted write access.
   Apart from sublists, the writer supports scalars, vectors, and matrices
   of type ``integer(int32)``, ``integer(int64)``, ``real(real32)``,
   ``real(real64)``, default logical, or default character.

   The writer makes a best effort to represent the entire list. It writes
   ``null`` for values of unsupported types or kinds, for NaNs, and for
   positive and negative infinity. In arrays, the writer substitutes
   ``null`` element by element, preserving the shape and the remaining
   values. For example, a vector containing 1.0, a NaN, and 2.0 can be
   written as ``[1.0, null, 2.0]``.

   Output containing ``null`` is useful for inspection. The ParameterList
   JSON reader rejects it because a parameter list has no null value.

   The writer escapes quotation marks, backslashes, and control characters
   in both parameter names and string values. Set ``compact=.true.`` to
   write a single line without indentation.

   By default, the writer uses ``ES24.16E3`` with a decimal point and
   round-to-nearest conversion. The 17 significant digits are sufficient
   to recover a finite binary64 value on a round trip with correctly
   rounded conversion. The three-digit exponent field retains the ``E``
   for values such as ``1.0e100``. Use ``real_fmt`` to supply a different
   edit descriptor. Writing fewer significant digits may reduce precision.

   .. note::
      JSON is very strict about the syntax of a real number. In particular, the
      decimal point must be preceded by and followed by a digit. For some real
      edit descriptors (depending on compiler) the output will not be strictly
      valid JSON. For example, outputting ``1.`` or ``.1`` instead of ``1.0``
      or ``0.1``.
