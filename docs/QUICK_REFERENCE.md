# Oat++ 1.4.0 Quick Reference Cheat Sheet

Quick reference guide for common Oat++ 1.4.0 operations.

## Essential Includes

```cpp
// DTOs
#include "oatpp/Types.hpp"
#include "oatpp/macro/codegen.hpp"

// Components
#include "oatpp/macro/component.hpp"

// Environment
#include "oatpp/Environment.hpp"

// JSON
#include "oatpp/json/ObjectMapper.hpp"

// Web Server
#include "oatpp/web/server/HttpRouter.hpp"
#include "oatpp/web/server/HttpConnectionHandler.hpp"
#include "oatpp/network/tcp/server/ConnectionProvider.hpp"

// Controller
#include "oatpp/web/server/api/ApiController.hpp"

// Testing
#include "oatpp-test/UnitTest.hpp"
#include "oatpp-test/web/ClientServerTestRunner.hpp"
```

---

## Basic DTO

```cpp
#include "oatpp/Types.hpp"
#include "oatpp/macro/codegen.hpp"

#include OATPP_CODEGEN_BEGIN(DTO)

class MyDto : public oatpp::DTO {
  DTO_INIT(MyDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(Float64, price);
  DTO_FIELD(Boolean, active);
};

#include OATPP_CODEGEN_END(DTO)
```

---

## DTO with Collections

```cpp
class ProductDto : public oatpp::DTO {
  DTO_INIT(ProductDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(Vector<String>, tags);              // Array of strings
  DTO_FIELD(Fields<String>, metadata);          // Map of string->string
  DTO_FIELD(Vector<Object<ItemDto>>, items);    // Array of DTOs
};
```

---

## Nested DTOs

```cpp
class AddressDto : public oatpp::DTO {
  DTO_INIT(AddressDto, DTO)

  DTO_FIELD(String, street);
  DTO_FIELD(String, city);
};

class UserDto : public oatpp::DTO {
  DTO_INIT(UserDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(Object<AddressDto>, address);  // Nested DTO
};
```

---

## Custom JSON Field Names

```cpp
class PersonDto : public oatpp::DTO {
  DTO_INIT(PersonDto, DTO)

  DTO_FIELD(String, firstName, "first_name");    // Maps to "first_name" in JSON
  DTO_FIELD(String, lastName, "last_name");      // Maps to "last_name" in JSON
};
```

---

## Basic Component Setup

```cpp
#include "oatpp/json/ObjectMapper.hpp"
#include "oatpp/web/server/HttpConnectionHandler.hpp"
#include "oatpp/network/tcp/server/ConnectionProvider.hpp"
#include "oatpp/macro/component.hpp"

class AppComponent {
public:

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    return oatpp::network::tcp::server::ConnectionProvider::createShared(
      {"localhost", 8000, oatpp::network::Address::IP_4}
    );
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, httpRouter)([] {
    return oatpp::web::server::HttpRouter::createShared();
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ConnectionHandler>, serverConnectionHandler)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, router);
    return oatpp::web::server::HttpConnectionHandler::createShared(router);
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, apiObjectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};
```

---

## Injecting Components

```cpp
// In a function
void myFunction() {
  OATPP_COMPONENT(std::shared_ptr<MyService>, service);
  service->doWork();
}

// In a controller
class MyController : public oatpp::web::server::api::ApiController {
public:
  MyController(OATPP_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper))
    : oatpp::web::server::api::ApiController(objectMapper) {}
};
```

---

## Basic Controller

```cpp
#include "oatpp/web/server/api/ApiController.hpp"
#include "oatpp/macro/codegen.hpp"
#include "oatpp/macro/component.hpp"

#include OATPP_CODEGEN_BEGIN(ApiController)

class MyController : public oatpp::web::server::api::ApiController {
public:

  MyController(OATPP_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper))
    : oatpp::web::server::api::ApiController(objectMapper) {}

  ENDPOINT("GET", "/hello", hello) {
    auto dto = MessageDto::createShared();
    dto->statusCode = 200;
    dto->message = "Hello World!";
    return createDtoResponse(Status::CODE_200, dto);
  }

};

#include OATPP_CODEGEN_END(ApiController)
```

---

## Common Endpoint Patterns

```cpp
// GET with path parameter
ENDPOINT("GET", "/users/{id}", getUserById,
         PATH(Int32, id)) {
  // Use 'id' parameter
  return createDtoResponse(Status::CODE_200, userDto);
}

// GET with query parameters
ENDPOINT("GET", "/users", getUsers,
         QUERY(Int32, page, "page"),
         QUERY(Int32, limit, "limit")) {
  // Use 'page' and 'limit' parameters
  return createDtoResponse(Status::CODE_200, usersDto);
}

// POST with body
ENDPOINT("POST", "/users", createUser,
         BODY_DTO(Object<UserDto>, userDto)) {
  // Use 'userDto' parameter
  return createDtoResponse(Status::CODE_201, createdUser);
}

// PUT with path and body
ENDPOINT("PUT", "/users/{id}", updateUser,
         PATH(Int32, id),
         BODY_DTO(Object<UserDto>, userDto)) {
  // Use both 'id' and 'userDto'
  return createDtoResponse(Status::CODE_200, updatedUser);
}

// DELETE
ENDPOINT("DELETE", "/users/{id}", deleteUser,
         PATH(Int32, id)) {
  // Delete user
  return createResponse(Status::CODE_204, "");
}

// With headers
ENDPOINT("GET", "/protected", getProtected,
         HEADER(String, authorization, "Authorization")) {
  // Use 'authorization' header
  return createDtoResponse(Status::CODE_200, dto);
}
```

---

## Response Helpers

```cpp
// Return DTO
return createDtoResponse(Status::CODE_200, myDto);

// Return string
return createResponse(Status::CODE_200, "Plain text");

// Return with custom header
auto response = createDtoResponse(Status::CODE_200, myDto);
response->putHeader("X-Custom-Header", "value");
return response;

// Error responses
return createDtoResponse(Status::CODE_404, errorDto);
return createDtoResponse(Status::CODE_400, errorDto);
return createDtoResponse(Status::CODE_500, errorDto);
```

---

## Main Application Setup

```cpp
#include "AppComponent.hpp"
#include "controller/MyController.hpp"
#include "oatpp/network/Server.hpp"
#include "oatpp/Environment.hpp"

void run() {
  AppComponent components;

  OATPP_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, router);

  auto myController = std::make_shared<MyController>();
  router->addController(myController);

  OATPP_COMPONENT(std::shared_ptr<oatpp::network::ConnectionHandler>, connectionHandler);
  OATPP_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, connectionProvider);

  oatpp::network::Server server(connectionProvider, connectionHandler);

  OATPP_LOGi("MyApp", "Server running on port %s",
             connectionProvider->getProperty("port").getData());

  server.run();
}

int main() {
  oatpp::Environment::init();
  run();
  oatpp::Environment::destroy();
  return 0;
}
```

---

## Working with DTOs

```cpp
// Create
auto dto = UserDto::createShared();
dto->id = 1;
dto->name = "John Doe";

// Check for null
if (dto->email) {
  // Has value
} else {
  // Is null
}

// Serialize to JSON
auto mapper = std::make_shared<oatpp::json::ObjectMapper>();
auto json = mapper->writeToString(dto);

// Deserialize from JSON
auto dto = mapper->readFromString<oatpp::Object<UserDto>>(json);

// Access fields directly (no getValue() needed in 1.4.0)
int32_t id = dto->id;
std::string name = dto->name->std_str();
```

---

## Testing Setup

```cpp
// test/Tests.cpp
#include "MyTest.hpp"
#include "oatpp/Environment.hpp"
#include <iostream>

void runTests() {
  OATPP_RUN_TEST(MyTest);
}

int main() {
  oatpp::Environment::init();
  runTests();

  std::cout << "objectsCount = " << oatpp::Environment::getObjectsCount() << "\n";
  OATPP_ASSERT(oatpp::Environment::getObjectsCount() == 0);

  oatpp::Environment::destroy();
  return 0;
}
```

---

## Unit Test

```cpp
// test/MyTest.hpp
#include "oatpp-test/UnitTest.hpp"

class MyTest : public oatpp::test::UnitTest {
public:
  MyTest() : UnitTest("TEST[MyTest]") {}
  void onRun() override;
};

// test/MyTest.cpp
void MyTest::onRun() {
  OATPP_ASSERT(2 + 2 == 4);
  OATPP_LOGi("TEST", "Test passed");
}
```

---

## Controller Test

```cpp
void MyControllerTest::onRun() {
  TestComponent component;
  oatpp::test::web::ClientServerTestRunner runner;
  runner.addController(std::make_shared<MyController>());

  runner.run([this, &runner] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, clientConnectionProvider);
    OATPP_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper);

    auto requestExecutor = oatpp::web::client::HttpRequestExecutor::createShared(clientConnectionProvider);
    auto client = MyApiTestClient::createShared(requestExecutor, objectMapper);

    auto response = client->getHello();
    OATPP_ASSERT(response->getStatusCode() == 200);

    auto dto = response->readBodyToDto<oatpp::Object<MessageDto>>(objectMapper.get());
    OATPP_ASSERT(dto);
    OATPP_ASSERT(dto->statusCode == 200);

  }, std::chrono::minutes(10));
}
```

---

## Test API Client

```cpp
#include "oatpp/web/client/ApiClient.hpp"
#include "oatpp/macro/codegen.hpp"

#include OATPP_CODEGEN_BEGIN(ApiClient)

class MyApiTestClient : public oatpp::web::client::ApiClient {

  API_CLIENT_INIT(MyApiTestClient)

  API_CALL("GET", "/hello", getHello)
  API_CALL("GET", "/users/{id}", getUserById, PATH(Int32, id))
  API_CALL("POST", "/users", createUser, BODY_DTO(Object<UserDto>, userDto))

};

#include OATPP_CODEGEN_END(ApiClient)
```

---

## Logging

```cpp
// Info
OATPP_LOGi("TAG", "Info message");
OATPP_LOGi("TAG", "User id: %d", userId);

// Debug
OATPP_LOGd("TAG", "Debug message");

// Warning
OATPP_LOGw("TAG", "Warning message");

// Error
OATPP_LOGe("TAG", "Error message");
```

---

## CMake Setup

```cmake
cmake_minimum_required(VERSION 3.10)
project(my_project)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(oatpp 1.4.0 REQUIRED)

add_executable(my_app src/App.cpp)

target_link_libraries(my_app PUBLIC oatpp::oatpp)

target_include_directories(my_app PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src)

# Tests
option(BUILD_TESTS "Build tests" ON)

if(BUILD_TESTS)
    find_library(OATPP_TEST_LIB NAMES oatpp-test PATHS /usr/local/lib/oatpp-1.4.0)
    if(OATPP_TEST_LIB)
        enable_testing()
        add_executable(my_tests test/Tests.cpp)
        target_link_libraries(my_tests PRIVATE oatpp::oatpp PRIVATE ${OATPP_TEST_LIB})
        target_include_directories(my_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/test)
        add_test(NAME my_tests COMMAND my_tests)
    endif()
endif()
```

---

## Common Status Codes

```cpp
Status::CODE_200  // OK
Status::CODE_201  // Created
Status::CODE_204  // No Content
Status::CODE_400  // Bad Request
Status::CODE_401  // Unauthorized
Status::CODE_403  // Forbidden
Status::CODE_404  // Not Found
Status::CODE_500  // Internal Server Error
```

---

## Available DTO Types

```cpp
// Integers
Int8, UInt8, Int16, UInt16, Int32, UInt32, Int64, UInt64

// Floating point
Float32, Float64

// Others
Boolean, String

// Collections
Vector<T>          // Dynamic array
List<T>            // Linked list
UnorderedSet<T>    // Set
Fields<T>          // Ordered map (String key)
UnorderedFields<T> // Unordered map (String key)

// Nested
Object<MyDto>      // Nested DTO
```

---

## Migration from Pre-1.4.0

| Old | New (1.4.0) |
|-----|-------------|
| `oatpp/base/Environment.hpp` | `oatpp/Environment.hpp` |
| `oatpp::base::Environment::init()` | `oatpp::Environment::init()` |
| `oatpp/parser/json/mapping/ObjectMapper.hpp` | `oatpp/json/ObjectMapper.hpp` |
| `ObjectMapper::createShared()` | `std::make_shared<ObjectMapper>()` |
| `oatpp/core/macro/codegen.hpp` | `oatpp/macro/codegen.hpp` |
| `class MyDto : public oatpp::Object` | `class MyDto : public oatpp::DTO` |
| `DTO_INIT(MyDto, Object)` | `DTO_INIT(MyDto, DTO)` |
| `dto->field->getValue()` | `dto->field` (direct access) |
| `#include "oatpp/data/type/Object.hpp"` | `#include "oatpp/Types.hpp"` |

---

## Build & Run Commands

```bash
# Build
cd build
cmake ..
make

# Run application
./my_app

# Run tests
./my_tests

# Run tests with CTest
ctest --output-on-failure

# Clean and rebuild
rm -rf build && mkdir build && cd build && cmake .. && make
```

---

## Troubleshooting Quick Fixes

**Error:** `expected class-name before '{' token`
**Fix:** Change `oatpp::Object` to `oatpp::DTO` and include `oatpp/Types.hpp`

**Error:** `'createShared' is not a member of 'oatpp::json::ObjectMapper'`
**Fix:** Use `std::make_shared<oatpp::json::ObjectMapper>()`

**Error:** `'oatpp::base::Environment' has not been declared`
**Fix:** Change to `oatpp::Environment` and include `oatpp/Environment.hpp`

**Error:** `'Int32' does not name a type`
**Fix:** Include `oatpp/Types.hpp` and use types without `oatpp::` prefix in codegen blocks

**Error:** `getValue()` not found
**Fix:** Access primitive values directly without `getValue()` in 1.4.0

---

## Project Structure

```
my_project/
├── CMakeLists.txt
├── src/
│   ├── App.cpp
│   ├── AppComponent.hpp
│   ├── controller/
│   │   ├── MyController.hpp
│   │   └── UserController.hpp
│   ├── dto/
│   │   ├── DTOs.hpp
│   │   └── UserDto.hpp
│   └── service/
│       └── UserService.hpp
├── test/
│   ├── Tests.cpp
│   ├── MyControllerTest.hpp
│   ├── MyControllerTest.cpp
│   └── app/
│       ├── TestComponent.hpp
│       └── MyApiTestClient.hpp
└── build/
```

---

## Version Information

- Oat++ Version: 1.4.0
- Document Version: 1.0
- Last Updated: 2025-10-28
