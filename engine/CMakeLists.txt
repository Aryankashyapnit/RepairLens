cmake_minimum_required(VERSION 3.16)
project(repairlens_engine VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(repairlens_engine_lib
    src/diagnostic_engine.cpp
)
target_include_directories(repairlens_engine_lib
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)

add_executable(repairlens_engine
    src/main.cpp
)
target_link_libraries(repairlens_engine
    PRIVATE
        repairlens_engine_lib
)

enable_testing()
add_executable(engine_test
    tests/engine_test.cpp
)
target_link_libraries(engine_test
    PRIVATE
        repairlens_engine_lib
)
add_test(NAME engine_test COMMAND engine_test)
