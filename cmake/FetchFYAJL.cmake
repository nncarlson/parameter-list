set(PARAMETER_LIST_FYAJL_PROVIDER AUTO CACHE STRING "How to obtain fYAJL")
set_property(CACHE PARAMETER_LIST_FYAJL_PROVIDER PROPERTY STRINGS AUTO SYSTEM FETCH)

if(NOT PARAMETER_LIST_FYAJL_PROVIDER MATCHES "^(AUTO|SYSTEM|FETCH)$")
  message(FATAL_ERROR "PARAMETER_LIST_FYAJL_PROVIDER must be AUTO, SYSTEM or FETCH")
endif()

if(TARGET fYAJL::fyajl)
  message(STATUS "Parameter List: using parent-provided fYAJL::fyajl")
  return()
endif()

if(PARAMETER_LIST_FYAJL_PROVIDER STREQUAL "SYSTEM")
  find_package(fYAJL 2.0 CONFIG REQUIRED)
elseif(PARAMETER_LIST_FYAJL_PROVIDER STREQUAL "AUTO")
  find_package(fYAJL 2.0 CONFIG QUIET)
endif()

if(PARAMETER_LIST_FYAJL_PROVIDER STREQUAL "SYSTEM" AND NOT TARGET fYAJL::fyajl)
  message(FATAL_ERROR "SYSTEM requires an installed fYAJL::fyajl target")
endif()

if(TARGET fYAJL::fyajl)
  message(STATUS "Parameter List: using installed fYAJL ${fYAJL_VERSION} from ${fYAJL_DIR}")
  return()
endif()

include(FetchContent)
if(POLICY CMP0135)
  cmake_policy(SET CMP0135 NEW)
endif()
FetchContent_Declare(fyajl
  URL https://github.com/nncarlson/fyajl/releases/download/v2.1.1/fyajl-2.1.1.tar.gz
  URL_HASH SHA256=fe0277c03722ef3f6898a18ab2c51e4309d07fd8adc2a840a15be5dcaaf57bc1)

# Include fetched fYAJL in the same installation as ParameterList.
set(FYAJL_ENABLE_INSTALL "${PARAMETER_LIST_ENABLE_INSTALL}")
FetchContent_MakeAvailable(fyajl)
message(STATUS "Parameter List: building fYAJL from ${fyajl_SOURCE_DIR}")
