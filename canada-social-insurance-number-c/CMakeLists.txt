# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(canada_social_insurance_number LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(canada_social_insurance_number STATIC src/canada_social_insurance_number.c)
target_include_directories(canada_social_insurance_number PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(canada_social_insurance_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_canada_social_insurance_number tests/test_canada_social_insurance_number.c)
  target_link_libraries(test_canada_social_insurance_number PRIVATE canada_social_insurance_number)
  if(NOT MSVC)
    target_compile_options(test_canada_social_insurance_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_canada_social_insurance_number COMMAND test_canada_social_insurance_number)
endif()
