program picture_example
  use iso_fortran_env, only: real64
  use parameter_list_type, only: parameter_list
  use parameter_list_json, only: parameters_from_json_stream
  implicit none

  type(parameter_list) :: settings
  type(parameter_list), pointer :: picture
  character(:), allocatable :: errmsg
  character(512) :: iomsg
  integer :: unit, stat, page

  ! Read into an existing list. Run from the ParameterList source directory.
  open(newunit=unit, file='example/input.json', status='old', action='read', &
       access='stream', form='unformatted', iostat=stat, iomsg=iomsg)
  if (stat /= 0) error stop trim(iomsg)
  call parameters_from_json_stream(unit, settings, stat, errmsg)
  close(unit)
  if (stat /= 0) error stop errmsg

  call settings%get('page', page)
  print '(a,i0)', 'Page: ', page

  ! Check for a required sublist before calling sublist, which can create it.
  if (.not.settings%is_sublist('picture')) error stop 'Expected a picture object'
  picture => settings%sublist('picture')
  call place_picture(picture)

contains

  subroutine place_picture(options)
    type(parameter_list), intent(inout) :: options
    real(real64), allocatable :: origin(:), extent(:)
    real(real64) :: scale

    ! JSON arrays of real numbers become real(real64) arrays.
    call options%get('origin', origin)
    call options%get('size', extent)
    if (size(origin) /= 2 .or. size(extent) /= 2) error stop 'Expected two coordinates and two dimensions'

    ! get inserts the default into this sublist, hence intent(inout).
    call options%get('scale', scale, default=1.0_real64)
    print '(a,2(1x,f0.2))', 'Lower left:', origin
    print '(a,2(1x,f0.2))', 'Upper right:', origin + scale * extent
  end subroutine place_picture

end program picture_example
