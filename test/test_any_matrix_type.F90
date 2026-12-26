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

program test_any_matrix_type

  use parameter_list_type
  use,intrinsic :: iso_fortran_env, only: int32, int64, real32, real64
  use test_support
  implicit none

  call test_set_get_int32
  call report_case('any_matrix / integer(int32)')
  call test_set_get_int64
  call report_case('any_matrix / integer(int64)')
  call test_set_get_real32
  call report_case('any_matrix / real(real32)')
  call test_set_get_real64
  call report_case('any_matrix / real(real64)')
  call test_set_get_cmplx32
  call report_case('any_matrix / complex(real32)')
  call test_set_get_cmplx64
  call report_case('any_matrix / complex(real64)')
  call test_set_get_logical
  call report_case('any_matrix / logical')
  call test_set_get_character
  call report_case('any_matrix / character')
  call test_get_value
  call report_case('any_matrix / polymorphic retrieval')
  call test_value_ptr
  call report_case('any_matrix / pointer access')
  call test_derived_type_value
  call report_case('any_matrix / derived type')
  call test_assignment
  call report_case('any_matrix / assignment')
  call test_allocatable_component
  call report_case('any_matrix / allocatable component')
  call test_shallow_assignment
  call report_case('any_matrix / pointer components')

  call finish()

contains

  subroutine test_set_get_int32

    type(any_matrix) :: x
    integer(int32), allocatable :: val(:,:), ref(:,:)
    integer(int64), allocatable :: bad(:,:)
    logical :: errc

    ref = reshape([integer(int32) :: 5, 7, 3, 1, 0, 5], shape=[2,3])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    ref = reshape([integer(int32) :: 11, 13], shape=[1,2])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_int64

    type(any_matrix) :: x
    integer(int64), allocatable :: val(:,:), ref(:,:)
    integer(int32), allocatable :: bad(:,:)
    logical :: errc

    ref = reshape([integer(int64) :: 5, 7, 3, 1, 0, 5], shape=[2,3])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    ref = reshape([integer(int32) :: 11, 13], shape=[1,2])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_real32

    type(any_matrix) :: x
    real(real32), allocatable :: val(:,:), ref(:,:)
    real(real64), allocatable :: bad(:,:)
    logical :: errc

    ref = reshape([real(real32) :: 5, 7, 3, 1, 0, 5], shape=[2,3])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    ref = reshape([real(real32) :: 11, 13], shape=[1,2])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_real64

    type(any_matrix) :: x
    real(real64), allocatable :: val(:,:), ref(:,:)
    real(real32), allocatable :: bad(:,:)
    logical :: errc

    ref = reshape([real(real64) :: 5, 7, 3, 1, 0, 5], shape=[2,3])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    ref = reshape([real(real64) :: 11, 13], shape=[1,2])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_cmplx32

    type(any_matrix) :: x
    complex(real32), allocatable :: val(:,:), ref(:,:), a
    complex(real64), allocatable :: bad(:,:)
    logical :: errc
    integer :: j

    a = cmplx(1,-1,kind=real32)
    ref = reshape([(j*a, j=1,6)], shape=[2,3])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    a = cmplx(2,3,kind=real32)
    ref = reshape([(j*a, j=1,2)], shape=[1,2])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_cmplx64

    type(any_matrix) :: x
    complex(real64), allocatable :: val(:,:), ref(:,:), a
    complex(real32), allocatable :: bad(:,:)
    logical :: errc
    integer :: j

    a = cmplx(1,-1,kind=real64)
    ref = reshape([(j*a, j=1,6)], shape=[2,3])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    a = cmplx(2,3,kind=real64)
    ref = reshape([(j*a, j=1,2)], shape=[1,2])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val == ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_logical

    type(any_matrix) :: x
    logical, allocatable :: val(:,:), ref(:,:)
    integer, allocatable :: bad(:,:)
    logical :: errc

    ref = reshape([.true.,.false.], shape=[1,2])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val .eqv. ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    ref = reshape([.false.], shape=[1,1])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(all(val .eqv. ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_character

    type(any_matrix) :: x
    character(:), allocatable :: val(:,:), ref(:,:)
    integer, allocatable :: bad(:,:)
    logical :: errc

    ref = reshape(['foo','bar'], shape=[2,1])
    x = any_matrix(ref)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(len(val) == 3, 'Incorrect character length')) return
    if (.not.check(all(val == ref), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    ref = reshape(['fubar'], shape=[1,1])
    call x%set_value(ref) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(ref)), 'Incorrect result shape')) return
    if (.not.check(len(val) == 5, 'Incorrect character length')) return
    if (.not.check(all(val == ref), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_get_value

    type(any_matrix) :: x
    class(*), allocatable :: val(:,:)
    integer, allocatable :: iref(:,:)
    real, allocatable :: rref(:,:)
    character(:), allocatable :: cref(:,:)

    iref = reshape([1,2,3,4,5,6], shape=[3,2])
    call x%set_value(iref)
    call x%get_value(val)
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(iref)), 'Incorrect result shape')) return
    select type (val)
    type is (integer)
      if (.not.check(all(val == iref), 'Incorrect integer value')) return
    class default
      call fail('Expected integer')
      return
    end select

    rref = reshape([1.0,3.14], shape=[1,2])
    call x%set_value(rref)
    call x%get_value(val)
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(rref)), 'Incorrect result shape')) return
    select type (val)
    type is (real)
      if (.not.check(all(val == rref), 'Incorrect real value')) return
    class default
      call fail('Expected real')
      return
    end select

    cref = reshape(['biz','bat'], shape=[2,1])
    call x%set_value(cref)
    call x%get_value(val)
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(all(shape(val) == shape(cref)), 'Incorrect result shape')) return
    select type (val)
    type is (character(*))
      if (.not.check(all(val == cref), 'Incorrect character(*) value')) return
    class default
      call fail('Expected character(*)')
      return
    end select

  end subroutine

  subroutine test_value_ptr

    type(any_matrix), target :: x
    class(*), pointer :: val(:,:)
    integer, allocatable :: iref(:,:)
    real, allocatable :: rref(:,:)
    character(:), allocatable :: cref(:,:)

    iref = reshape([1,2,3,4,5,6], shape=[3,2])
    call x%set_value(iref)
    val => x%value_ptr()
    select type (val)
    type is (integer)
      if (.not.check(all(val == iref), 'Incorrect integer value')) return
    class default
      call fail('Expected integer')
      return
    end select

    rref = reshape([1.0,3.14], shape=[1,2])
    call x%set_value(rref)
    val => x%value_ptr()
    select type (val)
    type is (real)
      if (.not.check(all(val == rref), 'Incorrect real value')) return
    class default
      call fail('Expected real')
      return
    end select

    cref = reshape(['biz','bat'], shape=[2,1])
    call x%set_value(cref)
    val => x%value_ptr()
    select type (val)
    type is (character(*))
      if (.not.check(all(val == cref), 'Incorrect character(*) value')) return
    class default
      call fail('Expected character(*)')
      return
    end select

  end subroutine

  subroutine test_derived_type_value

    type(any_matrix) :: x
    class(*), allocatable :: val(:,:)
    class(*), pointer :: ptr(:,:)

    type point
      real x, y
    end type

    x = any_matrix(reshape([point(1.0,2.0),point(3.0,4.0)], shape=[1,2]))
    call x%get_value(val)
    select type (val)
    type is (point)
      if (.not.check(all(val%x == reshape([1.0,3.0],shape=[1,2])) .and. all(val%y == reshape([2.0,4.0],shape=[1,2])), &
                     'Incorrect point coordinates')) return
    class default
      call fail('Expected point')
      return
    end select

    call x%set_value(reshape([point(1.0,2.0)], shape=[1,1]))
    ptr => x%value_ptr()
    select type (ptr)
    type is (point)
      if (.not.check(ptr(1,1)%x == 1.0 .and. ptr(1,1)%y == 2.0, 'Incorrect point coordinates')) return
    class default
      call fail('Expected point')
      return
    end select

  end subroutine

  subroutine test_assignment

    type(any_matrix) :: x, y
    integer, allocatable :: ival(:,:)
    real, allocatable :: rval(:,:)
    character(:), allocatable :: cval(:,:)
    logical :: errc
    class(*), allocatable :: val(:,:)

    type point
      real x, y
    end type

    !! Intrinsic type values
    call x%set_value(reshape([1,2],shape=[2,1]))
    y = x
    call x%set_value(reshape([3.14],shape=[1,1]))
    call y%get_value(ival, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(ival == reshape([1,2],shape=[2,1])), 'Expected matrix elements [1,2]')) return
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(rval(1,1) == 3.14, 'Expected rval(1,1) to equal 3.14')) return

    !! Simple derived type values
    call x%set_value(reshape([point(1.0,2.0)],shape=[1,1]))
    y = x
    call x%set_value(reshape([1.0,3.14],shape=[1,2]))
    call y%get_value(val)
    select type (val)
    type is (point)
      if (.not.check(val(1,1)%x == 1.0 .and. val(1,1)%y == 2.0, 'Incorrect point coordinates in val')) return
    class default
      call fail('Expected point')
      return
    end select
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(rval == reshape([1.0,3.14],shape=[1,2])), 'Expected matrix elements [1.0,3.14]')) return

    !! Character type values
    call x%set_value(reshape(['foo','bar'],shape=[1,2]))
    y = x
    call x%set_value(reshape([3.14],shape=[1,1]))
    call y%get_value(cval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(cval(1,:) == ['foo','bar']), 'Expected cval contents ["foo","bar"]')) return
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(rval(1,1) == 3.14, 'Expected rval(1,1) to equal 3.14')) return

  end subroutine

  subroutine test_allocatable_component
    type record
      integer, allocatable :: data(:)
    end type
    type(record) :: input(1,1)
    type(any_matrix) :: x, y
    class(*), allocatable :: value(:,:)

    input(1,1)%data = [1,2]
    call x%set_value(input)
#ifdef NAG_BUG20261225
    ! NAG 7.2 crashes copying the assignment temporary for this type.
    ! Invoke the same binding directly, as in list_item_copy.
    call y%copy(x)
#else
    y = x
#endif
    input(1,1)%data = 0
    call x%set_value(input)
    call y%get_value(value)
    select type (value)
    type is (record)
      if (.not.check(allocated(value(1,1)%data), 'Lost allocatable component')) return
      if (.not.check(size(value(1,1)%data) == 2, 'Component size changed')) return
      if (any(value(1,1)%data /= [1,2])) call fail('Copy did not retain independent component values')
    class default
      call fail('Incorrect derived type after assignment')
    end select
  end subroutine

  subroutine test_shallow_assignment

    type(any_matrix) :: x, y
    class(*), allocatable :: xval(:,:), yval(:,:)
    integer, pointer :: xp1, yp1, xp2, yp2

    type box
      integer, pointer :: n => null()
    end type
    type(box) :: b(1,2)

    allocate(b(1,1)%n, b(1,2)%n)
    b(1,1)%n = 1
    b(1,2)%n = 2

    call x%set_value(b) ! x value is shallow copy of b
    y = x ! y value is a shallow copy of x

    call x%get_value(xval)
    select type (xval)
    type is (box)
      xp1 => xval(1,1)%n
      xp2 => xval(1,2)%n
    class default
      call fail('Expected a box value')
      return
    end select

    call y%get_value(yval)
    select type (yval)
    type is (box)
      yp1 => yval(1,1)%n
      yp2 => yval(1,2)%n
    class default
      call fail('Expected a box value')
      return
    end select

    if (.not.associated(xp1,yp1)) call fail('Pointer association lost for xp1')
    if (.not.associated(xp1,b(1,1)%n)) call fail('Pointer association lost for xp1')
    if (.not.associated(xp2,yp2)) call fail('Pointer association lost for xp2')
    if (.not.associated(xp2,b(1,2)%n)) call fail('Pointer association lost for xp2')

    deallocate(b(1,1)%n,b(1,2)%n) ! clean-up in case we use a memory checker

  end subroutine

end program test_any_matrix_type
