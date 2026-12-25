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

program test_parameter_list_iterator

  use parameter_list_type
  use test_support
  implicit none

  call test_iterator
  call report_case('iterator / values and sublist filtering')
  call test_end
  call report_case('iterator / empty ranges and end position')
  call test_copy
  call report_case('iterator / independent advancement after assignment')
  call test_accessors
  call report_case('iterator / visit each name once and check pointer association')
  call finish()

contains

  subroutine test_end
    type(parameter_list) :: p
    type(parameter_list_iterator) :: iter

    iter = parameter_list_iterator(p)
    if (.not.iter%at_end() .or. iter%count() /= 0) call fail('Empty list has a current parameter')
    call iter%next()
    if (.not.iter%at_end() .or. iter%count() /= 0) call fail('next moved past the end position')
    call p%set('x', 1)
    iter = parameter_list_iterator(p, sublists_only=.true.)
    if (.not.iter%at_end() .or. iter%count() /= 0) call fail('Filter returned a scalar')
  end subroutine

  subroutine test_copy
    type(parameter_list) :: p
    type(parameter_list_iterator) :: iter, copy
    character(:), allocatable :: first

    call p%set('a', 1)
    call p%set('b', 2)
    iter = parameter_list_iterator(p)
    if (.not.check(.not.iter%at_end(), 'Empty iterator')) return
    first = iter%name()
    copy = iter
    call iter%next()
    if (.not.check(.not.copy%at_end(), 'Iterator copy reached the end')) return
    if (copy%name() /= first .or. copy%count() /= 2) call fail('Copy advanced with original')
    if (.not.check(.not.iter%at_end(), 'Missing second parameter')) return
    if (iter%name() == first .or. iter%count() /= 1) call fail('Original did not advance')
    call copy%next()
    if (.not.check(.not.copy%at_end(), 'Copy skipped second parameter')) return
    if (copy%name() /= iter%name()) call fail('Iterators disagree after the same number of steps')
  end subroutine

  subroutine test_accessors
    type(parameter_list) :: p
    type(parameter_list), pointer :: child
    type(parameter_list_iterator) :: iter
    class(*), pointer :: scalar, vector(:), matrix(:,:)
    character(:), allocatable :: name
    logical :: seen(4)
    integer :: i

    call p%set('1', 1)
    call p%set('2', [2])
    call p%set('3', reshape([3],[1,1]))
    child => p%sublist('4')
    seen = .false.
    iter = parameter_list_iterator(p)
    do while (.not.iter%at_end())
      name = iter%name()
      i = index('1234', name)
      if (.not.check(len(name) == 1 .and. i > 0, 'Unexpected parameter name: ' // name)) return
      if (.not.check(.not.seen(i), 'Repeated parameter: ' // name)) return
      seen(i) = .true.
      scalar => iter%scalar()
      vector => iter%vector()
      matrix => iter%matrix()
      child => iter%sublist()
      if (associated(scalar) .neqv. (i == 1)) call fail('Incorrect scalar pointer for ' // name)
      if (associated(vector) .neqv. (i == 2)) call fail('Incorrect vector pointer for ' // name)
      if (associated(matrix) .neqv. (i == 3)) call fail('Incorrect matrix pointer for ' // name)
      if (associated(child) .neqv. (i == 4)) call fail('Incorrect sublist pointer for ' // name)
      call iter%next()
    end do
    if (.not.all(seen)) call fail('Iterator skipped a parameter')
  end subroutine

  subroutine test_iterator

    type(parameter_list) :: p
    type(parameter_list), pointer :: sl, sl2
    type(parameter_list_iterator) :: piter

    integer :: j
    type point; real x, y; end type
    class(parameter_value), pointer :: pval
    class(*), pointer :: scalar, scalar1, vector(:), vector1(:), matrix(:,:), matrix1(:,:)

    !! Populate a parameter list.
    call p%set('integer', 1)
    call p%set('real', [2.0])
    call p%set('matrix', reshape([1,2,3,4,5,6],shape=[2,3]))
    sl => p%sublist ('sublist')
    call p%set('string', 'hello')
    call p%set('point', point(1.0,2.0))

    !! Walk the list.
    piter = parameter_list_iterator(p)
    if (.not.check(piter%count() == 6, 'Expected 6 remaining parameters')) return
    do j = piter%count(), 1, -1
      if (.not.check(.not.piter%at_end(), 'Iterator reached the end too soon')) return
      if (.not.check(piter%count() == j, 'Incorrect remaining parameter count')) return
      call piter%next()
    end do
    if (.not.check(piter%count() == 0, 'Expected 0 remaining parameters')) return
    if (.not.check(piter%at_end(), 'Iterator did not reach the end')) return

    !! Walk the list again and check values this time.
    piter = parameter_list_iterator(p)
    do while (.not.piter%at_end())
      pval => piter%value()
      select type (pval)
      type is (any_scalar)
        if (.not.check(piter%is_scalar(), 'Expected scalar at iterator position')) return
        if (.not.check(.not.piter%is_sublist(), 'Unexpected sublist at iterator position')) return
        if (.not.check(.not.piter%is_vector(), 'Unexpected vector at iterator position')) return
        if (.not.check(.not.piter%is_matrix(), 'Unexpected matrix at iterator position')) return
        scalar1 => piter%scalar()
        scalar => pval%value_ptr()
        if (.not.check(associated(scalar,scalar1), 'Inconsistent scalar pointers')) return
        select type (scalar)
        type is (integer)
          if (.not.check(piter%name() == 'integer', 'Expected parameter named "integer"')) return
          if (.not.check(scalar == 1, 'Expected scalar to equal 1')) return
        type is (character(*))
          if (.not.check(piter%name() == 'string', 'Expected parameter named "string"')) return
          if (.not.check(scalar == 'hello', 'Expected scalar to equal "hello"')) return
        type is (point)
          if (.not.check(piter%name() == 'point', 'Expected parameter named "point"')) return
          if (.not.check(scalar%x == 1 .and. scalar%y == 2, 'Incorrect point coordinates in scalar')) return
        class default
          call fail('Unexpected scalar type')
          return
        end select
      type is (any_vector)
        if (.not.check(piter%is_vector(), 'Expected vector at iterator position')) return
        if (.not.check(.not.piter%is_sublist(), 'Unexpected sublist at iterator position')) return
        if (.not.check(.not.piter%is_scalar(), 'Unexpected scalar at iterator position')) return
        if (.not.check(.not.piter%is_matrix(), 'Unexpected matrix at iterator position')) return
        vector => pval%value_ptr()
        vector1 => piter%vector()
        if (.not.check(associated(vector,vector1), 'Inconsistent vector pointers')) return
        select type (vector)
        type is (real)
          if (.not.check(piter%name() == 'real', 'Expected parameter named "real"')) return
          if (.not.check(all(vector == [2.0]), 'Expected vector contents [2.0]')) return
          select type (vector1)
          type is (real)
            if (.not.check(all(vector1 == [2.0]), 'Expected vector1 contents [2.0]')) return
            if (.not.check(all(vector1 == vector), 'Vector accessors disagree')) return
          class default
            call fail('Expected real vector from vector()')
            return
          end select
        class default
          call fail('Expected real vector from value()')
          return
        end select
      type is (any_matrix)
        if (.not.check(piter%is_matrix(), 'Expected matrix at iterator position')) return
        if (.not.check(.not.piter%is_sublist(), 'Unexpected sublist at iterator position')) return
        if (.not.check(.not.piter%is_scalar(), 'Unexpected scalar at iterator position')) return
        if (.not.check(.not.piter%is_vector(), 'Unexpected vector at iterator position')) return
        matrix => pval%value_ptr()
        matrix1 => piter%matrix()
        if (.not.check(associated(matrix,matrix1), 'Inconsistent matrix pointers')) return
        select type (matrix)
        type is (integer)
          if (.not.check(piter%name() == 'matrix', 'Expected parameter named "matrix"')) return
          if (.not.check(all(matrix == reshape([1,2,3,4,5,6],shape=[2,3])), &
                         'Incorrect matrix contents from value()')) return
          select type (matrix1)
          type is (integer)
            if (.not.check(all(matrix1 == reshape([1,2,3,4,5,6],shape=[2,3])), &
                           'Incorrect matrix contents from matrix()')) return
            if (.not.check(all(matrix1 == matrix), 'Matrix accessors disagree')) return
          class default
            call fail('Expected integer matrix from matrix()')
            return
          end select
        class default
          call fail('Expected integer matrix from value()')
          return
        end select
      type is (parameter_list)
        if (.not.check(piter%is_sublist(), 'Expected sublist at iterator position')) return
        if (.not.check(.not.piter%is_scalar(), 'Unexpected scalar at iterator position')) return
        if (.not.check(.not.piter%is_vector(), 'Unexpected vector at iterator position')) return
        if (.not.check(.not.piter%is_matrix(), 'Unexpected matrix at iterator position')) return
        sl2 => piter%sublist()
        if (.not.check(associated(sl,sl2), 'Inconsistent sublist pointers')) return
        if (.not.check(associated(sl,pval), 'Inconsistent sublist pointers')) return
      class default
        call fail('Unexpected dynamic type from value()')
        return
      end select
      call piter%next
    end do

    !! Add to the list for the remaining test.
    call p%set('foo', 42)
    sl => p%sublist('sublist2')
    call p%set('bar', 42)

    !! Walk the list, sublists only this time.
    piter = parameter_list_iterator(p, sublists_only=.true.)
    if (.not.check(piter%count() == 2, 'Expected 2 remaining parameters')) return
    do j = piter%count(), 1, -1
      if (.not.check(.not.piter%at_end(), 'Iterator reached the end too soon')) return
      if (.not.check(piter%count() == j, 'Incorrect remaining parameter count')) return
      if (.not.check(piter%is_sublist(), 'Expected sublist at iterator position')) return
      call piter%next
    end do
    if (.not.check(piter%count() == 0, 'Expected 0 remaining parameters')) return
    if (.not.check(piter%at_end(), 'Iterator did not reach the end')) return

  end subroutine

end program test_parameter_list_iterator
