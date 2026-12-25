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

program test_any_vector_type

  use parameter_list_type
  use,intrinsic :: iso_fortran_env, only: int32, int64, real32, real64
  use test_support
  implicit none

  call test_set_get_int32
  call report_case('any_vector / integer(int32)')
  call test_set_get_int64
  call report_case('any_vector / integer(int64)')
  call test_set_get_real32
  call report_case('any_vector / real(real32)')
  call test_set_get_real64
  call report_case('any_vector / real(real64)')
  call test_set_get_cmplx32
  call report_case('any_vector / complex(real32)')
  call test_set_get_cmplx64
  call report_case('any_vector / complex(real64)')
  call test_set_get_logical
  call report_case('any_vector / logical')
  call test_set_get_character
  call report_case('any_vector / character')
  call test_get_value
  call report_case('any_vector / polymorphic retrieval')
  call test_value_ptr
  call report_case('any_vector / pointer access')
  call test_derived_type_value
  call report_case('any_vector / derived type')
  call test_assignment
  call report_case('any_vector / assignment')
  call test_allocatable_component
  call report_case('any_vector / allocatable component')
  call test_shallow_assignment
  call report_case('any_vector / pointer components')

  call finish()

contains

  subroutine test_set_get_int32

    type(any_vector) :: x
    integer(int32), allocatable :: val(:)
    integer(int64), allocatable :: bad(:)
    logical :: errc

    x = any_vector([5_int32, 7_int32])  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(all(val == [5,7]), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value([11_int32]) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(all(val == [11]), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_int64

    type(any_vector) :: x
    integer(int64), allocatable :: val(:)
    integer(int32), allocatable :: bad(:)
    logical :: errc

    x = any_vector([5_int64, 7_int64])  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(all(val == [5,7]), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value([11_int64]) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(all(val == [11]), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_real32

    type(any_vector) :: x
    real(real32), allocatable :: val(:)
    real(real64), allocatable :: bad(:)
    logical :: errc

    x = any_vector([5.0_real32, 7.0_real32])  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(all(val == [5.0,7.0]), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value([11.0_real32]) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(all(val == [11.0]), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_real64

    type(any_vector) :: x
    real(real64), allocatable :: val(:)
    real(real32), allocatable :: bad(:)
    logical :: errc

    x = any_vector([5.0_real64, 7.0_real64])  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(all(val == [5.0,7.0]), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value([11.0_real64]) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(all(val == [11.0]), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_cmplx32

    type(any_vector) :: x
    complex(real32), allocatable :: val(:), src(:)
    complex(real64), allocatable :: bad(:)
    logical :: errc

    src = [cmplx(1,2,kind=real32), cmplx(3,4,kind=real32)]
    x = any_vector(src)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(all(val == src), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    src = [cmplx(5,6,kind=real32)]
    call x%set_value(src) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(all(val == src), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_cmplx64

    type(any_vector) :: x
    complex(real64), allocatable :: val(:), src(:)
    complex(real32), allocatable :: bad(:)
    logical :: errc

    src = [cmplx(1,2,kind=real64), cmplx(3,4,kind=real64)]
    x = any_vector(src)  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(all(val == src), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    src = [cmplx(5,6,kind=real64)]
    call x%set_value(src) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(all(val == src), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_logical

    type(any_vector) :: x
    logical, allocatable :: val(:)
    integer, allocatable :: bad(:)
    logical :: errc

    x = any_vector([.true.,.false.])  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(all(val .eqv. [.true.,.false.]), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value([.false.]) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(all(val .eqv. [.false.]), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_set_get_character

    type(any_vector) :: x
    character(:), allocatable :: val(:)
    integer, allocatable :: bad(:)
    logical :: errc

    x = any_vector(['foo','bar'])  ! constructor

    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    if (.not.check(len(val) == 3, 'Incorrect character length')) return
    if (.not.check(all(val == ['foo','bar']), 'Constructor value was not retrieved correctly')) return
    call x%get_value(bad, errc)
    if (.not.check(errc, 'get_value accepted an incompatible type')) return

    call x%set_value(['fubar']) ! overwrite
    call x%get_value(val, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 1, 'Incorrect result shape')) return
    if (.not.check(len(val) == 5, 'Incorrect character length')) return
    if (.not.check(all(val == ['fubar']), 'Overwritten value was not retrieved correctly')) return

  end subroutine

  subroutine test_get_value

    type(any_vector) :: x
    class(*), allocatable :: val(:)

    call x%set_value([1,2,3])
    call x%get_value(val)
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 3, 'Incorrect result shape')) return
    select type (val)
    type is (integer)
      if (.not.check(all(val == [1,2,3]), 'Incorrect integer value')) return
    class default
      call fail('Expected integer')
      return
    end select

    call x%set_value([1.0,3.14])
    call x%get_value(val)
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    select type (val)
    type is (real)
      if (.not.check(all(val == [1.0,3.14]), 'Incorrect real value')) return
    class default
      call fail('Expected real')
      return
    end select

    call x%set_value(['biz','bat'])
    call x%get_value(val)
    if (.not.check(allocated(val), 'get_value did not allocate the result')) return
    if (.not.check(size(val) == 2, 'Incorrect result shape')) return
    select type (val)
    type is (character(*))
      if (.not.check(all(val == ['biz','bat']), 'Incorrect character(*) value')) return
    class default
      call fail('Expected character(*)')
      return
    end select

  end subroutine

  subroutine test_value_ptr

    type(any_vector), target :: x
    class(*), pointer :: val(:)

    call x%set_value([1,2,3])
    val => x%value_ptr()
    select type (val)
    type is (integer)
      if (.not.check(all(val == [1,2,3]), 'Incorrect integer value')) return
    class default
      call fail('Expected integer')
      return
    end select

    call x%set_value([1.0,3.14])
    val => x%value_ptr()
    select type (val)
    type is (real)
      if (.not.check(all(val == [1.0,3.14]), 'Incorrect real value')) return
    class default
      call fail('Expected real')
      return
    end select

    call x%set_value(['biz','bat'])
    val => x%value_ptr()
    select type (val)
    type is (character(*))
      if (.not.check(all(val == ['biz','bat']), 'Incorrect character(*) value')) return
    class default
      call fail('Expected character(*)')
      return
    end select

  end subroutine

  subroutine test_derived_type_value

    type(any_vector) :: x
    class(*), allocatable :: val(:)
    class(*), pointer :: ptr(:)

    type point
      real x, y
    end type

    x = any_vector([point(1.0,2.0),point(3.0,4.0)])
    call x%get_value(val)
    select type (val)
    type is (point)
      if (.not.check(all(val%x == [1.0,3.0]) .and. all(val%y == [2.0,4.0]), 'Incorrect point coordinates')) return
    class default
      call fail('Expected point')
      return
    end select

    call x%set_value([point(0.0,0.0)])
    ptr => x%value_ptr()
    select type (ptr)
    type is (point)
      if (.not.check(ptr(1)%x == 0.0 .and. ptr(1)%y == 0.0, 'Incorrect point coordinates')) return
    class default
      call fail('Expected point')
      return
    end select

  end subroutine

  subroutine test_assignment

    type(any_vector) :: x, y
    integer, allocatable :: ival(:)
    real, allocatable :: rval(:)
    character(:), allocatable :: cval(:)
    logical :: errc
    class(*), allocatable :: val(:)

    type point
      real x, y
    end type

    !! Intrinsic type values
    call x%set_value([1,2])
    y = x
    call x%set_value([3.14])
    call y%get_value(ival, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(ival == [1,2]), 'Expected ival contents [1,2]')) return
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(rval == [3.14]), 'Expected rval contents [3.14]')) return

    !! Simple derived type values
    call x%set_value([point(1.0,2.0)])
    y = x
    call x%set_value([1.0,3.14])
    call y%get_value(val)
    select type (val)
    type is (point)
      if (.not.check(val(1)%x == 1.0 .and. val(1)%y == 2.0, 'Incorrect point coordinates in val')) return
    class default
      call fail('Expected point')
      return
    end select
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(rval == [1.0,3.14]), 'Expected rval contents [1.0,3.14]')) return

    !! Character type values
    call x%set_value(['foo','bar'])
    y = x
    call x%set_value([3.14])
    call y%get_value(cval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(cval == ['foo','bar']), 'Expected cval contents ["foo","bar"]')) return
    call x%get_value(rval, errc)
    if (.not.check(.not.errc, 'get_value rejected the stored type')) return
    if (.not.check(all(rval == [3.14]), 'Expected rval contents [3.14]')) return

  end subroutine

  subroutine test_allocatable_component
    type record
      integer, allocatable :: data(:)
    end type
    type(record) :: input(1)
    type(any_vector) :: x, y
    class(*), allocatable :: value(:)

    input(1)%data = [1,2]
    call x%set_value(input)
    y = x
    input(1)%data = 0
    call x%set_value(input)
    call y%get_value(value)
    select type (value)
    type is (record)
      if (.not.check(allocated(value(1)%data), 'Lost allocatable component')) return
      if (.not.check(size(value(1)%data) == 2, 'Component size changed')) return
      if (any(value(1)%data /= [1,2])) call fail('Copy did not retain independent component values')
    class default
      call fail('Incorrect derived type after assignment')
    end select
  end subroutine

  subroutine test_shallow_assignment

    type(any_vector) :: x, y
    class(*), allocatable :: xval(:), yval(:)
    integer, pointer :: xp1, yp1, xp2, yp2

    type box
      integer, pointer :: n => null()
    end type
    type(box) :: b(2)

    allocate(b(1)%n, b(2)%n)
    b(1)%n = 1
    b(2)%n = 2

    call x%set_value(b) ! x value is shallow copy of b
    y = x ! y value is a shallow copy of x

    call x%get_value(xval)
    select type (xval)
    type is (box)
      xp1 => xval(1)%n
      xp2 => xval(2)%n
    class default
      call fail('Expected a box value')
      return
    end select

    call y%get_value(yval)
    select type (yval)
    type is (box)
      yp1 => yval(1)%n
      yp2 => yval(2)%n
    class default
      call fail('Expected a box value')
      return
    end select

    if (.not.associated(xp1,yp1)) call fail('Pointer association lost for xp1')
    if (.not.associated(xp1,b(1)%n)) call fail('Pointer association lost for xp1')
    if (.not.associated(xp2,yp2)) call fail('Pointer association lost for xp2')
    if (.not.associated(xp2,b(2)%n)) call fail('Pointer association lost for xp2')

    deallocate(b(1)%n,b(2)%n) ! clean-up in case we use a memory checker

  end subroutine

end program test_any_vector_type
