cmake_minimum_required(VERSION 3.10)
project(base_service)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find Oat++ 1.4
find_package(oatpp 1.4.0 REQUIRED)

# Add your executable (only .cpp files that exist)
add_executable(base_service
    src/App.cpp
)

# Link Oat++
target_link_libraries(base_service
    PUBLIC oatpp::oatpp
)

# Include headers
target_include_directories(base_service
    PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# Optional: show version in build output
message(STATUS "Building with Oat++ version: ${oatpp_VERSION}")

## Build Tests
option(BUILD_TESTS "Build tests" ON)

if(BUILD_TESTS)
    # Try to find oatpp-test
    find_library(OATPP_TEST_LIB NAMES oatpp-test PATHS /usr/local/lib/oatpp-1.4.0)

    if(OATPP_TEST_LIB)
        enable_testing()

        add_executable(base_service_tests
            test/Tests.cpp
            test/MyControllerTest.cpp
        )

        target_link_libraries(base_service_tests
            PRIVATE oatpp::oatpp
            PRIVATE ${OATPP_TEST_LIB}
        )

        target_include_directories(base_service_tests
            PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src
            PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/test
        )

        add_test(NAME base_service_tests COMMAND base_service_tests)

        message(STATUS "Tests enabled - using oatpp-test library at ${OATPP_TEST_LIB}")
    else()
        message(WARNING "oatpp-test library not found, tests disabled")
    endif()
endif()
