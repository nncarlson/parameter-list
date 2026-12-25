!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
!!
!! Copyright (c) 2013 Neil N. Carlson
!!
!! Permission is hereby granted, free of charge, to any person obtaining a
!! copy of this software and associated documentation files (the "Software"),
!! to deal in the Software without restriction, including without limitation
!! the rights to use, copy, modify, merge, publish, distribute, sublicense,
!! and/or sell copies of the Software, and to permit persons to whom the
!! Software is furnished to do so, subject to the following conditions:
!!
!! The above copyright notice and this permission notice shall be included
!! in all copies or substantial portions of the Software.
!!
!! THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
!! IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
!! FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
!! THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
!! LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
!! FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
!! DEALINGS IN THE SOFTWARE.
!!
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

program test_parameter_list_type

  use parameter_list_type
  use,intrinsic :: iso_fortran_env, only: int32, int64, real32, real64
  use test_support
  implicit none

  call test_basic
  call report_case('parameter_list / counts and value categories')
  call get_scalar
  call get_vector
  call get_matrix
  call test_get_any
  call report_case('parameter_list / polymorphic retrieval and defaults')
  call test_overwrite
  call report_case('parameter_list / overwrite values and reject rank changes')
  call test_sublists
  call report_case('parameter_list / create and retrieve sublists')
  call test_path
  call report_case('parameter_list / sublist paths and escaping')
  call test_assignment
  call report_case('parameter_list / assignment')

  call test_missing
  call report_case('parameter_list / missing parameters and defaults')
  call test_mismatch
  call report_case('parameter_list / type, kind and rank errors')
  call test_sublist_errors
  call report_case('parameter_list / sublist errors')
  call test_names
  call report_case('parameter_list / case, trailing blanks and punctuation')
  call test_arrays
  call report_case('parameter_list / array bounds and independent copies')
  call test_empty
  call report_case('parameter_list / empty lists and zero-sized arrays')
  call test_components
  call report_case('parameter_list / allocatable and pointer components')

  call finish()

contains

 !!
 !! A basic test that we can populate a parameter list with simple parameters.
 !! Tests the count, is_parameter, is_sublist, is_scalar, is_vector, is_matrix
 !! methods.
 !!

  subroutine test_basic

    type(parameter_list) :: p
    integer :: stat
    character(:), allocatable :: errmsg

    !! Check that the initial list is empty.
    if (.not.check(p%count() == 0, 'New list is not empty')) return

    !! Define parameters of various types and ranks,
    !! checking the parameter count each time.
    call p%set('foo', 1)
    if (.not.check(p%count() == 1, 'Expected 1 parameter in the list')) return
    call p%set('bar', [1.0,3.14])
    if (.not.check(p%count() == 2, 'Expected 2 parameters in the list')) return
    call p%set('wat', ['biz','bat'])
    if (.not.check(p%count() == 3, 'Expected 3 parameters in the list')) return
    call p%set('bah', reshape([1,2,3,4],shape=[2,2]))
    if (.not.check(p%count() == 4, 'Expected 4 parameters in the list')) return

    !! Check that they are recognized as parameters, and of the correct type.
    if (.not.check(p%is_parameter('foo'), 'Expected parameter "foo"')) return
    if (.not.check(.not.p%is_sublist('foo'), 'Unexpected sublist "foo"')) return
    if (.not.check(p%is_scalar('foo'), 'Expected scalar "foo"')) return
    if (.not.check(.not.p%is_vector('foo'), 'Unexpected vector "foo"')) return
    if (.not.check(.not.p%is_matrix('foo'), 'Unexpected matrix "foo"')) return
    if (.not.check(p%is_parameter('bar'), 'Expected parameter "bar"')) return
    if (.not.check(.not.p%is_sublist('bar'), 'Unexpected sublist "bar"')) return
    if (.not.check(.not.p%is_scalar('bar'), 'Unexpected scalar "bar"')) return
    if (.not.check(p%is_vector('bar'), 'Expected vector "bar"')) return
    if (.not.check(.not.p%is_matrix('bar'), 'Unexpected matrix "bar"')) return
    if (.not.check(p%is_parameter('wat'), 'Expected parameter "wat"')) return
    if (.not.check(.not.p%is_sublist('wat'), 'Unexpected sublist "wat"')) return
    if (.not.check(p%is_parameter('bah'), 'Expected parameter "bah"')) return
    if (.not.check(.not.p%is_sublist('bah'), 'Unexpected sublist "bah"')) return
    if (.not.check(.not.p%is_scalar('bah'), 'Unexpected scalar "bah"')) return
    if (.not.check(.not.p%is_vector('bah'), 'Unexpected vector "bah"')) return
    if (.not.check(p%is_matrix('bah'), 'Expected matrix "bah"')) return

    !! Replace the value of a parameter; different rank -- should fail
    call p%set('foo', [1,2], stat=stat, errmsg=errmsg)
    if (.not.check(stat /= 0, 'Accepted a change of rank')) return
    if (.not.check(p%count() == 4, 'Expected 4 parameters in the list')) return

    !! Replace the value of a parameter; same rank -- should succeed.
    call p%set('bar', [1,2], stat=stat, errmsg=errmsg)
    if (.not.check(stat == 0, 'Rejected a change of type at the same rank')) return
    if (.not.check(p%count() == 4, 'Expected 4 parameters in the list')) return

    !! Verify that a nonexistent parameter does not exist.
    if (.not.check(.not.p%is_parameter('dummy'), 'Unexpected parameter "dummy"')) return
    if (.not.check(.not.p%is_sublist('dummy'), 'Unexpected sublist "dummy"')) return
    if (.not.check(.not.p%is_scalar('dummy'), 'Unexpected scalar "dummy"')) return
    if (.not.check(.not.p%is_vector('dummy'), 'Unexpected vector "dummy"')) return
    if (.not.check(.not.p%is_matrix('dummy'), 'Unexpected matrix "dummy"')) return

  end subroutine

 !!
 !! A thorough test of set/get for all the specific intrinsic types.
 !!

  subroutine get_scalar

    case_int32: block
      type(parameter_list) :: p
      integer(int32) :: ref, def, x, y
      ref = 1
      def = 2
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x == ref, 'Incorrect stored value')) exit case_int32
      call p%get('foo', y, default=def)
      if (.not.check(y == ref, 'Default replaced an existing value')) exit case_int32
      call p%get('bar', x, default=def)
      if (.not.check(x == def, 'Missing parameter did not return the default')) exit case_int32
    end block case_int32
    call report_case('get scalar / integer(int32)')

    case_int64: block
      type(parameter_list) :: p
      integer(int64) :: ref, def, x, y
      ref = 1
      def = 2
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x == ref, 'Incorrect stored value')) exit case_int64
      call p%get('foo', y, default=def)
      if (.not.check(y == ref, 'Default replaced an existing value')) exit case_int64
      call p%get('bar', x, default=def)
      if (.not.check(x == def, 'Missing parameter did not return the default')) exit case_int64
    end block case_int64
    call report_case('get scalar / integer(int64)')

    case_real32: block
      type(parameter_list) :: p
      real(real32) :: ref, def, x, y
      ref = 1
      def = 2
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x == ref, 'Incorrect stored value')) exit case_real32
      call p%get('foo', y, default=def)
      if (.not.check(y == ref, 'Default replaced an existing value')) exit case_real32
      call p%get('bar', x, default=def)
      if (.not.check(x == def, 'Missing parameter did not return the default')) exit case_real32
    end block case_real32
    call report_case('get scalar / real(real32)')

    case_real64: block
      type(parameter_list) :: p
      real(real64) :: ref, def, x, y
      ref = 1
      def = 2
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x == ref, 'Incorrect stored value')) exit case_real64
      call p%get('foo', y, default=def)
      if (.not.check(y == ref, 'Default replaced an existing value')) exit case_real64
      call p%get('bar', x, default=def)
      if (.not.check(x == def, 'Missing parameter did not return the default')) exit case_real64
    end block case_real64
    call report_case('get scalar / real(real64)')

    case_complex32: block
      type(parameter_list) :: p
      complex(real32) :: ref, def, x, y
      ref = cmplx(1,-1)
      def = cmplx(2,-2)
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x == ref, 'Incorrect stored value')) exit case_complex32
      call p%get('foo', y, default=def)
      if (.not.check(y == ref, 'Default replaced an existing value')) exit case_complex32
      call p%get('bar', x, default=def)
      if (.not.check(x == def, 'Missing parameter did not return the default')) exit case_complex32
    end block case_complex32
    call report_case('get scalar / complex(real32)')

    case_complex64: block
      type(parameter_list) :: p
      complex(real64) :: ref, def, x, y
      ref = cmplx(1,-1)
      def = cmplx(2,-2)
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x == ref, 'Incorrect stored value')) exit case_complex64
      call p%get('foo', y, default=def)
      if (.not.check(y == ref, 'Default replaced an existing value')) exit case_complex64
      call p%get('bar', x, default=def)
      if (.not.check(x == def, 'Missing parameter did not return the default')) exit case_complex64
    end block case_complex64
    call report_case('get scalar / complex(real64)')

    case_logical: block
      type(parameter_list) :: p
      logical :: ref, def, x, y
      ref = .true.
      def = .false.
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x .eqv. ref, 'Incorrect stored value')) exit case_logical
      call p%get('foo', y, default=def)
      if (.not.check(y .eqv. ref, 'Default replaced an existing value')) exit case_logical
      call p%get('bar', x, default=def)
      if (.not.check(x .eqv. def, 'Missing parameter did not return the default')) exit case_logical
    end block case_logical
    call report_case('get scalar / logical')

    case_char: block
      type(parameter_list) :: p
      character(:), allocatable :: ref, def, x, y
      ref = 'biz'
      def = 'bat'
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(x == ref, 'Incorrect stored value')) exit case_char
      call p%get('foo', y, default=def)
      if (.not.check(y == ref, 'Default replaced an existing value')) exit case_char
      call p%get('bar', x, default=def)
      if (.not.check(x == def, 'Missing parameter did not return the default')) exit case_char
    end block case_char
    call report_case('get scalar / character')

  end subroutine get_scalar


  subroutine get_vector

    integer, allocatable :: a(:), b(:)

    a = [1, 2]
    b = [3]

    case_int32: block
      type(parameter_list) :: p
      integer(int32), allocatable, dimension(:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_int32
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_int32
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_int32
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_int32
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_int32
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_int32
    end block case_int32
    call report_case('get vector / integer(int32)')

    case_int64: block
      type(parameter_list) :: p
      integer(int64), allocatable, dimension(:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_int64
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_int64
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_int64
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_int64
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_int64
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_int64
    end block case_int64
    call report_case('get vector / integer(int64)')

    case_real32: block
      type(parameter_list) :: p
      real(real32), allocatable, dimension(:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_real32
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_real32
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_real32
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_real32
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_real32
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_real32
    end block case_real32
    call report_case('get vector / real(real32)')

    case_real64: block
      type(parameter_list) :: p
      real(real64), allocatable, dimension(:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_real64
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_real64
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_real64
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_real64
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_real64
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_real64
    end block case_real64
    call report_case('get vector / real(real64)')

    case_complex32: block
      type(parameter_list) :: p
      complex(real32), allocatable, dimension(:) :: ref, def, x, y
      ref = a*cmplx(1,-1)
      def = b*cmplx(1,-1)
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_complex32
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_complex32
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_complex32
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_complex32
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_complex32
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_complex32
    end block case_complex32
    call report_case('get vector / complex(real32)')

    case_complex64: block
      type(parameter_list) :: p
      complex(real64), allocatable, dimension(:) :: ref, def, x, y
      ref = a*cmplx(1,-1)
      def = b*cmplx(1,-1)
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_complex64
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_complex64
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_complex64
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_complex64
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_complex64
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_complex64
    end block case_complex64
    call report_case('get vector / complex(real64)')

    case_logical: block
      type(parameter_list) :: p
      logical, allocatable, dimension(:) :: ref, def, x, y
      ref = [.true., .false.]
      def = [.false.]
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_logical
      if (.not.check(all(x .eqv. ref), 'Incorrect stored value')) exit case_logical
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_logical
      if (.not.check(all(y .eqv. ref), 'Default replaced an existing value')) exit case_logical
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_logical
      if (.not.check(all(x .eqv. def), 'Missing parameter did not return the default')) exit case_logical
    end block case_logical
    call report_case('get vector / logical')

    case_char: block
      type(parameter_list) :: p
      character(:), allocatable, dimension(:) :: ref, def, x, y
      ref = ['biz', 'fiz']
      def = ['bat']
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_char
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_char
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_char
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_char
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_char
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_char
    end block case_char
    call report_case('get vector / character')

  end subroutine get_vector


  subroutine get_matrix

    integer, allocatable :: a(:,:), b(:,:)

    a = reshape([1, 2, 3, 4, 5, 6], shape=[2, 3])
    b = -transpose(a)

    case_int32: block
      type(parameter_list) :: p
      integer(int32), allocatable, dimension(:,:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_int32
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_int32
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_int32
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_int32
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_int32
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_int32
    end block case_int32
    call report_case('get matrix / integer(int32)')

    case_int64: block
      type(parameter_list) :: p
      integer(int64), allocatable, dimension(:,:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_int64
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_int64
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_int64
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_int64
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_int64
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_int64
    end block case_int64
    call report_case('get matrix / integer(int64)')

    case_real32: block
      type(parameter_list) :: p
      real(real32), allocatable, dimension(:,:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_real32
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_real32
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_real32
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_real32
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_real32
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_real32
    end block case_real32
    call report_case('get matrix / real(real32)')

    case_real64: block
      type(parameter_list) :: p
      real(real64), allocatable, dimension(:,:) :: ref, def, x, y
      ref = a
      def = b
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_real64
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_real64
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_real64
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_real64
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_real64
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_real64
    end block case_real64
    call report_case('get matrix / real(real64)')

    case_complex32: block
      type(parameter_list) :: p
      complex(real32), allocatable, dimension(:,:) :: ref, def, x, y
      ref = a*cmplx(1,-1)
      def = b*cmplx(1,-1)
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_complex32
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_complex32
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_complex32
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_complex32
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_complex32
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_complex32
    end block case_complex32
    call report_case('get matrix / complex(real32)')

    case_complex64: block
      type(parameter_list) :: p
      complex(real64), allocatable, dimension(:,:) :: ref, def, x, y
      ref = a*cmplx(1,-1)
      def = b*cmplx(1,-1)
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_complex64
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_complex64
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_complex64
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_complex64
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_complex64
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_complex64
    end block case_complex64
    call report_case('get matrix / complex(real64)')

    case_logical: block
      type(parameter_list) :: p
      logical, allocatable, dimension(:,:) :: ref, def, x, y
      ref = reshape([.true., .false.], shape=[1,2])
      def = reshape([.false.], shape=[1,1])
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_logical
      if (.not.check(all(x .eqv. ref), 'Incorrect stored value')) exit case_logical
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_logical
      if (.not.check(all(y .eqv. ref), 'Default replaced an existing value')) exit case_logical
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_logical
      if (.not.check(all(x .eqv. def), 'Missing parameter did not return the default')) exit case_logical
    end block case_logical
    call report_case('get matrix / logical')

    case_char: block
      type(parameter_list) :: p
      character(:), allocatable, dimension(:,:) :: ref, def, x, y
      ref = reshape(['biz', 'fiz', 'wiz'], shape=[1,2])
      def = reshape(['bat'], shape=[1,1])
      call p%set('foo', ref)
      call p%get('foo', x)
      if (.not.check(all(shape(x) == shape(ref)), 'Incorrect result shape')) exit case_char
      if (.not.check(all(x == ref), 'Incorrect stored value')) exit case_char
      call p%get('foo', y, default=def)
      if (.not.check(all(shape(y) == shape(ref)), 'Incorrect result shape')) exit case_char
      if (.not.check(all(y == ref), 'Default replaced an existing value')) exit case_char
      call p%get('bar', x, default=def)
      if (.not.check(all(shape(x) == shape(def)), 'Incorrect result shape')) exit case_char
      if (.not.check(all(x == def), 'Missing parameter did not return the default')) exit case_char
    end block case_char
    call report_case('get matrix / character')

  end subroutine get_matrix

 !!
 !! Test the get_any methods
 !!

  subroutine test_get_any

    type(parameter_list) :: p

    type point; real x, y; end type
    class(*), allocatable :: scalar, vector(:), matrix(:,:)

    !! Define parameters using the provided default value.

    call p%get_any('a', scalar, default=1)
    select type (scalar)
    type is (integer)
      if (.not.check(scalar == 1, 'Expected scalar to equal 1')) return
    class default
      call fail('Expected integer')
      return
    end select

    call p%get_any('b', vector, default=[1.0,2.0])
    select type (vector)
    type is (real)
      if (.not.check(all(vector == [1,2]), 'Expected vector contents [1,2]')) return
    class default
      call fail('Expected real')
      return
    end select

    call p%get_any('bm', matrix, default=reshape([1.0,2.0],shape=[2,1]))
    select type (matrix)
    type is (real)
      if (.not.check(all(matrix(:,1) == [1,2]), 'Expected matrix contents [1,2]')) return
    class default
      call fail('Expected real')
      return
    end select

    call p%get_any('c', scalar, default=point(1.0,2.0))
    select type (scalar)
    type is (point)
      if (.not.check(scalar%x == 1 .and. scalar%y == 2, 'Incorrect point coordinates in scalar')) return
    class default
      call fail('Expected point')
      return
    end select

    call p%get_any('d', vector, default=['foo','bar'])
    select type (vector)
    type is (character(*))
      if (.not.check(all(vector == ['foo','bar']), 'Expected vector contents ["foo","bar"]')) return
    class default
      call fail('Expected character(*)')
      return
    end select

    call p%get_any('dm', matrix, default=reshape(['foo','bar'],shape=[1,2]))
    select type (matrix)
    type is (character(*))
      if (.not.check(all(matrix(1,:) == ['foo','bar']), 'Expected matrix contents ["foo","bar"]')) return
    class default
      call fail('Expected character(*)')
      return
    end select

    !call p%set('e', [point(1.0,2.0)])
    call p%get_any('e', vector, default=[point(1.0,2.0)])
    select type (vector)
    type is (point)
      if (.not.check(vector(1)%x == 1.0 .and. vector(1)%y == 2.0, &
                     'Incorrect point coordinates in vector')) return
    class default
      call fail('Expected point')
      return
    end select

    call p%get_any('em', matrix, default=reshape([point(1.0,2.0)],shape=[1,1]))
    select type (matrix)
    type is (point)
      if (.not.check(matrix(1,1)%x == 1.0 .and. matrix(1,1)%y == 2.0, &
                     'Incorrect point coordinates in matrix')) return
    class default
      call fail('Expected point')
      return
    end select

    !! Get them again with different default values that should be ignored.

    call p%get_any('a', scalar, default=0)
    select type (scalar)
    type is (integer)
      if (.not.check(scalar == 1, 'Expected scalar to equal 1')) return
    class default
      call fail('Expected integer')
      return
    end select

    call p%get_any('b', vector, default=[0.0])
    select type (vector)
    type is (real)
      if (.not.check(all(vector == [1,2]), 'Expected vector contents [1,2]')) return
    class default
      call fail('Expected real')
      return
    end select

    call p%get_any('bm', matrix, default=reshape([0.0],shape=[1,1]))
    select type (matrix)
    type is (real)
      if (.not.check(all(matrix(:,1) == [1,2]), 'Expected matrix contents [1,2]')) return
    class default
      call fail('Expected real')
      return
    end select

    call p%get_any('c', scalar, default="fubar")
    select type (scalar)
    type is (point)
      if (.not.check(scalar%x == 1 .and. scalar%y == 2, 'Incorrect point coordinates in scalar')) return
    class default
      call fail('Expected point')
      return
    end select

    call p%get_any('d', vector, default=[point(1.0,2.0)])
    select type (vector)
    type is (character(*))
      if (.not.check(all(vector == ['foo','bar']), 'Expected vector contents ["foo","bar"]')) return
    class default
      call fail('Expected character(*)')
      return
    end select

    call p%get_any('dm', matrix, default=reshape([point(1.0,2.0)],shape=[1,1]))
    select type (matrix)
    type is (character(*))
      if (.not.check(all(matrix(1,:) == ['foo','bar']), 'Expected matrix contents ["foo","bar"]')) return
    class default
      call fail('Expected character(*)')
      return
    end select

    call p%get_any('e', vector, default=[13])
    select type (vector)
    type is (point)
      if (.not.check(vector(1)%x == 1.0 .and. vector(1)%y == 2.0, &
                     'Incorrect point coordinates in vector')) return
    class default
      call fail('Expected point')
      return
    end select

    call p%get_any('em', matrix, default=reshape([13],shape=[1,1]))
    select type (matrix)
    type is (point)
      if (.not.check(matrix(1,1)%x == 1.0 .and. matrix(1,1)%y == 2.0, &
                     'Incorrect point coordinates in matrix')) return
    class default
      call fail('Expected point')
      return
    end select

  end subroutine

 !!
 !! Test the overwriting of parameter values
 !!

  subroutine test_overwrite

    type(parameter_list) :: p
    real :: r
    real, allocatable :: rarray(:), rmatrix(:,:)
    character(:), allocatable :: c, carray(:), cmatrix(:,:)
    type point; real x, y; end type
    integer :: stat
    character(:), allocatable :: errmsg
    class(*), allocatable :: scalar, vector(:), matrix(:,:)

    call p%set('foo', 13)

    !! Overwrite with different rank; should fail
    call p%set('foo', [1], stat=stat, errmsg=errmsg)
    if (.not.check(stat /= 0, 'Accepted a change of rank')) return

    !! Overwrite with different values/types.
    call p%set('foo', 11.0)
    call p%get('foo', r)
    if (.not.check(r == 11.0, 'Expected r to equal 11.0')) return
    call p%set('foo', 'blah')
    call p%get('foo', c)
    if (.not.check(c == 'blah', 'Expected c to equal "blah"')) return
    call p%set('foo', point(1.0, 2.0))
    call p%get_any('foo', scalar)
    select type (scalar)
    type is (point)
      if (.not.check(scalar%x == 1 .and. scalar%y == 2, 'Incorrect point coordinates in scalar')) return
    class default
      call fail('Expected point')
      return
    end select

    call p%set('bar', [13])

    !! Overwrite with different rank; should fail
    call p%set('bar', 1, stat=stat, errmsg=errmsg)
    if (.not.check(stat /= 0, 'Accepted a change of rank')) return

    !! Overwrite with different values/types.
    call p%set('bar', [11.0])
    call p%get('bar', rarray)
    if (.not.check(all(rarray == [11.0]), 'Expected rarray contents [11.0]')) return
    call p%set('bar', ['blah','blah'])
    call p%get('bar', carray)
    if (.not.check(all(carray == ['blah','blah']), 'Expected carray contents ["blah","blah"]')) return
    call p%set('bar', [point(1.0, 2.0)])
    call p%get_any('bar', vector)
    select type (vector)
    type is (point)
      if (.not.check(vector(1)%x == 1 .and. vector(1)%y == 2, 'Incorrect point coordinates in vector')) return
    class default
      call fail('Expected point')
      return
    end select

    call p%set('biz', reshape([13],shape=[1,1]))

    !! Overwrite with different rank; should fail
    call p%set('biz', [1], stat=stat, errmsg=errmsg)
    if (.not.check(stat /= 0, 'Accepted a change of rank')) return

    !! Overwrite with different values/types.
    call p%set('biz', reshape([11.0],shape=[1,1]))
    call p%get('biz', rmatrix)
    if (.not.check(rmatrix(1,1) == 11.0, 'Expected rmatrix(1,1) to equal 11.0')) return
    call p%set('biz', reshape(['blah','blah'],shape=[2,1]))
    call p%get('biz', cmatrix)
    if (.not.check(all(cmatrix(:,1) == ['blah','blah']), 'Expected cmatrix contents ["blah","blah"]')) return
    call p%set('biz', reshape([point(1.0, 2.0)],shape=[1,1]))
    call p%get_any('biz', matrix)
    select type (matrix)
    type is (point)
      if (.not.check(matrix(1,1)%x == 1 .and. matrix(1,1)%y == 2, &
                     'Incorrect point coordinates in matrix')) return
    class default
      call fail('Expected point')
      return
    end select

  end subroutine

 !!
 !! Tests the creation and access to sublists
 !!

  subroutine test_sublists

    type(parameter_list) :: p
    type(parameter_list), pointer :: sl, sla, slb
    integer :: stat
    character(:), allocatable :: errmsg

    !! Create a sublist parameter and add a parameter to the sublist.
    sla => p%sublist('A')
    if (.not.check(associated(sla), 'Failed to create sublist A')) return
    if (.not.check(p%count() == 1, 'Expected 1 parameter in the list')) return
    call sla%set('foo', 42)

    !! 'A' should be recognized as both a parameter and a sublist.
    if (.not.check(p%is_sublist('A'), 'Expected sublist "A"')) return
    if (.not.check(p%is_parameter('A'), 'Expected parameter "A"')) return

    !! Try to use sublist with an existing non-sublist parameter; should fail.
    slb => sla%sublist('foo', stat, errmsg=errmsg)
    if (.not.check(stat /= 0, 'Accepted a scalar as a sublist')) return

    !! Create a sublist parameter of the sublist.
    slb => sla%sublist('B')
    if (.not.check(associated(slb), 'Failed to create sublist B')) return
    if (.not.check(sla%count() == 2, 'Expected 2 parameters in the sublist')) return
    if (.not.check(sla%is_sublist('B'), 'Expected sublist "B"')) return
    if (.not.check(sla%is_parameter('B'), 'Expected parameter "B"')) return

    !! Access the 'A' sublist again and verify it is the same.
    sl => p%sublist('A')
    if (.not.check(associated(sl,sla), 'Repeated lookup of A returned a different sublist')) return

  end subroutine

 !!
 !! Test parameter list path
 !!

  subroutine test_path
    type(parameter_list) :: p
    type(parameter_list), pointer :: sl
    if (.not.check(p%path() == '', 'Expected an empty root path')) return
    sl => p%sublist('fiz')
    if (.not.check(sl%path() == '/fiz', 'Expected path "/fiz"')) return
    call p%set_path('/foo')
    if (.not.check(p%path() == '/foo', 'Expected path "/foo"')) return
    sl => p%sublist('bar')
    sl => sl%sublist('fubar')
    if (.not.check(sl%path() == '/foo/bar/fubar', 'Expected path "/foo/bar/fubar"')) return
    call sl%set_path('/biz')
    if (.not.check(sl%path() == '/biz', 'Expected path "/biz"')) return
    sl => p%sublist('a/b~c')
    if (.not.check(sl%path() == '/foo/a~1b~0c', 'Expected path "/foo/a~1b~0c"')) return
  end subroutine


  subroutine test_assignment

    type(parameter_list) :: p, q
    type(parameter_list), pointer :: plist
    integer :: i
    real :: r
    character(:), allocatable :: s

    !! Populate a parameter list.
    call p%set('a', 1)
    plist => p%sublist('x')
    call plist%set('b', 2.0)
    plist => plist%sublist('y')
    call plist%set('c', 'foo')

    q = p ! make a (deep) copy

    !! Check that the original is unaltered by the copy (e.g. not deleted)
    call p%get('a', i)
    if (.not.check(i == 1, 'In original, expected i == 1')) return
    if (.not.check(p%is_sublist('x'), 'In original, expected p%is_sublist("x")')) return
    plist => p%sublist('x')
    call plist%get('b', r)
    if (.not.check(r == 2.0, 'In original, expected r == 2.0')) return
    if (.not.check(plist%is_sublist('y'), 'In original, expected plist%is_sublist("y")')) return
    plist => plist%sublist('y')
    call plist%get('c', s)
    if (.not.check(s == 'foo', 'In original, expected s == "foo"')) return

    !! Modify the original
    call p%set('a', -1)
    plist => p%sublist('x')
    call plist%set('b', -2.0)
    plist => plist%sublist('y')
    call plist%set('c', 'bar')

    !! Test the values of the copy
    call q%get('a', i)
    if (.not.check(i == 1, 'In copy, expected i == 1')) return
    if (.not.check(q%is_sublist('x'), 'In copy, expected q%is_sublist("x")')) return
    plist => q%sublist('x')
    call plist%get('b', r)
    if (.not.check(r == 2.0, 'In copy, expected r == 2.0')) return
    if (.not.check(plist%is_sublist('y'), 'In copy, expected plist%is_sublist("y")')) return
    plist => plist%sublist('y')
    call plist%get('c', s)
    if (.not.check(s == 'foo', 'In copy, expected s == "foo"')) return

    q = p ! copy the original over a now non-empty parameter list

    !! Test the new values
    call q%get('a', i)
    if (.not.check(i == -1, 'In reassigned list, expected i == -1')) return
    if (.not.check(q%is_sublist('x'), 'In reassigned list, expected q%is_sublist("x")')) return
    plist => q%sublist('x')
    call plist%get('b', r)
    if (.not.check(r == -2.0, 'In reassigned list, expected r == -2.0')) return
    if (.not.check(plist%is_sublist('y'), 'In reassigned list, expected plist%is_sublist("y")')) return
    plist => plist%sublist('y')
    call plist%get('c', s)
    if (.not.check(s == 'bar', 'In reassigned list, expected s == "bar"')) return

  end subroutine

  subroutine expect_error(stat, errmsg, name)
    integer, intent(in) :: stat
    character(:), allocatable, intent(in) :: errmsg
    character(*), intent(in) :: name

    if (stat == 0) then
      call fail('Expected an error for "' // name // '"')
    else if (.not.allocated(errmsg)) then
      call fail('Missing diagnostic for "' // name // '"')
    else if (index(errmsg, name) == 0) then
      call fail('Diagnostic omitted "' // name // '": ' // errmsg)
    end if
  end subroutine

  subroutine test_missing
    type(parameter_list) :: p
    integer :: stat, n
    integer, allocatable :: v(:), m(:,:)
    class(*), allocatable :: scalar, vector(:), matrix(:,:)
    character(:), allocatable :: errmsg

    call p%get('scalar', n, stat, errmsg)
    call expect_error(stat, errmsg, 'scalar')
    call p%get('vector', v, stat, errmsg)
    call expect_error(stat, errmsg, 'vector')
    call p%get('matrix', m, stat, errmsg)
    call expect_error(stat, errmsg, 'matrix')
    call p%get_any('any-scalar', scalar, stat, errmsg)
    call expect_error(stat, errmsg, 'any-scalar')
    call p%get_any('any-vector', vector, stat, errmsg)
    call expect_error(stat, errmsg, 'any-vector')
    call p%get_any('any-matrix', matrix, stat, errmsg)
    call expect_error(stat, errmsg, 'any-matrix')
    if (p%count() /= 0) call fail('Failed lookup inserted a parameter')

    call p%get('scalar', n, stat, errmsg, default=42)
    if (.not.check(stat == 0, 'Default lookup failed')) return
    if (allocated(errmsg)) call fail('Successful lookup retained an earlier error')
    if (n /= 42 .or. p%count() /= 1) call fail('Default did not create a single parameter')
    call p%get('scalar', n, stat)
    if (.not.check(stat == 0, 'Default was not stored')) return
    if (n /= 42) call fail('Incorrect stored default')
  end subroutine

  subroutine test_mismatch
    type(parameter_list) :: p
    character(:), allocatable :: errmsg
    integer :: stat, n
    integer, allocatable :: v(:), m(:,:)
    integer(int64) :: wide
    real :: x
    class(*), allocatable :: scalar, vector(:), matrix(:,:)

    call p%set('number', 7_int32)
    call p%set('array', [1,2])
    call p%get('number', wide, stat, errmsg)
    call expect_error(stat, errmsg, 'number')
    call p%get('number', x, stat, errmsg, default=1.0)
    call expect_error(stat, errmsg, 'number')
    call p%get('array', n, stat, errmsg)
    call expect_error(stat, errmsg, 'array')
    call p%get('number', v, stat, errmsg, default=[0])
    call expect_error(stat, errmsg, 'number')
    call p%get('number', m, stat, errmsg)
    call expect_error(stat, errmsg, 'number')
    call p%get_any('array', scalar, stat, errmsg, default=0)
    call expect_error(stat, errmsg, 'array')
    call p%get_any('number', vector, stat, errmsg)
    call expect_error(stat, errmsg, 'number')
    call p%get_any('number', matrix, stat, errmsg)
    call expect_error(stat, errmsg, 'number')
    call p%set('number', reshape([1],[1,1]), stat, errmsg)
    call expect_error(stat, errmsg, 'number')
    call p%get('array', n, stat)
    if (stat == 0) call fail('Wrong rank accepted with stat alone')
    block
      integer(int32) :: original
      call p%get('number', original, stat)
      if (.not.check(stat == 0, 'Original type changed')) return
      if (original /= 7) call fail('Original value changed')
    end block
    if (p%count() /= 2) call fail('Error changed the parameter count')
  end subroutine

  subroutine test_sublist_errors
    type(parameter_list) :: p
    type(parameter_list), pointer :: child, other
    character(:), allocatable :: errmsg
    class(*), allocatable :: value
    integer :: stat, n

    child => p%sublist('child')
    call child%set('key', 7)
    call p%get('child', n, stat, errmsg)
    call expect_error(stat, errmsg, 'child')
    call p%get_any('child', value, stat, errmsg)
    call expect_error(stat, errmsg, 'child')
    call p%set('child', 8, stat, errmsg)
    call expect_error(stat, errmsg, 'child')
    if (.not.check(p%is_sublist('child'), 'Replaced sublist with scalar')) return
    other => p%sublist('child', stat, errmsg)
    if (.not.check(associated(other, child), 'Lost original sublist')) return
    other => child%sublist('key', stat, errmsg)
    call expect_error(stat, errmsg, 'key')
    if (associated(other)) call fail('Expected a null pointer for a scalar')
    call child%get('key', n, stat)
    if (.not.check(stat == 0, 'Lost sublist contents')) return
    if (n /= 7) call fail('Sublist value changed')
  end subroutine

  subroutine test_names
    type(parameter_list) :: p
    integer :: n, stat
    character(*), parameter :: key = 'two words/"~' // achar(92)

    call p%set('size', 1)
    call p%set('Size', 2)
    call p%set('size ', 3)
    call p%set(key, 4)
    if (p%count() /= 3) call fail('Names differ by case but ignore trailing blanks')
    call p%get('size', n, stat)
    if (.not.check(stat == 0, 'Missing size')) return
    if (n /= 3) call fail('Trailing blanks created another parameter')
    call p%get('Size', n, stat)
    if (.not.check(stat == 0, 'Missing Size')) return
    if (n /= 2) call fail('Case distinction lost')
    call p%get(key, n, stat)
    if (.not.check(stat == 0, 'Missing name with spaces and punctuation')) return
    if (n /= 4) call fail('Incorrect value for name with punctuation')
  end subroutine

  subroutine test_arrays
    type(parameter_list) :: p, copy
    integer :: a(-1:0), b(0:1,-2:0)
    integer, allocatable :: v(:), m(:,:)
    class(*), allocatable :: vector(:), matrix(:,:)

    a = [1,2]
    b = reshape([1,2,3,4,5,6], [2,3])
    call p%set('v', a)
    call p%set('m', b)
    a = 0
    b = 0
    call p%get('v', v)
    call p%get('m', m)
    if (.not.check(size(v) == 2 .and. all(shape(m) == [2,3]), 'Incorrect array extents')) return
    if (any(lbound(v) /= 1) .or. any(lbound(m) /= 1)) call fail('get did not reset lower bounds')
    if (any(v /= [1,2]) .or. any(m /= reshape([1,2,3,4,5,6],[2,3]))) call fail('set retained caller storage')
    v = 0
    m = 0
    copy = p
    call p%set('v', [0])
    call p%set('m', reshape([0],[1,1]))
    call copy%get_any('v', vector)
    call copy%get_any('m', matrix)
    if (any(lbound(vector) /= 1) .or. any(lbound(matrix) /= 1)) call fail('get_any did not reset lower bounds')
    call copy%get('v', v)
    call copy%get('m', m)
    if (.not.check(size(v) == 2 .and. all(shape(m) == [2,3]), 'Copy lost array extents')) return
    if (any(v /= [1,2]) .or. any(m /= reshape([1,2,3,4,5,6],[2,3]))) call fail('Array copies share storage')
  end subroutine

  subroutine test_empty
    type(parameter_list) :: p, q
    integer, allocatable :: v(:), m(:,:)

    call q%set('old', 1)
    q = p
    if (q%count() /= 0) call fail('Assignment from empty list retained parameters')
    call p%set('v', [integer ::])
    call p%set('m', reshape([integer ::],[2,0]))
    call p%get('v', v)
    call p%get('m', m)
    if (size(v) /= 0 .or. any(shape(m) /= [2,0])) call fail('Empty array extents changed')
  end subroutine

  subroutine test_components
    type record
      integer, allocatable :: data(:)
      integer, pointer :: link
    end type
    type(record) :: input, cells(1,1)
    type(parameter_list) :: p, copy
    class(*), allocatable :: value, matrix(:,:)

    ! Keep the shared target alive independently of the list and its copies.
    integer, target, save :: n

    n = 1
    input%link => n
    input%data = [2,3]
    call p%set('item', input)
    input%data = 0
    call p%get_any('item', value)
    select type (value)
    type is (record)
      if (.not.check(allocated(value%data), 'Lost allocatable component')) return
      if (.not.check(size(value%data) == 2, 'Incorrect component extent')) return
      if (any(value%data /= [2,3])) call fail('set shared an allocatable component')
      if (.not.associated(value%link,input%link)) call fail('set or get_any changed the pointer target')
      value%data = 0
    class default
      call fail('Expected record')
      return
    end select
    cells(1,1)%link => input%link
    cells(1,1)%data = [4,5]
    call p%set('cells', cells)
    copy = p
    cells(1,1)%data = 0
    call p%set('cells', cells)
    call p%set('item', input)
    call copy%get_any('item', value)
    select type (value)
    type is (record)
      if (.not.check(allocated(value%data), 'Copy lost allocatable component')) return
      if (.not.check(size(value%data) == 2, 'Copy lost component extent')) return
      if (any(value%data /= [2,3])) call fail('get_any or assignment shared an allocatable component')
      if (.not.check(associated(value%link,input%link), 'Assignment changed pointer association')) return
      n = 42
      if (value%link /= 42) call fail('Changed target not visible in copy')
    class default
      call fail('Copy lost record type')
    end select
    call copy%get_any('cells', matrix)
    if (.not.check(all(shape(matrix) == [1,1]), 'Copy lost matrix shape')) return
    select type (matrix)
    type is (record)
      if (.not.check(allocated(matrix(1,1)%data), 'Matrix lost allocatable component')) return
      if (.not.check(size(matrix(1,1)%data) == 2, 'Matrix lost component extent')) return
      if (any(matrix(1,1)%data /= [4,5])) call fail('Matrix component shared storage')
      if (.not.associated(matrix(1,1)%link,input%link)) call fail('Matrix pointer target changed')
    class default
      call fail('Copy lost matrix element type')
    end select
  end subroutine

end program test_parameter_list_type
