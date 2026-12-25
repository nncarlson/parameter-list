foreach(example IN ITEMS parameter_list_example json_input_example picture_example)
  add_executable(${example} ${example}.F90)
  target_link_libraries(${example} PRIVATE parameter_list)
endforeach()

add_test(NAME parameter_list.example.construct COMMAND parameter_list_example)
add_test(NAME parameter_list.example.json COMMAND json_input_example "${CMAKE_CURRENT_SOURCE_DIR}/input.json")
add_test(NAME parameter_list.example.picture COMMAND picture_example
         WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}")
