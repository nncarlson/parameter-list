program consumer
  use parameter_list_type, only: parameter_list
  use parameter_list_json, only: parameter_list_from_json_string
  implicit none

  type(parameter_list), pointer :: list
  character(:), allocatable :: message, value
  integer, allocatable :: cells(:)

  call parameter_list_from_json_string('{"color":"blue","cells":[4,8]}', list, message)
  if (.not.associated(list)) error stop message
  call list%get('color', value)
  if (value /= 'blue') error stop 'Unexpected parameter value'
  call list%get('cells', cells)
  if (size(cells) /= 2) error stop 'Unexpected vector size'
  if (any(cells /= [4,8])) error stop 'Unexpected vector values'
  deallocate(list)
end program consumer
