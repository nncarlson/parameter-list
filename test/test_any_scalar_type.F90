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

program test_any_scalar_type

  use parameter_list_type
  use,intrinsic :: iso_fortran_env, only: int32, int64, real32, real64
  use test_support
  implicit none

  call test_set_get_int32
  call report_case('any_scalar / integer(int32)')
  call test_set_get_int64
  call report_case('any_scalar / integer(int64)')
  call test_set_get_real32
  call report_case('any_scalar / real(real32)')
  call test_set_get_real64
  call report_case('any_scalar / real(real64)')
  call test_set_get_cmplx32
  call report_case('any_scalar / complex(real32)')
  call test_set_get_cmplx64
  call report_case('any_scalar / complex(real64)')
  call test_set_get_logical
  call report_case('any_scalar / logical')
  call test_set_get_character
  call report_case('any_scalar / character')
  call test_get_value
  call report_case('any_scalar / polymorphic retrieval')
  call test_value_ptr
  call report_case('any_scalar / pointer access')
  call test_derived_type_value
  call report_case('any_scalar / derived type')
  call test_assignment
  call report_case('any_scalar / assignment')
  call test_allocatable_component
  call report_case('any_scalar / allocatable component')
  call test_shallow_assignment
  call report_case('any_scalar / pointer components')

  call finish()

contains

  subroutine test_set_get_int32

    type(any_scalar) :: x
    integer(int32) :: val
    integer(int64) :: bad
    logical :: errc

    x = any_scalar(13_int32)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 13, 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(17_int32) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 17, 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_int64

    type(any_scalar) :: x
    integer(int64) :: val
    integer(int32) :: bad
    logical :: errc

    x = any_scalar(13_int64)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 13, 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(17_int64) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 17, 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_real32

    type(any_scalar) :: x
    real(real32) :: val
    real(real64) :: bad
    logical :: errc

    x = any_scalar(13.0_real32)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 13.0, 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(17.0_real32) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 17.0, 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_real64

    type(any_scalar) :: x
    real(real64) :: val
    real(real32) :: bad
    logical :: errc

    x = any_scalar(13.0_real64)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 13.0, 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(17.0_real64) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == 17.0, 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_cmplx32

    type(any_scalar) :: x
    complex(real32) :: val
    complex(real64) :: bad
    logical :: errc

    x = any_scalar(cmplx(1,2,kind=real32))  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == cmplx(1,2,kind=real32), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(cmplx(2,3,kind=real32)) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == cmplx(2,3,kind=real32), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_cmplx64

    type(any_scalar) :: x
    complex(real64) :: val
    complex(real32) :: bad
    logical :: errc

    x = any_scalar(cmplx(1,2,kind=real64))  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == cmplx(1,2,kind=real64), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(cmplx(2,3,kind=real64)) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val == cmplx(2,3,kind=real64), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_logical

    type(any_scalar) :: x
    logical :: val
    integer :: bad
    logical :: errc

    x = any_scalar(.true.)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val .eqv. .true., 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(.false.) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(val .eqv. .false., 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_character

    type(any_scalar) :: x
    character(:), allocatable :: val
    integer :: bad
    logical :: errc

    x = any_scalar('foo')  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(len(val) == 3, 'Incorrect character length')) return
    if (.not.check(val == 'foo', 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value('fubar') ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(len(val) == 5, 'Incorrect character length')) return
    if (.not.check(val == 'fubar', 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_get_value

    type(any_scalar) :: x
    class(*), allocatable :: val

    call x%set_value(23)
    call x%get_value(val)
    select type (val)
    type is (integer)
      if (.not.check(val == 23, 'Incorrect integer value')) return
    class default
      call fail('Expected integer')
      return
    end select

    call x%set_value(3.14)
    call x%get_value(val)
    select type (val)
    type is (real)
      if (.not.check(val == 3.14, 'Incorrect real value')) return
    class default
      call fail('Expected real')
      return
    end select

    call x%set_value('bizbat')
    call x%get_value(val)
    select type (val)
    type is (character(*))
      if (.not.check(val == 'bizbat', 'Incorrect character(*) value')) return
    class default
      call fail('Expected character(*)')
      return
    end select

  end subroutine

  subroutine test_value_ptr

    type(any_scalar), target :: x
    class(*), pointer :: val

    call x%set_value(23)
    val => x%value_ptr()
    select type (val)
    type is (integer)
      if (.not.check(val == 23, 'Incorrect integer value')) return
    class default
      call fail('Expected integer')
      return
    end select

    call x%set_value(3.14)
    val => x%value_ptr()
    select type (val)
    type is (real)
      if (.not.check(val == 3.14, 'Incorrect real value')) return
    class default
      call fail('Expected real')
      return
    end select

    call x%set_value('bizbat')
    val => x%value_ptr()
    select type (val)
    type is (character(*))
      if (.not.check(val == 'bizbat', 'Incorrect character(*) value')) return
    class default
      call fail('Expected character(*)')
      return
    end select

  end subroutine

  subroutine test_derived_type_value

    type(any_scalar) :: x
    class(*), allocatable :: val
    class(*), pointer :: ptr

    type point
      real x, y
    end type

    x = any_scalar(point(1.0,2.0))
    call x%get_value(val)
    select type (val)
    type is (point)
      if (.not.check(val%x == 1.0 .and. val%y == 2.0, 'Incorrect point coordinates')) return
    class default
      call fail('Expected point')
      return
    end select

    call x%set_value(point(3.0,4.0))
    ptr => x%value_ptr()
    select type (ptr)
    type is (point)
      if (.not.check(ptr%x == 3.0 .and. ptr%y == 4.0, 'Incorrect point coordinates')) return
    class default
      call fail('Expected point')
      return
    end select

  end subroutine

  subroutine test_assignment

    type(any_scalar) :: x, y
    integer :: ival
    real :: rval
    character(:), allocatable :: cval
    logical :: errc
    class(*), allocatable :: val

    type point
      real x, y
    end type

    !! Intrinsic type values
    call x%set_value(1)
    y = x
    call x%set_value(3.14)
    call y%get_value(ival, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(ival == 1, 'Expected ival to equal 1')) return
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(rval == 3.14, 'Expected rval to equal 3.14')) return

    !! Simple derived type values
    call x%set_value(point(1.0,2.0))
    y = x
    call x%set_value(3.14)
    call y%get_value(val)
    select type (val)
    type is (point)
      if (.not.check(val%x == 1.0 .and. val%y == 2.0, 'Incorrect point coordinates in val')) return
    class default
      call fail('Expected point')
      return
    end select
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(rval == 3.14, 'Expected rval to equal 3.14')) return

    !! Character type values
    call x%set_value('foo')
    y = x
    call x%set_value(3.14)
    call y%get_value(cval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(cval == 'foo', 'Expected cval to equal "foo"')) return
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(rval == 3.14, 'Expected rval to equal 3.14')) return

  end subroutine

  subroutine test_allocatable_component
    type record
      integer, allocatable :: data(:)
    end type
    type(record) :: input
    type(any_scalar) :: x, y
    class(*), allocatable :: value

    input%data = [1,2]
    call x%set_value(input)
    y = x
    input%data = 0
    call x%set_value(input)
    call y%get_value(value)
    select type (value)
    type is (record)
      if (.not.check(allocated(value%data), 'Lost allocatable component')) return
      if (.not.check(size(value%data) == 2, 'Component size changed')) return
      if (any(value%data /= [1,2])) call fail('Copy did not retain independent component values')
    class default
      call fail('Incorrect derived type after assignment')
    end select
  end subroutine

  subroutine test_shallow_assignment

    type(any_scalar) :: x, y
    class(*), allocatable :: xval, yval
    integer, pointer :: xp, yp

    type box
      integer, pointer :: n => null()
    end type
    type(box) :: b

    allocate(b%n)
    b%n = 1

    call x%set_value(b) ! x value is shallow copy of b
    y = x ! y value is a shallow copy of x

    call x%get_value(xval)
    select type (xval)
    type is (box)
      xp => xval%n
    class default
      call fail('Expected a box value')
      return
    end select

    call y%get_value(yval)
    select type (yval)
    type is (box)
      yp => yval%n
    class default
      call fail('Expected a box value')
      return
    end select

    if (.not.associated(xp,yp)) call fail('Pointer association lost for xp')
    if (.not.associated(xp,b%n)) call fail('Pointer association lost for xp')

    deallocate(b%n) ! clean-up in case we use a memory checker

  end subroutine

end program test_any_scalar_type
