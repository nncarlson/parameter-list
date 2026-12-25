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

program test_parameter_list_json_output

  use parameter_list_type
  use parameter_list_json
  use test_support
  implicit none

  call test_output
  call report_case('output / empty objects, scalars and matrix column order')
  call test_nested(.true.)
  call report_case('round trip / nested compact output')
  call test_nested(.false.)
  call report_case('round trip / nested pretty output')
  call test_empty_strings
  call report_case('round trip / empty strings')
  call test_best_effort_output
  call report_case('output / unsupported and nonfinite values')
  call test_round_trip(.false.)
  call report_case('round trip / pretty output')
  call test_round_trip(.true.)
  call report_case('round trip / compact output')

  call finish()

contains

  subroutine test_output
    use iso_fortran_env, only: int64
    type(parameter_list) :: p
    type(parameter_list), pointer :: child
    character(:), allocatable :: text

    if (serialize(p, .true.) /= '{}') call fail('Expected an empty JSON object')
    child => p%sublist('empty')
    call p%set('i', 4294967296_int64)
    call p%set('yes', .true.)
    call p%set('no', .false.)
    call p%set('m', reshape([1,2,3,4,5,6],[2,3]))
    text = serialize(p, .true.)
    if (index(text, '"empty":{}') == 0) call fail('Missing empty object')
    if (index(text, '"i":4294967296') == 0) call fail('Integer narrowed on output')
    if (index(text, '"yes":true') == 0 .or. index(text, '"no":false') == 0) call fail('Incorrect boolean output')
    if (index(text, '"m":[[1,2],[3,4],[5,6]]') == 0) call fail('Expected one inner array per column')
  end subroutine

  subroutine test_nested(compact)
    logical, intent(in) :: compact
    type(parameter_list) :: original, copy
    type(parameter_list), pointer :: child, leaf
    integer :: stat
    integer, allocatable :: matrix(:,:)
    logical :: flag
    character(:), allocatable :: json, errmsg, title

    call original%set('title', 'sample')
    child => original%sublist('settings')
    call child%set('enabled', .true.)
    leaf => child%sublist('data')
    call leaf%set('m', reshape([1,2,3,4,5,6],[2,3]))
    json = serialize(original, compact)
    if ((index(json, new_line('a')) == 0) .neqv. compact) call fail('Unexpected line breaks')
    call parameters_from_json_string(json, copy, stat, errmsg)
    if (stat /= 0) then
      call fail(errmsg)
      return
    end if
    call copy%get('title', title, stat)
    if (.not.check(stat == 0, 'Missing title')) return
    if (title /= 'sample') call fail('Incorrect title')
    if (.not.check(copy%is_sublist('settings'), 'Missing settings')) return
    child => copy%sublist('settings')
    call child%get('enabled', flag, stat)
    if (.not.check(stat == 0, 'Missing flag')) return
    if (.not.flag) call fail('Incorrect flag')
    if (.not.check(child%is_sublist('data'), 'Missing data')) return
    leaf => child%sublist('data')
    call leaf%get('m', matrix, stat)
    if (.not.check(stat == 0, 'Missing matrix')) return
    if (.not.check(all(shape(matrix) == [2,3]), 'Incorrect matrix shape')) return
    if (any(matrix /= reshape([1,2,3,4,5,6],[2,3]))) call fail('Incorrect matrix elements')
  end subroutine

  subroutine test_empty_strings
    type(parameter_list), pointer :: plist
    character(:), allocatable :: errmsg, json

    call parameter_list_from_json_string('{"s":"","v":[""],"m":[[""]]}', plist, errmsg)
    if (.not.associated(plist)) then
      call fail(errmsg)
      return
    end if
    json = serialize(plist, .true.)
    if (index(json, '"s":""') == 0 .or. index(json, '"v":[""]') == 0 .or. &
        index(json, '"m":[[""]]') == 0) call fail('empty string changed')
    deallocate(plist)
  end subroutine

  subroutine test_best_effort_output
    use, intrinsic :: iso_fortran_env, only: int16, real32, real64
    use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan, ieee_positive_inf, ieee_negative_inf
    type model
      integer :: id
    end type
    type(parameter_list) :: plist, copy
    integer :: stat
    character(:), allocatable :: errmsg
    type(parameter_list), pointer :: nested
    character(:), allocatable :: json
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
    if (index(json, '"model":null') == 0) call fail('expected null for derived type')
    if (index(json, '"short":null') == 0) call fail('expected null for unsupported integer kind')
    if (index(json, '"matrix":[[null],[null]]') == 0) call fail('lost unsupported matrix shape')
    if (index(json, '"single":null') == 0) call fail('expected null for NaN')
    if (index(json, '"values":[null,1.5,null]') == 0) call fail('unexpected output for infinities')
    if (index(json, '"valid":42') == 0) call fail('lost supported value')

    json = serialize(plist, .false.)
    if (index(json, '"model": null') == 0 .or. index(json, '"single": null') == 0) &
      call fail('expected null in pretty output')
    call parameters_from_json_string(json, copy, stat, errmsg)
    if (.not.check(stat /= 0, 'Reader accepted null output')) return
    if (.not.check(allocated(errmsg), 'Missing null diagnostic')) return
    if (index(errmsg, 'null values are not allowed') == 0) call fail('Unexpected diagnostic: ' // errmsg)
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
    if (.not.associated(copy)) then
      call fail(errmsg)
      return
    end if
    call copy%get(key, value)
    if (value /= text) call fail('string did not round trip')
    call copy%get('strings', strings)
    if (size(strings) /= 2) then
      call fail('Incorrect string array size')
    else if (any(strings /= ['"', achar(92)])) then
      call fail('String array did not round trip')
    end if
    call copy%get('numbers', result)
    if (size(result) /= size(numbers)) then
      call fail('Incorrect real64 array size')
    else if (any(result /= numbers)) then
      call fail('real64 array did not round trip')
    end if
    call copy%get('single', x)
    if (x /= -1.125_real64) call fail('real32 did not round trip')
    deallocate(copy)

    call original%set('single', 1.234_real32)
    if (index(serialize(original, compact, 'es12.2e3'), '1.23E+000') == 0) call fail('ignored real_fmt')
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

end program test_parameter_list_json_output
