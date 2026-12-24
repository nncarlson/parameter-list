program consumer
  use parameter_list_type, only: parameter_list
  use parameter_list_json, only: parameter_list_from_json_string
  implicit none

  type(parameter_list), pointer :: list
  character(:), allocatable :: message, value

  call parameter_list_from_json_string('{"color":"blue"}', list, message)
  if (.not.associated(list)) error stop message
  call list%get('color', value)
  if (value /= 'blue') error stop 'Unexpected parameter value'
  deallocate(list)
end program consumer
