cmake_minimum_required(VERSION 3.20)
project(studia_core LANGUAGES CXX)

add_library(studia_core STATIC src/studia_core.cpp)
target_include_directories(studia_core PUBLIC include)
target_compile_features(studia_core PUBLIC cxx_std_20)
set_target_properties(studia_core PROPERTIES POSITION_INDEPENDENT_CODE ON)

if(MSVC)
  target_compile_options(studia_core PRIVATE /W4 /permissive-)
else()
  target_compile_options(studia_core PRIVATE -Wall -Wextra -Wpedantic)
endif()
