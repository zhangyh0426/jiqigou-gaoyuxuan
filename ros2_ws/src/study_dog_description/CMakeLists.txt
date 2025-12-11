cmake_minimum_required(VERSION 3.8)
project(study_dog_description)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# find dependencies
find_package(ament_cmake REQUIRED)

install(
  DIRECTORY config launch meshes urdf textures
  DESTINATION share/${PROJECT_NAME}
)

install(
  FILES description/study_dog_complete.rviz
  DESTINATION share/${PROJECT_NAME}/description
)

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  ament_lint_auto_find_test_dependencies()
endif()

ament_package()
