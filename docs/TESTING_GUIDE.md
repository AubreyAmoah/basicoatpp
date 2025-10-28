# Oat++ 1.4.0 Testing Guide

A comprehensive guide to testing Oat++ applications in version 1.4.0.

## Table of Contents
1. [Testing Setup](#testing-setup)
2. [Unit Testing](#unit-testing)
3. [Integration Testing](#integration-testing)
4. [Testing Controllers](#testing-controllers)
5. [Testing with Mock Components](#testing-with-mock-components)
6. [Testing DTOs](#testing-dtos)
7. [Common Testing Patterns](#common-testing-patterns)
8. [CMake Test Configuration](#cmake-test-configuration)

---

## Testing Setup

### Required Dependencies

```cmake
# CMakeLists.txt
cmake_minimum_required(VERSION 3.10)
project(my_project)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(oatpp 1.4.0 REQUIRED)

# Find oatpp-test library
find_library(OATPP_TEST_LIB NAMES oatpp-test PATHS /usr/local/lib/oatpp-1.4.0)

if(OATPP_TEST_LIB)
    enable_testing()

    add_executable(my_tests
        test/Tests.cpp
        test/MyTest.cpp
    )

    target_link_libraries(my_tests
        PRIVATE oatpp::oatpp
        PRIVATE ${OATPP_TEST_LIB}
    )

    target_include_directories(my_tests
        PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src
        PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/test
    )

    add_test(NAME my_tests COMMAND my_tests)
endif()
```

### Basic Test Structure

```cpp
// test/Tests.cpp
#include "MyTest.hpp"
#include "oatpp/Environment.hpp"
#include <iostream>

void runTests() {
  OATPP_RUN_TEST(MyTest);
  // Add more tests here
}

int main() {
  oatpp::Environment::init();

  runTests();

  // Print object count to detect memory leaks
  std::cout << "\nEnvironment:\n";
  std::cout << "objectsCount = " << oatpp::Environment::getObjectsCount() << "\n";
  std::cout << "objectsCreated = " << oatpp::Environment::getObjectsCreated() << "\n\n";

  OATPP_ASSERT(oatpp::Environment::getObjectsCount() == 0);

  oatpp::Environment::destroy();

  return 0;
}
```

---

## Unit Testing

### Creating a Unit Test

```cpp
// test/MyTest.hpp
#ifndef MyTest_hpp
#define MyTest_hpp

#include "oatpp-test/UnitTest.hpp"

class MyTest : public oatpp::test::UnitTest {
public:
  MyTest() : UnitTest("TEST[MyTest]") {}
  void onRun() override;
};

#endif
```

```cpp
// test/MyTest.cpp
#include "MyTest.hpp"

void MyTest::onRun() {

  // Test 1: Basic assertion
  {
    int result = 2 + 2;
    OATPP_ASSERT(result == 4);
  }

  // Test 2: String comparison
  {
    std::string name = "oatpp";
    OATPP_ASSERT(name == "oatpp");
  }

  // Test 3: Pointer check
  {
    auto ptr = std::make_shared<int>(42);
    OATPP_ASSERT(ptr != nullptr);
    OATPP_ASSERT(*ptr == 42);
  }

}
```

### Available Assertions

```cpp
void MyTest::onRun() {

  // Basic assertion
  OATPP_ASSERT(condition);

  // Assertion with message
  OATPP_ASSERT(condition && "Error message");

  // Log info
  OATPP_LOGi(TAG, "Info message");

  // Log debug
  OATPP_LOGd(TAG, "Debug: value=%d", value);

  // Log warning
  OATPP_LOGw(TAG, "Warning message");

  // Log error
  OATPP_LOGe(TAG, "Error message");

}
```

---

## Integration Testing

### Testing with Virtual Network

Virtual networks allow you to test HTTP communication without actual network sockets.

```cpp
// test/app/TestComponent.hpp
#ifndef TestComponent_hpp
#define TestComponent_hpp

#include "oatpp/web/server/HttpConnectionHandler.hpp"
#include "oatpp/network/virtual_/client/ConnectionProvider.hpp"
#include "oatpp/network/virtual_/server/ConnectionProvider.hpp"
#include "oatpp/network/virtual_/Interface.hpp"
#include "oatpp/json/ObjectMapper.hpp"
#include "oatpp/macro/component.hpp"

class TestComponent {
public:

  /**
   * Create oatpp virtual network interface for test networking
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, virtualInterface)([] {
    return oatpp::network::virtual_::Interface::obtainShared("virtualhost");
  }());

  /**
   * Create server ConnectionProvider
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, interface);
    return oatpp::network::virtual_::server::ConnectionProvider::createShared(interface);
  }());

  /**
   * Create client ConnectionProvider
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, clientConnectionProvider)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, interface);
    return oatpp::network::virtual_::client::ConnectionProvider::createShared(interface);
  }());

  /**
   * Create Router component
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, httpRouter)([] {
    return oatpp::web::server::HttpRouter::createShared();
  }());

  /**
   * Create ConnectionHandler component
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ConnectionHandler>, serverConnectionHandler)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, router);
    return oatpp::web::server::HttpConnectionHandler::createShared(router);
  }());

  /**
   * Create ObjectMapper component
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, apiObjectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};

#endif
```

---

## Testing Controllers

### API Test Client

```cpp
// test/app/MyApiTestClient.hpp
#ifndef MyApiTestClient_hpp
#define MyApiTestClient_hpp

#include "oatpp/web/client/ApiClient.hpp"
#include "oatpp/macro/codegen.hpp"

#include OATPP_CODEGEN_BEGIN(ApiClient)

class MyApiTestClient : public oatpp::web::client::ApiClient {

  API_CLIENT_INIT(MyApiTestClient)

  API_CALL("GET", "/", getRoot)
  API_CALL("GET", "/users", getUsers)
  API_CALL("GET", "/users/{id}", getUserById, PATH(Int32, id))
  API_CALL("POST", "/users", createUser, BODY_DTO(Object<UserDto>, userDto))
  API_CALL("PUT", "/users/{id}", updateUser, PATH(Int32, id), BODY_DTO(Object<UserDto>, userDto))
  API_CALL("DELETE", "/users/{id}", deleteUser, PATH(Int32, id))

};

#include OATPP_CODEGEN_END(ApiClient)

#endif
```

### Controller Test Example

```cpp
// test/MyControllerTest.cpp
#include "MyControllerTest.hpp"
#include "controller/MyController.hpp"
#include "app/MyApiTestClient.hpp"
#include "app/TestComponent.hpp"
#include "oatpp/web/client/HttpRequestExecutor.hpp"
#include "oatpp-test/web/ClientServerTestRunner.hpp"

void MyControllerTest::onRun() {

  // Register test components
  TestComponent component;

  // Create client-server test runner
  oatpp::test::web::ClientServerTestRunner runner;

  // Add MyController endpoints to the router
  runner.addController(std::make_shared<MyController>());

  // Run test
  runner.run([this, &runner] {

    // Get dependencies from test components
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, clientConnectionProvider);
    OATPP_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper);

    // Create HTTP request executor
    auto requestExecutor = oatpp::web::client::HttpRequestExecutor::createShared(clientConnectionProvider);

    // Create test API client
    auto client = MyApiTestClient::createShared(requestExecutor, objectMapper);

    // ===== Test GET / =====
    {
      auto response = client->getRoot();
      OATPP_ASSERT(response->getStatusCode() == 200);

      auto dto = response->readBodyToDto<oatpp::Object<MessageDto>>(objectMapper.get());
      OATPP_ASSERT(dto);
      OATPP_ASSERT(dto->statusCode == 200);
      OATPP_ASSERT(dto->message == "Hello World!");
    }

    // ===== Test GET /users =====
    {
      auto response = client->getUsers();
      OATPP_ASSERT(response->getStatusCode() == 200);

      auto users = response->readBodyToDto<oatpp::Vector<oatpp::Object<UserDto>>>(objectMapper.get());
      OATPP_ASSERT(users);
      OATPP_ASSERT(users->size() > 0);
    }

    // ===== Test POST /users =====
    {
      auto newUser = UserDto::createShared();
      newUser->name = "Test User";
      newUser->email = "test@example.com";

      auto response = client->createUser(newUser);
      OATPP_ASSERT(response->getStatusCode() == 201);

      auto createdUser = response->readBodyToDto<oatpp::Object<UserDto>>(objectMapper.get());
      OATPP_ASSERT(createdUser);
      OATPP_ASSERT(createdUser->id != nullptr);
      OATPP_ASSERT(createdUser->name == "Test User");
    }

  }, std::chrono::minutes(10)); // Test timeout

  // Wait for server threads to finish
  std::this_thread::sleep_for(std::chrono::seconds(1));

}
```

---

## Testing with Mock Components

### Mock Service

```cpp
// test/mocks/MockUserService.hpp
class MockUserService : public UserService {
private:
  std::vector<User> m_mockUsers;

public:

  MockUserService() {
    // Pre-populate with test data
    m_mockUsers.push_back({1, "Alice", "alice@test.com"});
    m_mockUsers.push_back({2, "Bob", "bob@test.com"});
  }

  std::vector<User> getAllUsers() override {
    return m_mockUsers;
  }

  std::optional<User> getUserById(int id) override {
    for (const auto& user : m_mockUsers) {
      if (user.id == id) {
        return user;
      }
    }
    return std::nullopt;
  }

  User createUser(const User& user) override {
    User newUser = user;
    newUser.id = m_mockUsers.size() + 1;
    m_mockUsers.push_back(newUser);
    return newUser;
  }

};
```

### Using Mock Components

```cpp
// test/app/TestComponentWithMocks.hpp
class TestComponentWithMocks {
public:

  // Use mock service instead of real one
  OATPP_CREATE_COMPONENT(std::shared_ptr<UserService>, userService)([] {
    return std::make_shared<MockUserService>();
  }());

  // Other components remain the same
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};
```

---

## Testing DTOs

### DTO Serialization Test

```cpp
void DTOTest::onRun() {

  auto mapper = std::make_shared<oatpp::json::ObjectMapper>();

  // Test serialization
  {
    auto dto = UserDto::createShared();
    dto->id = 1;
    dto->name = "John Doe";
    dto->email = "john@example.com";

    auto json = mapper->writeToString(dto);

    OATPP_ASSERT(json);
    OATPP_ASSERT(json->find("\"id\":1") != std::string::npos);
    OATPP_ASSERT(json->find("\"name\":\"John Doe\"") != std::string::npos);
    OATPP_ASSERT(json->find("\"email\":\"john@example.com\"") != std::string::npos);
  }

  // Test deserialization
  {
    oatpp::String json = R"({"id":2,"name":"Jane Doe","email":"jane@example.com"})";

    auto dto = mapper->readFromString<oatpp::Object<UserDto>>(json);

    OATPP_ASSERT(dto);
    OATPP_ASSERT(dto->id == 2);
    OATPP_ASSERT(dto->name == "Jane Doe");
    OATPP_ASSERT(dto->email == "jane@example.com");
  }

  // Test null fields
  {
    auto dto = UserDto::createShared();
    dto->id = 3;
    dto->name = "Bob";
    // email is null

    auto json = mapper->writeToString(dto);

    OATPP_ASSERT(json);
    // Null fields should not appear in JSON (by default)
    OATPP_ASSERT(json->find("email") == std::string::npos);
  }

}
```

### Nested DTO Test

```cpp
void NestedDTOTest::onRun() {

  auto mapper = std::make_shared<oatpp::json::ObjectMapper>();

  // Test nested DTO
  {
    auto address = AddressDto::createShared();
    address->street = "123 Main St";
    address->city = "Springfield";

    auto user = UserDto::createShared();
    user->id = 1;
    user->name = "John Doe";
    user->address = address;

    auto json = mapper->writeToString(user);

    OATPP_ASSERT(json);
    OATPP_ASSERT(json->find("\"address\"") != std::string::npos);
    OATPP_ASSERT(json->find("\"street\":\"123 Main St\"") != std::string::npos);
  }

}
```

---

## Common Testing Patterns

### Testing Error Responses

```cpp
void ErrorHandlingTest::onRun() {

  TestComponent component;
  oatpp::test::web::ClientServerTestRunner runner;
  runner.addController(std::make_shared<MyController>());

  runner.run([this, &runner] {

    OATPP_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, clientConnectionProvider);
    OATPP_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper);

    auto requestExecutor = oatpp::web::client::HttpRequestExecutor::createShared(clientConnectionProvider);
    auto client = MyApiTestClient::createShared(requestExecutor, objectMapper);

    // Test 404 Not Found
    {
      auto response = client->getUserById(99999);
      OATPP_ASSERT(response->getStatusCode() == 404);

      auto error = response->readBodyToDto<oatpp::Object<ErrorDto>>(objectMapper.get());
      OATPP_ASSERT(error);
      OATPP_ASSERT(error->message == "User not found");
    }

    // Test 400 Bad Request
    {
      auto invalidUser = UserDto::createShared();
      // Missing required fields

      auto response = client->createUser(invalidUser);
      OATPP_ASSERT(response->getStatusCode() == 400);
    }

  }, std::chrono::minutes(10));

}
```

### Testing Authentication

```cpp
void AuthTest::onRun() {

  TestComponent component;
  oatpp::test::web::ClientServerTestRunner runner;
  runner.addController(std::make_shared<MyController>());

  runner.run([this, &runner] {

    OATPP_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, clientConnectionProvider);
    OATPP_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper);

    auto requestExecutor = oatpp::web::client::HttpRequestExecutor::createShared(clientConnectionProvider);
    auto client = MyApiTestClient::createShared(requestExecutor, objectMapper);

    // Test login
    {
      auto loginDto = LoginDto::createShared();
      loginDto->username = "testuser";
      loginDto->password = "password123";

      auto response = client->login(loginDto);
      OATPP_ASSERT(response->getStatusCode() == 200);

      auto authResponse = response->readBodyToDto<oatpp::Object<AuthResponseDto>>(objectMapper.get());
      OATPP_ASSERT(authResponse);
      OATPP_ASSERT(authResponse->token != nullptr);

      // Use token for authenticated request
      auto protectedResponse = client->getProtectedResource(authResponse->token);
      OATPP_ASSERT(protectedResponse->getStatusCode() == 200);
    }

    // Test unauthorized access
    {
      auto response = client->getProtectedResource("");
      OATPP_ASSERT(response->getStatusCode() == 401);
    }

  }, std::chrono::minutes(10));

}
```

### Testing with Database

```cpp
void DatabaseTest::onRun() {

  // Use test database
  auto testDb = std::make_shared<DatabaseClient>("localhost", 5432, "test_db");

  // Setup test data
  testDb->execute("DELETE FROM users");
  testDb->execute("INSERT INTO users (name, email) VALUES ('Test User', 'test@example.com')");

  // Test queries
  {
    auto users = testDb->query("SELECT * FROM users");
    OATPP_ASSERT(users.size() == 1);
    OATPP_ASSERT(users[0].name == "Test User");
  }

  // Cleanup
  testDb->execute("DELETE FROM users");

}
```

---

## CMake Test Configuration

### Complete CMakeLists.txt Example

```cmake
cmake_minimum_required(VERSION 3.10)
project(my_oatpp_project)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find Oat++
find_package(oatpp 1.4.0 REQUIRED)

# Main application
add_executable(my_app
    src/App.cpp
)

target_link_libraries(my_app
    PUBLIC oatpp::oatpp
)

target_include_directories(my_app
    PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# Tests
option(BUILD_TESTS "Build tests" ON)

if(BUILD_TESTS)
    # Find oatpp-test library
    find_library(OATPP_TEST_LIB NAMES oatpp-test PATHS /usr/local/lib/oatpp-1.4.0)

    if(OATPP_TEST_LIB)
        enable_testing()

        # Test executable
        add_executable(my_tests
            test/Tests.cpp
            test/MyControllerTest.cpp
            test/DTOTest.cpp
        )

        target_link_libraries(my_tests
            PRIVATE oatpp::oatpp
            PRIVATE ${OATPP_TEST_LIB}
        )

        target_include_directories(my_tests
            PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src
            PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/test
        )

        # Register test with CTest
        add_test(NAME my_tests COMMAND my_tests)

        message(STATUS "Tests enabled - using oatpp-test at ${OATPP_TEST_LIB}")
    else()
        message(WARNING "oatpp-test library not found, tests disabled")
    endif()
endif()
```

### Running Tests

```bash
# Configure and build
cd build
cmake ..
make

# Run tests directly
./my_tests

# Run tests with CTest
ctest --output-on-failure

# Run tests with verbose output
ctest -V

# Run specific test
ctest -R MyControllerTest
```

---

## Best Practices

### 1. Organize Tests by Feature

```
test/
  ├── Tests.cpp                  # Main test runner
  ├── controller/
  │   ├── UserControllerTest.hpp
  │   └── UserControllerTest.cpp
  ├── service/
  │   ├── UserServiceTest.hpp
  │   └── UserServiceTest.cpp
  ├── dto/
  │   ├── DTOTest.hpp
  │   └── DTOTest.cpp
  └── app/
      ├── TestComponent.hpp
      └── MyApiTestClient.hpp
```

### 2. Use Descriptive Test Names

```cpp
// Good
void UserControllerTest::testGetUserByIdReturns200() { }
void UserControllerTest::testGetUserByIdWithInvalidIdReturns404() { }

// Less clear
void UserControllerTest::test1() { }
void UserControllerTest::test2() { }
```

### 3. Test One Thing Per Test

```cpp
// Good - focused test
void testUserCreation() {
  auto user = createUser("John", "john@example.com");
  OATPP_ASSERT(user.name == "John");
}

// Bad - testing multiple things
void testEverything() {
  auto user = createUser("John", "john@example.com");
  OATPP_ASSERT(user.name == "John");
  updateUser(user.id, "Jane");
  OATPP_ASSERT(getUser(user.id).name == "Jane");
  deleteUser(user.id);
  OATPP_ASSERT(getUser(user.id) == nullptr);
}
```

### 4. Clean Up Test Data

```cpp
void MyTest::onRun() {

  // Setup
  auto testData = createTestData();

  // Test
  auto result = performTest(testData);
  OATPP_ASSERT(result == expected);

  // Cleanup
  deleteTestData(testData);

}
```

### 5. Check for Memory Leaks

```cpp
int main() {
  oatpp::Environment::init();

  runTests();

  // This will fail if there are memory leaks
  std::cout << "Objects count: " << oatpp::Environment::getObjectsCount() << "\n";
  OATPP_ASSERT(oatpp::Environment::getObjectsCount() == 0);

  oatpp::Environment::destroy();
  return 0;
}
```

---

## Version Information

- Document Version: 1.0
- Oat++ Version: 1.4.0
- Last Updated: 2025-10-28
