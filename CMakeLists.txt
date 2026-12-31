cmake_minimum_required(VERSION 3.21)

file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/VERSION" PARAMETER_LIST_VERSION LIMIT_COUNT 1)
project(ParameterList VERSION "${PARAMETER_LIST_VERSION}" LANGUAGES Fortran)
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/VERSION")

if(PROJECT_IS_TOP_LEVEL)
  option(BUILD_SHARED_LIBS "Build shared libraries" ON)
endif()

# LFortran needs separate compilation to export INTENT(OUT) reset helpers
# from shared libraries, including fetched fYAJL.
add_compile_options(
  "$<$<COMPILE_LANG_AND_ID:Fortran,LFortran>:--std=f23;--no-implicit-typing;--no-implicit-arg-casting>"
  "$<$<COMPILE_LANG_AND_ID:Fortran,LFortran>:--separate-compilation>"
)
add_link_options("$<$<LINK_LANG_AND_ID:Fortran,LFortran>:--separate-compilation>")

option(PARAMETER_LIST_ENABLE_INSTALL "Enable ParameterList installation rules" ${PROJECT_IS_TOP_LEVEL})
include(cmake/FetchFYAJL.cmake)

# Retain Petaca's compiler workarounds for parameter_list_type.
add_compile_definitions(
  $<$<Fortran_COMPILER_ID:Intel,IntelLLVM>:INTEL_BUG20231205>
  "$<$<Fortran_COMPILER_ID:GNU>:GNU_PR114827;GNU_PR129871>"
  "$<$<Fortran_COMPILER_ID:NAG>:NAG_BUG20231204;NAG_BUG20261225>")

add_library(parameter_list
  src/parameter_list_type.F90
  src/parameter_list_json.F90)
add_library(ParameterList::parameter_list ALIAS parameter_list)
# The parent may supply a target that is not in an export set.
# ParameterListConfig.cmake adds the installed dependency instead.
target_link_libraries(parameter_list PUBLIC "$<BUILD_INTERFACE:fYAJL::fyajl>")

set_target_properties(parameter_list PROPERTIES
  Fortran_MODULE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/mod")
target_include_directories(parameter_list PUBLIC
  "$<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}/mod>")

# Allow static archives to be linked into shared libraries.
if(NOT BUILD_SHARED_LIBS AND NOT DEFINED CMAKE_POSITION_INDEPENDENT_CODE)
  set_property(TARGET parameter_list PROPERTY POSITION_INDEPENDENT_CODE ON)
endif()

if(NOT PROJECT_IS_TOP_LEVEL)
  option(PARAMETER_LIST_BUILD_TESTING "Build parameter-list tests" OFF)
endif()

if(PROJECT_IS_TOP_LEVEL OR PARAMETER_LIST_BUILD_TESTING)
  enable_testing()
  add_subdirectory(test)
endif()

if(PROJECT_IS_TOP_LEVEL)
  add_subdirectory(example)
  option(BUILD_HTML "Build HTML documentation (requires Sphinx)" OFF)
  if(BUILD_HTML)
    find_program(SPHINX_EXECUTABLE NAMES sphinx-build REQUIRED)
    add_subdirectory(doc/sphinx)
  endif()
endif()

if(PARAMETER_LIST_ENABLE_INSTALL)
  include(cmake/Install.cmake)
endif()
