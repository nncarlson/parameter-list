program json_input_example
  use iso_fortran_env, only: output_unit
  use parameter_list_type, only: parameter_list
  use parameter_list_json, only: parameter_list_from_json_stream, parameter_list_to_json
  implicit none

  type(parameter_list), pointer :: settings
  character(:), allocatable :: filename, errmsg
  character(512) :: iomsg
  integer :: length, unit, stat

  if (command_argument_count() /= 1) error stop 'Usage: json_input_example FILE'
  call get_command_argument(1, length=length)
  allocate(character(length) :: filename)
  call get_command_argument(1, filename, status=stat)
  if (stat /= 0) error stop 'Could not read the file name'

  ! The reader expects an unformatted stream of JSON text.
  open(newunit=unit, file=filename, status='old', action='read', &
       access='stream', form='unformatted', iostat=stat, iomsg=iomsg)
  if (stat /= 0) error stop trim(iomsg)
  call parameter_list_from_json_stream(unit, settings, errmsg)
  close(unit)
  if (.not.associated(settings)) error stop errmsg

  ! Write the entire list without knowing the names or types of its parameters.
  call parameter_list_to_json(settings, output_unit)

  ! The reader allocated the list. The caller owns it.
  deallocate(settings)
end program json_input_example
