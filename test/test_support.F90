module test_support
  use iso_fortran_env, only: output_unit
  implicit none
  private
  public :: check, fail, skip_case, report_case, finish

  integer :: passed = 0, failed = 0, skipped = 0
  logical :: case_skipped = .false.
  character(:), allocatable :: detail

contains

  logical function check(condition, message)
    logical, intent(in) :: condition
    character(*), intent(in) :: message

    check = condition
    if (.not.condition) call fail(message)
  end function

  subroutine fail(message)
    character(*), intent(in) :: message

    if (.not.allocated(detail)) detail = message
  end subroutine

  subroutine skip_case(reason)
    character(*), intent(in) :: reason

    if (allocated(detail)) return
    case_skipped = .true.
    detail = reason
  end subroutine

  subroutine report_case(name)
    character(*), intent(in) :: name

    if (case_skipped) then
      write(output_unit, '(2a)') 'SKIP  ', name
      skipped = skipped + 1
    else if (allocated(detail)) then
      write(output_unit, '(2a)') 'FAIL  ', name
      failed = failed + 1
    else
      write(output_unit, '(2a)') 'PASS  ', name
      passed = passed + 1
    end if
    if (allocated(detail)) then
      write(output_unit, '(2a)') '      ', detail
      deallocate(detail)
    end if
    case_skipped = .false.
  end subroutine

  subroutine finish()
    write(output_unit, '(i0,a,i0,a,i0,a)') passed, ' passed, ', failed, ' failed, ', skipped, ' skipped'
    flush(output_unit)
    if (failed /= 0) stop 1
  end subroutine

end module test_support
