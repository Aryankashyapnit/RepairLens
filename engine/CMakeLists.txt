cmake_minimum_required(VERSION 3.16)
project(repairlens_engine VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(repairlens_engine_lib
    src/safety_classifier.cpp
    src/knowledge_base.cpp
    src/json_protocol.cpp
    src/diagnostic_engine.cpp
)
target_include_directories(repairlens_engine_lib
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)
if(MSVC)
    target_compile_options(repairlens_engine_lib PRIVATE /W4)
else()
    target_compile_options(repairlens_engine_lib PRIVATE -Wall -Wextra -Wpedantic)
endif()

add_executable(repairlens_engine
    src/main.cpp
)
target_link_libraries(repairlens_engine
    PRIVATE
        repairlens_engine_lib
)
if(MINGW)
    target_link_options(repairlens_engine PRIVATE -static -static-libgcc -static-libstdc++)
endif()

enable_testing()
add_executable(engine_test
    tests/engine_test.cpp
)
target_link_libraries(engine_test
    PRIVATE
        repairlens_engine_lib
)
target_compile_definitions(engine_test
    PRIVATE
        REPAIRLENS_KB_PATH="${CMAKE_CURRENT_SOURCE_DIR}/knowledge_base/repairlens_faults.json"
)
add_test(NAME engine_test COMMAND engine_test)
