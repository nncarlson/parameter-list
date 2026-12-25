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

program test_parameter_list_json_input

  use parameter_list_type
  use parameter_list_json
  use test_support
  implicit none

  call test_vector_valid
  call report_case('input / homogeneous vectors')
  call test_vector_invalid
  call report_case('errors / heterogeneous vectors')
  call test_string_array
  call report_case('input / character arrays')
  call test_integer_range
  call report_case('input / default integer range')
  call test_objects
  call report_case('input / nested and empty objects')
  call test_matrices
  call report_case('input / matrix types and column order')
  call test_stream
  call report_case('input / comments and root paths')
  call test_stream_error
  call report_case('errors / incomplete stream')
  call test_append
  call report_case('input / append and preserve values on error')
  call expect_failure('[]', '"{" expected')
  call expect_failure('true', '"{" expected')
  call report_case('errors / nonobject root')
  call expect_failure('{"a":1,"a":2}', 'already exists')
  call expect_failure('{"a":{"b":1,"b":2}}', 'already exists')
  call report_case('errors / duplicate names')
  call expect_failure('{"a":[]}', '0-sized arrays')
  call expect_failure('{"a":[[]]}', '0-sized arrays')
  call expect_failure('{"a":[[1],[]]}', '0-sized arrays')
  call report_case('errors / empty arrays')
  call expect_failure('{"a":[[1,2],[3]]}', 'irregular array shape')
  call expect_failure('{"a":[[1],[2,3]]}', 'irregular array shape')
  call expect_failure('{"a":[1,[2]]}', 'irregular array shape')
  call expect_failure('{"a":[[1],2]}', 'irregular array shape')
  call report_case('errors / irregular arrays')
  call expect_failure('{"a":[[[1]]]}', 'rank greater than 2')
  call expect_failure('{"a":[{"x":1}]}')
  call expect_failure('{"a":[1,null]}', 'null values are not allowed')
  call report_case('errors / unsupported arrays and elements')
  call expect_failure('{"a":')
  call expect_failure('{"a":1} {"b":2}')
  call report_case('errors / incomplete or extra JSON input')

  call finish()

contains

  subroutine test_objects
    type(parameter_list), pointer :: root, child, leaf
    character(:), allocatable :: errmsg
    logical :: flag
    integer :: stat

    call parameter_list_from_json_string('{}', root, errmsg)
    if (.not.check(associated(root), 'Rejected empty object')) return
    if (root%count() /= 0) call fail('Empty object created parameters')
    deallocate(root)

    call parameter_list_from_json_string('{"a":{"b":{},"enabled":true},"enabled":false}', root, errmsg)
    if (.not.check(associated(root), 'Rejected nested objects')) return
    if (.not.root%is_sublist('a')) then
      call fail('Missing sublist a')
    else
      child => root%sublist('a')
      if (.not.child%is_sublist('b')) then
        call fail('Missing empty sublist b')
      else
        leaf => child%sublist('b')
        if (leaf%count() /= 0 .or. leaf%path() /= '/a/b') call fail('Incorrect empty sublist at /a/b')
      end if
      call child%get('enabled', flag, stat)
      if (stat /= 0) then
        call fail('Missing nested logical')
      else if (.not.flag) then
        call fail('Expected true at /a/enabled')
      end if
    end if
    call root%get('enabled', flag, stat)
    if (stat /= 0) then
      call fail('Missing logical after nested object')
    else if (flag) then
      call fail('Expected false at /enabled')
    end if
    deallocate(root)
  end subroutine

  subroutine test_matrices
    use iso_fortran_env, only: real64
    type(parameter_list) :: p
    integer, allocatable :: i(:,:)
    real(real64), allocatable :: r(:,:)
    logical, allocatable :: l(:,:)
    character(:), allocatable :: s(:,:), errmsg
    integer :: stat

    call parameters_from_json_string('{"i":[[1,2],[3,4],[5,6]],"r":[[1.5],[2.5]],' // &
      '"l":[[true,false],[false,true]],"s":[["a","bb"],["ccc","d"]]}', p, stat, errmsg)
    if (stat /= 0) then
      call fail(errmsg)
      return
    end if
    call p%get('i', i, stat)
    if (.not.check(stat == 0, 'Expected integer matrix')) return
    if (.not.check(all(shape(i) == [2,3]), 'Each inner array must be a column')) return
    if (any(i /= reshape([1,2,3,4,5,6], [2,3]))) call fail('Incorrect integer column order')
    call p%get('r', r, stat)
    if (.not.check(stat == 0, 'Expected real64 matrix')) return
    if (.not.check(all(shape(r) == [1,2]), 'Incorrect real matrix shape')) return
    if (any(r(1,:) /= [1.5_real64,2.5_real64])) call fail('Incorrect real matrix')
    call p%get('l', l, stat)
    if (.not.check(stat == 0, 'Expected logical matrix')) return
    if (.not.check(all(shape(l) == [2,2]), 'Incorrect logical matrix shape')) return
    if (any(l .neqv. reshape([.true.,.false.,.false.,.true.],[2,2]))) call fail('Incorrect logical matrix')
    call p%get('s', s, stat)
    if (.not.check(stat == 0, 'Expected character matrix')) return
    if (.not.check(all(shape(s) == [2,2]), 'Incorrect character matrix shape')) return
    if (len(s) /= 3) call fail('Expected longest string to determine element length')
    if (any(s /= reshape(['a  ','bb ','ccc','d  '],[2,2]))) call fail('Incorrect character padding or order')
  end subroutine

  subroutine open_stream(unit, text)
    integer, intent(out) :: unit
    character(*), intent(in) :: text

    open(newunit=unit, status='scratch', access='stream', form='unformatted')
    write(unit) text
    rewind(unit)
  end subroutine

  subroutine test_stream
    character(*), parameter :: text = '// before' // achar(10) // '{"a/b~":{/* inside */"n":3}} // after'
    type(parameter_list), pointer :: p, child
    character(:), allocatable :: errmsg
    integer :: unit, n, stat

    call open_stream(unit, text)
    call parameter_list_from_json_stream(unit, p, errmsg)
    if (associated(p)) then
      if (p%path() /= '' .or. .not.p%is_sublist('a/b~')) call fail('Unexpected default root or missing child')
      deallocate(p)
    else
      call fail(errmsg)
    end if
    rewind(unit)
    call parameter_list_from_json_stream(unit, '/config', p, errmsg)
    close(unit)
    if (.not.check(associated(p), 'Named stream input failed')) return
    if (p%path() /= '/config') call fail('Incorrect root path')
    if (p%is_sublist('a/b~')) then
      child => p%sublist('a/b~')
      if (child%path() /= '/config/a~1b~0') call fail('Incorrect escaped child path')
      call child%get('n', n, stat)
      if (stat /= 0) then
        call fail('Missing integer in stream')
      else if (n /= 3) then
        call fail('Incorrect integer in stream')
      end if
    else
      call fail('Missing nested object')
    end if
    deallocate(p)
    call expect_failure(text)
  end subroutine

  subroutine test_stream_error
    type(parameter_list), pointer :: p
    character(:), allocatable :: errmsg
    integer :: unit

    call open_stream(unit, '{"a":')
    call parameter_list_from_json_stream(unit, p, errmsg)
    close(unit)
    if (associated(p)) then
      call fail('Returned a list for incomplete stream input')
      deallocate(p)
    end if
    if (.not.check(allocated(errmsg), 'Missing stream diagnostic')) return
    if (len_trim(errmsg) == 0) call fail('Empty stream diagnostic')
  end subroutine

  subroutine test_append
    type(parameter_list) :: p
    integer :: stat, unit, n
    character(:), allocatable :: errmsg

    call p%set('old', 1)
    call parameters_from_json_string('{"new":2}', p, stat, errmsg)
    if (.not.check(stat == 0, 'Could not append from string')) return
    call open_stream(unit, '{"extra":3,"old":4}')
    call parameters_from_json_stream(unit, p, stat, errmsg)
    close(unit)
    if (.not.check(stat /= 0, 'Accepted duplicate name in stream')) return
    if (.not.check(allocated(errmsg), 'Missing duplicate diagnostic')) return
    if (index(errmsg, 'already exists') == 0) call fail('Incorrect diagnostic: ' // errmsg)
    call p%get('old', n, stat)
    if (.not.check(stat == 0, 'Lost original parameter')) return
    if (n /= 1) call fail('Duplicate replaced original value')
    call p%get('new', n, stat)
    if (.not.check(stat == 0, 'Lost parameter appended from string')) return
    if (n /= 2) call fail('Incorrect value appended from string')
    call p%get('extra', n, stat)
    if (.not.check(stat == 0, 'Lost parameter preceding the duplicate')) return
    if (n /= 3) call fail('Incorrect value preceding duplicate')
  end subroutine

  subroutine test_vector_valid
    call accept_vector('[1,2]')
    call accept_vector('[1.0,2.0]')
    call accept_vector('[true,false]')
    call accept_vector('["boy","girl"]')
  end subroutine

  subroutine accept_vector(vector)
    character(*), intent(in) :: vector
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg

    call parameter_list_from_json_string('{"array":' // vector // '}', plist, errmsg)
    if (.not.check(associated(plist), 'Rejected homogeneous vector ' // vector)) return
    deallocate(plist)
  end subroutine

  subroutine test_vector_invalid
    call expect_failure('{"array":[1,2.0]}', 'expecting an integer value')
    call expect_failure('{"array":[1,true]}')
    call expect_failure('{"array":[1,"girl"]}')
    call expect_failure('{"array":[1.0,false]}')
    call expect_failure('{"array":[1.0,"boy"]}')
    call expect_failure('{"array":["s",1]}', 'expecting a string value')
    call expect_failure('{"array":[true,"boy"]}')
  end subroutine

  subroutine expect_failure(text, fragment)
    character(*), intent(in) :: text
    character(*), optional, intent(in) :: fragment
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg

    call parameter_list_from_json_string(text, plist, errmsg)
    if (associated(plist)) then
      call fail('Accepted invalid input ' // text)
      deallocate(plist)
      return
    end if
    if (.not.check(allocated(errmsg), 'Missing diagnostic for ' // text)) return
    if (.not.check(len_trim(errmsg) > 0, 'Empty diagnostic for ' // text)) return
    if (present(fragment)) then
      if (index(errmsg, fragment) == 0) call fail('Expected "' // fragment // '" in diagnostic: ' // errmsg)
    end if
  end subroutine

  !! This tests the construction of string-valued arrays, which trips bugs in
  !! some compilers.

  subroutine test_string_array
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg, array(:)
    integer :: stat
    call parameter_list_from_json_string('{"array":["f","bar"]}', plist, errmsg)
    if (.not.check(associated(plist), 'Failed to read character array')) return
    call plist%get('array', array, stat=stat, errmsg=errmsg)
    if (stat /= 0) then
      call fail('Failed to retrieve character array: ' // errmsg)
    else if (size(array) /= 2) then
      call fail('Expected two character elements')
    else if (len(array) /= 3 .or. any(array /= ['f  ','bar'])) then
      call fail('Incorrect character array contents')
    end if
    deallocate(plist)
  end subroutine

  subroutine test_integer_range
    use, intrinsic :: iso_fortran_env, only: int32, int64
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg
    integer, allocatable :: values(:)
    integer :: n

    if (kind(0) /= int32) then
      call skip_case('Requires 32-bit default integers')
      return
    end if
    call parameter_list_from_json_string('{"n":2147483647,"a":[-2147483648,0]}', plist, errmsg)
    if (.not.associated(plist)) then
      call fail(errmsg)
      return
    end if
    call plist%get('n', n)
    call plist%get('a', values)
    if (n /= huge(0) .or. values(1) /= -2147483648_int64) call fail('integer boundary changed')
    deallocate(plist)

    call expect_failure('{"n":2147483648}', 'default integer range')
    call expect_failure('{"a":[0,-2147483649]}', 'default integer range')
    call expect_failure('{"a":[[0,2147483648]]}', 'default integer range')
  end subroutine

end program test_parameter_list_json_input
