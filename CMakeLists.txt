cmake_minimum_required(VERSION 3.18)
project(ParameterList LANGUAGES Fortran)

add_library(parameter_list
  src/fyajl_parser_type.F90
  src/parameter_list_type.F90
  src/parameter_list_json.F90)
target_include_directories(parameter_list PUBLIC "${CMAKE_CURRENT_BINARY_DIR}")

target_compile_options(parameter_list PUBLIC
  $<$<COMPILE_LANG_AND_ID:Fortran,Intel,IntelLLVM>:-standard-semantics>)

# Retain Petaca's compiler workarounds for parameter_list_type.
target_compile_definitions(parameter_list PRIVATE
  $<$<Fortran_COMPILER_ID:Intel,IntelLLVM>:INTEL_BUG20231205>
  "$<$<Fortran_COMPILER_ID:GNU>:GNU_PR93762;GNU_PR114827>"
  "$<$<Fortran_COMPILER_ID:NAG>:NAG_BUG20231204;NAG_BUG20231206>")

if(CMAKE_SOURCE_DIR STREQUAL PROJECT_SOURCE_DIR)
  include(CTest)
  if(BUILD_TESTING)
    add_subdirectory(test)
  endif()
  add_subdirectory(examples)
endif()
