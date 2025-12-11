cmake_minimum_required(VERSION 3.8)
project(gaoyuxuan_display)

find_package(ament_cmake REQUIRED)

install(DIRECTORY launch DESTINATION share/${PROJECT_NAME})

ament_package()
