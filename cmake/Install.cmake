include(CMakePackageConfigHelpers)

set_target_properties(parameter_list PROPERTIES
  VERSION "${PROJECT_VERSION}"
  SOVERSION "${PROJECT_VERSION_MAJOR}")

install(TARGETS parameter_list EXPORT ParameterListTargets
  ARCHIVE DESTINATION lib
  LIBRARY DESTINATION lib
  RUNTIME DESTINATION bin
  INCLUDES DESTINATION lib)
install(DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/mod/" DESTINATION lib
  FILES_MATCHING PATTERN "*.mod" PATTERN "*.MOD")
install(FILES LICENSE src/fyajl-LICENSE DESTINATION share/licenses/ParameterList)

set(config_dir lib/cmake/ParameterList)
install(EXPORT ParameterListTargets
  NAMESPACE ParameterList::
  DESTINATION "${config_dir}")

configure_package_config_file(
  "${CMAKE_CURRENT_LIST_DIR}/ParameterListConfig.cmake.in"
  "${CMAKE_CURRENT_BINARY_DIR}/ParameterListConfig.cmake"
  INSTALL_DESTINATION "${config_dir}")
write_basic_package_version_file(
  "${CMAKE_CURRENT_BINARY_DIR}/ParameterListConfigVersion.cmake"
  COMPATIBILITY SameMajorVersion)
install(FILES
  "${CMAKE_CURRENT_BINARY_DIR}/ParameterListConfig.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/ParameterListConfigVersion.cmake"
  DESTINATION "${config_dir}")
