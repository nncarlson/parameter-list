add_custom_target(parameter-list-doc ALL
  COMMAND "${SPHINX_EXECUTABLE}" -W -b html
          -d "${PROJECT_BINARY_DIR}/doctrees"
          "${CMAKE_CURRENT_SOURCE_DIR}" "${PROJECT_BINARY_DIR}/html"
  VERBATIM
)
