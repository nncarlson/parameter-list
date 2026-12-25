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

program test_parameter_list_json

  use parameter_list_type
  use parameter_list_json

  integer :: stat = 0

  call test_vector_valid
  call test_vector_invalid
  call test_string_array
  call test_integer_range
  call test_empty_strings
  call test_best_effort_output
  call test_round_trip(.false.)
  call test_round_trip(.true.)

  if (stat /= 0) stop 1

contains

  !! This is meant to test the MY_SAME_TYPE_AS function which replaced earlier
  !! non-portable/non-standard use of the SAME_TYPE_AS intrinsic function.
  !! Here we are processing valid vectors (for a parameter list) of the JSON
  !! values integer, real, boolean, and string.

  subroutine test_vector_valid
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg
    call parameter_list_from_json_string('{"array":[1,2]}', plist, errmsg)
    if (.not.associated(plist)) call write_fail('test_vector_valid failed test 1')
    deallocate(plist)
    call parameter_list_from_json_string('{"array":[1.0,2.0]}', plist, errmsg)
    if (.not.associated(plist)) call write_fail('test_vector_valid failed test 2')
    deallocate(plist)
    call parameter_list_from_json_string('{"array":[true,false]}', plist, errmsg)
    if (.not.associated(plist)) call write_fail('test_vector_valid failed test 3')
    deallocate(plist)
    call parameter_list_from_json_string('{"array":["boy","girl"]}', plist, errmsg)
    if (.not.associated(plist)) call write_fail('test_vector_valid failed test 4')
    deallocate(plist)
  end subroutine

  !! This is meant to test the MY_SAME_TYPE_AS function which replaced earlier
  !! non-portable/non-standard use of the SAME_TYPE_AS intrinsic function.
  !! Here we are processing invalid vectors (for a parameter list) which mix
  !! different JSON types.

  subroutine test_vector_invalid
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg
    call parameter_list_from_json_string('{"array":[1,2.0]}', plist, errmsg)
    if (associated(plist)) call write_fail('test_vector_invalid failed test 1')
    if (allocated(errmsg)) then
      if (index(errmsg, 'expecting an integer value') == 0) call write_fail('expected a mixed-array diagnostic')
    else
      call write_fail('missing mixed-array diagnostic')
    end if
    call parameter_list_from_json_string('{"array":[1,true]}', plist, errmsg)
    if (associated(plist)) call write_fail('test_vector_invalid failed test 2')
    call parameter_list_from_json_string('{"array":[1,"girl"]}', plist, errmsg)
    if (associated(plist)) call write_fail('test_vector_invalid failed test 3')
    call parameter_list_from_json_string('{"array":[1.0,false]}', plist, errmsg)
    if (associated(plist)) call write_fail('test_vector_invalid failed test 4')
    call parameter_list_from_json_string('{"array":[1.0,"boy"]}', plist, errmsg)
    if (associated(plist)) call write_fail('test_vector_invalid failed test 5')
    call parameter_list_from_json_string('{"array":[true,"boy"]}', plist, errmsg)
    if (associated(plist)) call write_fail('test_vector_invalid failed test 6')
  end subroutine

  !! This tests the construction of string-valued arrays, which trips bugs in
  !! some compilers.

  subroutine test_string_array
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg, array(:)
    integer :: stat
    call parameter_list_from_json_string('{"array":["foo","bar"]}', plist, errmsg)
    if (.not.associated(plist)) then
      call write_fail('test_string_array failed test 1')
      return
    end if
    call plist%get('array', array, stat=stat, errmsg=errmsg)
    if (stat /= 0) call write_fail('test_string_array failed test 2: ' // errmsg)
    if (size(array) /= 2) call write_fail('test_string_array failed test3')
    if (array(1) /= 'foo') call write_fail('test_string_array failed test4: "' // array(1) // '"')
    if (array(2) /= 'bar') call write_fail('test_string_array failed test5: "' // array(2) // '"')
    deallocate(plist)
  end subroutine

  subroutine test_integer_range
    use, intrinsic :: iso_fortran_env, only: int32, int64
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg
    integer, allocatable :: values(:)
    integer :: n

    if (kind(0) /= int32) return
    call parameter_list_from_json_string('{"n":2147483647,"a":[-2147483648,0]}', plist, errmsg)
    if (.not.associated(plist)) error stop errmsg
    call plist%get('n', n)
    call plist%get('a', values)
    if (n /= huge(0) .or. values(1) /= -2147483648_int64) call write_fail('integer boundary changed')
    deallocate(plist)

    call check_overflow('{"n":2147483648}')
    call check_overflow('{"a":[0,-2147483649]}')
    call check_overflow('{"a":[[0,2147483648]]}')
  end subroutine

  subroutine check_overflow(text)
    character(*), intent(in) :: text
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg

    call parameter_list_from_json_string(text, plist, errmsg)
    if (associated(plist)) then
      call write_fail('accepted out-of-range integer in ' // text)
      deallocate(plist)
    else if (.not.allocated(errmsg)) then
      call write_fail('missing integer range diagnostic')
    else if (index(errmsg, 'default integer range') == 0) then
      call write_fail('unexpected integer range diagnostic: ' // errmsg)
    end if
  end subroutine

  subroutine test_empty_strings
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg, json

    call parameter_list_from_json_string('{"s":"","v":[""],"m":[[""]]}', plist, errmsg)
    if (.not.associated(plist)) error stop errmsg
    json = serialize(plist, .true.)
    if (index(json, '"s":""') == 0 .or. index(json, '"v":[""]') == 0 .or. &
        index(json, '"m":[[""]]') == 0) call write_fail('empty string changed')
    deallocate(plist)
  end subroutine

  subroutine test_best_effort_output
    use, intrinsic :: iso_fortran_env, only: int16, real32, real64
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan, ieee_positive_inf, ieee_negative_inf
    type model
      integer :: id
    end type
    type(parameter_list) :: plist
    type(parameter_list), pointer :: nested, copy
    character(:), allocatable :: json, errmsg
    real(real32) :: nan
    real(real64) :: inf, neg_inf

    nan = ieee_value(0.0_real32, ieee_quiet_nan)
    inf = ieee_value(0.0_real64, ieee_positive_inf)
    neg_inf = ieee_value(0.0_real64, ieee_negative_inf)
    call plist%set('model', model(1))
    call plist%set('short', 7_int16)
    call plist%set('matrix', reshape([(1.0,2.0), (3.0,4.0)], [1,2]))
    nested => plist%sublist('data')
    call nested%set('single', nan)
    call nested%set('values', [neg_inf, 1.5_real64, inf])
    call nested%set('valid', 42)

    json = serialize(plist, .true., 'f3.1')
    if (index(json, '"model":null') == 0) call write_fail('expected null for derived type')
    if (index(json, '"short":null') == 0) call write_fail('expected null for unsupported integer kind')
    if (index(json, '"matrix":[[null],[null]]') == 0) call write_fail('lost unsupported matrix shape')
    if (index(json, '"single":null') == 0) call write_fail('expected null for NaN')
    if (index(json, '"values":[null,1.5,null]') == 0) call write_fail('unexpected output for infinities')
    if (index(json, '"valid":42') == 0) call write_fail('lost supported value')

    json = serialize(plist, .false.)
    if (index(json, '"model": null') == 0 .or. index(json, '"single": null') == 0) &
      call write_fail('expected null in pretty output')
    call parameter_list_from_json_string(json, copy, errmsg)
    if (associated(copy)) then
      call write_fail('accepted null on input')
      deallocate(copy)
    else if (.not.allocated(errmsg)) then
      call write_fail('missing null diagnostic')
    else if (index(errmsg, 'null values are not allowed') == 0) then
      call write_fail('unexpected null diagnostic: ' // errmsg)
    end if
  end subroutine

  subroutine test_round_trip(compact)
    use, intrinsic :: iso_fortran_env, only: real32, real64
    logical, intent(in) :: compact
    character(*), parameter :: key = 'a"' // achar(92) // achar(9)
    real(real64), parameter :: numbers(*) = [1.0e100_real64, -1.0e-110_real64, &
        1.2345678901234567_real64, huge(1.0_real64), tiny(1.0_real64)]
    type(parameter_list) :: original
    type(parameter_list), pointer :: copy
    character(:), allocatable :: text, value, strings(:), json, errmsg
    real(real64), allocatable :: result(:)
    real(real64) :: x
    integer :: i

    text = 'C:' // achar(92) // 'temp "quoted"' // char(195) // char(169)  ! UTF-8 e acute
    do i = 0, 31
      text = text // achar(i)
    end do
    call original%set(key, text)
    call original%set('strings', ['"', achar(92)])
    call original%set('numbers', numbers)
    call original%set('single', -1.125_real32)
    json = serialize(original, compact)
    call parameter_list_from_json_string(json, copy, errmsg)
    if (.not.associated(copy)) error stop errmsg
    call copy%get(key, value)
    if (value /= text) call write_fail('string did not round trip')
    call copy%get('strings', strings)
    if (any(strings /= ['"', achar(92)])) call write_fail('string array did not round trip')
    call copy%get('numbers', result)
    if (any(result /= numbers)) call write_fail('real64 array did not round trip')
    call copy%get('single', x)
    if (x /= -1.125_real64) call write_fail('real32 did not round trip')
    deallocate(copy)

    call original%set('single', 1.234_real32)
    if (index(serialize(original, compact, 'es12.2e3'), '1.23E+000') == 0) call write_fail('ignored real_fmt')
  end subroutine

  function serialize(plist, compact, real_fmt) result(json)
    type(parameter_list), intent(in) :: plist
    logical, intent(in) :: compact
    character(*), optional, intent(in) :: real_fmt
    character(:), allocatable :: json
    character(1024) :: line
    integer :: unit, ios

    open(newunit=unit, status='scratch', form='formatted')
    call parameter_list_to_json(plist, unit, real_fmt, compact)
    rewind(unit)
    json = ''
    do
      read(unit, '(a)', iostat=ios) line
      if (is_iostat_end(ios)) exit
      if (ios /= 0) error stop 'failed to read JSON output'
      if (len(json) > 0) json = json // new_line('a')
      json = json // trim(line)
    end do
    close(unit)
  end function

  subroutine write_fail(errmsg)
    use,intrinsic :: iso_fortran_env, only: error_unit
    character(*), intent(in) :: errmsg
    stat = 1
    write(error_unit,'(a)') errmsg
  end subroutine

end program test_parameter_list_json
