program parameter_list_example
  use parameter_list_type, only: parameter_list, parameter_list_iterator
  implicit none

  type point
    real :: x, y
  end type

  type(parameter_list) :: settings
  type(parameter_list), pointer :: picture
  type(parameter_list_iterator) :: iter
  integer :: page
  character(:), allocatable :: color, font
  class(*), allocatable :: origin

  ! A new list is empty. Set a page number and a palette index.
  call settings%set('page', 3)
  call settings%set('color', 5)

  ! Replace the index with a name. The type can change if the rank stays the same.
  call settings%set('color', 'blue')
  call settings%get('page', page)
  call settings%get('color', color)

  ! Since font is absent, get also adds it to the list.
  call settings%get('font', font, default='courier')
  print '(a,i0)', 'Page: ', page
  print '(a,a)', 'Color: ', color
  print '(a,a)', 'Font: ', font

  ! sublist creates the picture settings and returns a pointer into the list.
  picture => settings%sublist('picture')
  call picture%set('origin', point(1.0, 2.0))
  call picture%set('size', [4.0, 3.0])

  ! Use get_any for a derived type and select type to access its components.
  call picture%get_any('origin', origin)
  select type (origin)
  type is (point)
    print '(a,2(1x,f0.2))', 'Picture origin:', origin%x, origin%y
  class default
    error stop 'Expected a point for the picture origin'
  end select

  ! The iterator visits the sublist itself, not its individual parameters.
  print '(/,a)', 'Top-level parameters:'
  iter = parameter_list_iterator(settings)
  do while (.not.iter%at_end())
    print '(2x,a)', iter%name()
    call iter%next()
  end do
end program parameter_list_example
