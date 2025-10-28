# Oat++ 1.4.0 Migration Guide

This guide documents the key changes and best practices for working with Oat++ 1.4.0, based on real-world migration experience.

## Table of Contents
1. [Key Changes from Previous Versions](#key-changes-from-previous-versions)
2. [Include Path Changes](#include-path-changes)
3. [Namespace Changes](#namespace-changes)
4. [API Changes](#api-changes)
5. [Common Migration Issues](#common-migration-issues)
6. [Best Practices](#best-practices)

---

## Key Changes from Previous Versions

### 1. Environment Class Location
**Old (< 1.4.0):**
```cpp
#include "oatpp/base/Environment.hpp"

oatpp::base::Environment::init();
oatpp::base::Environment::destroy();
```

**New (1.4.0):**
```cpp
#include "oatpp/Environment.hpp"

oatpp::Environment::init();
oatpp::Environment::destroy();
```

### 2. JSON ObjectMapper
**Old (< 1.4.0):**
```cpp
#include "oatpp/parser/json/mapping/ObjectMapper.hpp"

auto mapper = oatpp::parser::json::mapping::ObjectMapper::createShared();
```

**New (1.4.0):**
```cpp
#include "oatpp/json/ObjectMapper.hpp"

auto mapper = std::make_shared<oatpp::json::ObjectMapper>();
```

### 3. DTO Base Class and Types
**Old (< 1.4.0):**
```cpp
#include "oatpp/data/type/Object.hpp"
#include "oatpp/data/type/Primitive.hpp"

class MyDto : public oatpp::Object {
  DTO_INIT(MyDto, Object)

  DTO_FIELD(oatpp::Int32, id);
  DTO_FIELD(oatpp::String, name);
};
```

**New (1.4.0 - Recommended):**
```cpp
#include "oatpp/Types.hpp"
#include "oatpp/macro/codegen.hpp"

#include OATPP_CODEGEN_BEGIN(DTO)

class MyDto : public oatpp::DTO {
  DTO_INIT(MyDto, DTO)

  DTO_FIELD(Int32, id);      // No namespace prefix needed
  DTO_FIELD(String, name);   // No namespace prefix needed
};

#include OATPP_CODEGEN_END(DTO)
```

### 4. Macro Include Paths
**Old (< 1.4.0):**
```cpp
#include "oatpp/core/macro/codegen.hpp"
#include "oatpp/core/macro/component.hpp"
```

**New (1.4.0):**
```cpp
#include "oatpp/macro/codegen.hpp"
#include "oatpp/macro/component.hpp"
```

### 5. Primitive Type Access
**Old (< 1.4.0):**
```cpp
// In tests or when accessing values
OATPP_ASSERT(dto->statusCode->getValue() == 200);
```

**New (1.4.0):**
```cpp
// Direct access without getValue()
OATPP_ASSERT(dto->statusCode == 200);
```

---

## Include Path Changes

### Complete Include Path Reference

| Purpose | Old Path | New Path (1.4.0) |
|---------|----------|------------------|
| Environment | `oatpp/base/Environment.hpp` | `oatpp/Environment.hpp` |
| JSON Mapper | `oatpp/parser/json/mapping/ObjectMapper.hpp` | `oatpp/json/ObjectMapper.hpp` |
| Codegen Macros | `oatpp/core/macro/codegen.hpp` | `oatpp/macro/codegen.hpp` |
| Component Macros | `oatpp/core/macro/component.hpp` | `oatpp/macro/component.hpp` |
| All Types | `oatpp/data/type/Object.hpp` + `oatpp/data/type/Primitive.hpp` | `oatpp/Types.hpp` (convenience header) |

---

## Namespace Changes

### Environment Namespace
```cpp
// Old
oatpp::base::Environment::init();
oatpp::base::Environment::getObjectsCount();

// New
oatpp::Environment::init();
oatpp::Environment::getObjectsCount();
```

### JSON Mapper Namespace
```cpp
// Old
oatpp::parser::json::mapping::ObjectMapper

// New
oatpp::json::ObjectMapper
```

---

## API Changes

### 1. ObjectMapper Creation
The `createShared()` static factory method is no longer available for `ObjectMapper`. Use standard C++ smart pointer creation:

```cpp
// Old
auto mapper = oatpp::json::ObjectMapper::createShared();

// New
auto mapper = std::make_shared<oatpp::json::ObjectMapper>();
```

### 2. DTO Type Definitions
Inside codegen blocks, type names don't need namespace qualification:

```cpp
#include OATPP_CODEGEN_BEGIN(DTO)

class MyDto : public oatpp::DTO {
  DTO_INIT(MyDto, DTO)

  // These types are automatically available in the codegen scope
  DTO_FIELD(Int8, field1);
  DTO_FIELD(Int16, field2);
  DTO_FIELD(Int32, field3);
  DTO_FIELD(Int64, field4);
  DTO_FIELD(Float32, field5);
  DTO_FIELD(Float64, field6);
  DTO_FIELD(String, field7);
  DTO_FIELD(Boolean, field8);
};

#include OATPP_CODEGEN_END(DTO)
```

### 3. Available Types in oatpp 1.4.0

When using `#include "oatpp/Types.hpp"`, these types are available:

| Type | Description | Example Value |
|------|-------------|---------------|
| `Int8` | 8-bit signed integer | -128 to 127 |
| `UInt8` | 8-bit unsigned integer | 0 to 255 |
| `Int16` | 16-bit signed integer | -32,768 to 32,767 |
| `UInt16` | 16-bit unsigned integer | 0 to 65,535 |
| `Int32` | 32-bit signed integer | -2,147,483,648 to 2,147,483,647 |
| `UInt32` | 32-bit unsigned integer | 0 to 4,294,967,295 |
| `Int64` | 64-bit signed integer | Large integers |
| `UInt64` | 64-bit unsigned integer | Large positive integers |
| `Float32` | 32-bit float | Single precision decimal |
| `Float64` | 64-bit float (double) | Double precision decimal |
| `Boolean` | Boolean value | true/false |
| `String` | String value | Text data |
| `DTO` | Base class for DTOs | Data transfer objects |
| `Object<T>` | Wrapper for DTO objects | `Object<MyDto>` |
| `Vector<T>` | Dynamic array | `Vector<Int32>` |
| `List<T>` | Linked list | `List<String>` |
| `UnorderedSet<T>` | Unordered set | `UnorderedSet<String>` |
| `Fields<T>` | Key-value pairs | `Fields<Int32>` |
| `UnorderedFields<T>` | Unordered map | `UnorderedFields<String>` |

---

## Common Migration Issues

### Issue 1: DTO Inheritance Error
```
error: expected class-name before '{' token
class MessageDto : public oatpp::Object {
```

**Solution:** Change base class to `oatpp::DTO` and include `oatpp/Types.hpp`:
```cpp
#include "oatpp/Types.hpp"

class MessageDto : public oatpp::DTO {
  DTO_INIT(MessageDto, DTO)
  // ...
};
```

### Issue 2: Type Not Found Errors
```
error: 'Int32' does not name a type
error: 'String' does not name a type
```

**Solution:** Either use the convenience header or don't add namespace prefixes in codegen blocks:
```cpp
// Option 1: Use convenience header
#include "oatpp/Types.hpp"
#include OATPP_CODEGEN_BEGIN(DTO)

class MyDto : public oatpp::DTO {
  DTO_INIT(MyDto, DTO)
  DTO_FIELD(Int32, id);      // Works!
  DTO_FIELD(String, name);   // Works!
};

#include OATPP_CODEGEN_END(DTO)
```

### Issue 3: ObjectMapper createShared Error
```
error: 'createShared' is not a member of 'oatpp::json::ObjectMapper'
```

**Solution:** Use `std::make_shared` instead:
```cpp
// Old
return oatpp::json::ObjectMapper::createShared();

// New
return std::make_shared<oatpp::json::ObjectMapper>();
```

### Issue 4: Environment Namespace Error
```
error: 'oatpp::base::Environment' has not been declared
```

**Solution:** Update include and remove `base::` from namespace:
```cpp
#include "oatpp/Environment.hpp"

oatpp::Environment::init();
oatpp::Environment::destroy();
```

### Issue 5: getValue() Method Not Found
```
error: request for member 'getValue' in '...', which is of non-class type 'int'
```

**Solution:** Access primitive values directly without `getValue()`:
```cpp
// Old
OATPP_ASSERT(dto->statusCode->getValue() == 200);

// New
OATPP_ASSERT(dto->statusCode == 200);
```

---

## Best Practices

### 1. Use the Types.hpp Convenience Header
For most projects, simply include `oatpp/Types.hpp` to get all type definitions:

```cpp
#include "oatpp/Types.hpp"
#include "oatpp/macro/codegen.hpp"
```

### 2. Proper DTO File Structure
```cpp
#ifndef MyDTOs_hpp
#define MyDTOs_hpp

#include "oatpp/Types.hpp"
#include "oatpp/macro/codegen.hpp"

#include OATPP_CODEGEN_BEGIN(DTO)

class MyDto : public oatpp::DTO {
  DTO_INIT(MyDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(String, description, "desc");  // Custom JSON field name
};

#include OATPP_CODEGEN_END(DTO)

#endif
```

### 3. Proper Component Setup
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

### 4. Proper Main Function Setup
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

### 5. Working with Nullable Fields
```cpp
class UserDto : public oatpp::DTO {
  DTO_INIT(UserDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(String, email);  // Can be null
};

// Checking for null
if (user->email) {
  // email has a value
  OATPP_LOGd("User", "Email: %s", user->email->c_str());
} else {
  // email is null
  OATPP_LOGd("User", "No email provided");
}

// Setting to null
user->email = nullptr;
```

### 6. Working with Collections
```cpp
class ProductDto : public oatpp::DTO {
  DTO_INIT(ProductDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(Vector<String>, tags);
  DTO_FIELD(Fields<String>, metadata);
};

// Creating a product with collections
auto product = ProductDto::createShared();
product->id = 1;
product->name = "Widget";
product->tags = {"electronic", "gadget", "new"};
product->metadata = {{"color", "blue"}, {"size", "medium"}};
```

---

## Testing with Oat++ 1.4.0

### Test Setup
```cpp
#include "oatpp-test/UnitTest.hpp"
#include "oatpp/Environment.hpp"

int main() {
  oatpp::Environment::init();

  runTests();

  std::cout << "objectsCount = " << oatpp::Environment::getObjectsCount() << "\n";
  OATPP_ASSERT(oatpp::Environment::getObjectsCount() == 0);

  oatpp::Environment::destroy();

  return 0;
}
```

### Test Component (Virtual Network)
```cpp
#include "oatpp/network/virtual_/client/ConnectionProvider.hpp"
#include "oatpp/network/virtual_/server/ConnectionProvider.hpp"
#include "oatpp/network/virtual_/Interface.hpp"
#include "oatpp/json/ObjectMapper.hpp"
#include "oatpp/macro/component.hpp"

class TestComponent {
public:

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, virtualInterface)([] {
    return oatpp::network::virtual_::Interface::obtainShared("virtualhost");
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, interface);
    return oatpp::network::virtual_::server::ConnectionProvider::createShared(interface);
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, clientConnectionProvider)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, interface);
    return oatpp::network::virtual_::client::ConnectionProvider::createShared(interface);
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, apiObjectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};
```

---

## CMake Configuration for Oat++ 1.4.0

```cmake
cmake_minimum_required(VERSION 3.10)
project(my_oatpp_project)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find Oat++ 1.4
find_package(oatpp 1.4.0 REQUIRED)

# Main executable
add_executable(my_app
    src/App.cpp
)

target_link_libraries(my_app
    PUBLIC oatpp::oatpp
)

target_include_directories(my_app
    PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# Tests (optional)
option(BUILD_TESTS "Build tests" ON)

if(BUILD_TESTS)
    find_library(OATPP_TEST_LIB NAMES oatpp-test PATHS /usr/local/lib/oatpp-1.4.0)

    if(OATPP_TEST_LIB)
        enable_testing()

        add_executable(my_app_tests
            test/Tests.cpp
            test/MyTest.cpp
        )

        target_link_libraries(my_app_tests
            PRIVATE oatpp::oatpp
            PRIVATE ${OATPP_TEST_LIB}
        )

        target_include_directories(my_app_tests
            PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src
            PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/test
        )

        add_test(NAME my_app_tests COMMAND my_app_tests)
    endif()
endif()
```

---

## Quick Migration Checklist

When migrating to Oat++ 1.4.0, check these items:

- [ ] Update `oatpp/base/Environment.hpp` → `oatpp/Environment.hpp`
- [ ] Update `oatpp::base::Environment` → `oatpp::Environment`
- [ ] Update `oatpp/parser/json/mapping/ObjectMapper.hpp` → `oatpp/json/ObjectMapper.hpp`
- [ ] Update `ObjectMapper::createShared()` → `std::make_shared<ObjectMapper>()`
- [ ] Update `oatpp/core/macro/*` → `oatpp/macro/*`
- [ ] Update DTO base class: `oatpp::Object` → `oatpp::DTO`
- [ ] Update DTO_INIT parent: `Object` → `DTO`
- [ ] Include `oatpp/Types.hpp` for all type definitions
- [ ] Remove `getValue()` calls on primitive types
- [ ] Update CMakeLists.txt for oatpp 1.4.0
- [ ] Test all endpoints and functionality

---

## Additional Resources

- Official Oat++ Documentation: https://oatpp.io/docs/
- Oat++ GitHub: https://github.com/oatpp/oatpp
- Oat++ Examples: https://github.com/oatpp/example-crud

## Version Information

- Document Version: 1.0
- Oat++ Version: 1.4.0
- Last Updated: 2025-10-28
