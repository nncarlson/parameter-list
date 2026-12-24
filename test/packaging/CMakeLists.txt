cmake_minimum_required(VERSION 3.21)
project(ParameterListConsumer LANGUAGES Fortran)

find_package(ParameterList CONFIG REQUIRED)
add_executable(consumer consumer.f90)
target_link_libraries(consumer PRIVATE ParameterList::parameter_list)

enable_testing()
add_test(NAME parameter_list.installed COMMAND consumer)
