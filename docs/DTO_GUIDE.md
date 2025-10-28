# Oat++ 1.4.0 DTO Complete Guide

A comprehensive guide to working with Data Transfer Objects (DTOs) in Oat++ 1.4.0.

## Table of Contents
1. [What are DTOs?](#what-are-dtos)
2. [Basic DTO Setup](#basic-dto-setup)
3. [Field Types](#field-types)
4. [Nested DTOs](#nested-dtos)
5. [Collections](#collections)
6. [Optional Fields](#optional-fields)
7. [Field Metadata](#field-metadata)
8. [Validation](#validation)
9. [Complete Examples](#complete-examples)

---

## What are DTOs?

DTOs (Data Transfer Objects) in Oat++ are special classes designed to:
- Serialize/deserialize JSON automatically
- Provide type safety for API requests/responses
- Enable automatic API documentation (with Swagger module)
- Support validation and constraints

---

## Basic DTO Setup

### Minimal DTO Example

```cpp
#ifndef DTOs_hpp
#define DTOs_hpp

#include "oatpp/Types.hpp"
#include "oatpp/macro/codegen.hpp"

#include OATPP_CODEGEN_BEGIN(DTO)

class MessageDto : public oatpp::DTO {

  DTO_INIT(MessageDto, DTO)

  DTO_FIELD(Int32, statusCode);
  DTO_FIELD(String, message);

};

#include OATPP_CODEGEN_END(DTO)

#endif
```

### Using the DTO

```cpp
// Create a DTO instance
auto dto = MessageDto::createShared();
dto->statusCode = 200;
dto->message = "Hello World!";

// Serialize to JSON
auto mapper = std::make_shared<oatpp::json::ObjectMapper>();
auto json = mapper->writeToString(dto);
// Output: {"statusCode":200,"message":"Hello World!"}

// Deserialize from JSON
auto parsed = mapper->readFromString<oatpp::Object<MessageDto>>(json);
OATPP_ASSERT(parsed->statusCode == 200);
```

---

## Field Types

### Primitive Types

```cpp
class PrimitiveDto : public oatpp::DTO {
  DTO_INIT(PrimitiveDto, DTO)

  DTO_FIELD(Int8, int8Field);       // 8-bit signed integer
  DTO_FIELD(UInt8, uint8Field);     // 8-bit unsigned integer
  DTO_FIELD(Int16, int16Field);     // 16-bit signed integer
  DTO_FIELD(UInt16, uint16Field);   // 16-bit unsigned integer
  DTO_FIELD(Int32, int32Field);     // 32-bit signed integer
  DTO_FIELD(UInt32, uint32Field);   // 32-bit unsigned integer
  DTO_FIELD(Int64, int64Field);     // 64-bit signed integer
  DTO_FIELD(UInt64, uint64Field);   // 64-bit unsigned integer
  DTO_FIELD(Float32, floatField);   // 32-bit float
  DTO_FIELD(Float64, doubleField);  // 64-bit float (double)
  DTO_FIELD(Boolean, boolField);    // Boolean
  DTO_FIELD(String, stringField);   // String
};

// Usage
auto dto = PrimitiveDto::createShared();
dto->int32Field = 42;
dto->floatField = 3.14f;
dto->boolField = true;
dto->stringField = "Hello";
```

### String Operations

```cpp
auto dto = MessageDto::createShared();
dto->message = "Hello World";

// Get C++ string
std::string str = dto->message->std_str();

// Get C-style string
const char* cstr = dto->message->c_str();

// String comparison
if (dto->message == "Hello World") {
  // Match!
}

// String concatenation
dto->message = oatpp::String("Hello ") + oatpp::String("World");
```

---

## Nested DTOs

### Simple Nesting

```cpp
class AddressDto : public oatpp::DTO {
  DTO_INIT(AddressDto, DTO)

  DTO_FIELD(String, street);
  DTO_FIELD(String, city);
  DTO_FIELD(String, zipCode);
};

class UserDto : public oatpp::DTO {
  DTO_INIT(UserDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(Object<AddressDto>, address);  // Nested DTO
};

// Usage
auto user = UserDto::createShared();
user->id = 1;
user->name = "John Doe";

auto address = AddressDto::createShared();
address->street = "123 Main St";
address->city = "Springfield";
address->zipCode = "12345";

user->address = address;

// JSON output:
// {
//   "id": 1,
//   "name": "John Doe",
//   "address": {
//     "street": "123 Main St",
//     "city": "Springfield",
//     "zipCode": "12345"
//   }
// }
```

### Deep Nesting

```cpp
class CompanyDto : public oatpp::DTO {
  DTO_INIT(CompanyDto, DTO)

  DTO_FIELD(String, name);
  DTO_FIELD(Object<AddressDto>, headquarters);
};

class EmployeeDto : public oatpp::DTO {
  DTO_INIT(EmployeeDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(Object<CompanyDto>, company);
};
```

---

## Collections

### Vectors (Arrays)

```cpp
class ProductDto : public oatpp::DTO {
  DTO_INIT(ProductDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(Vector<String>, tags);
  DTO_FIELD(Vector<Int32>, relatedIds);
};

// Usage
auto product = ProductDto::createShared();
product->id = 1;
product->name = "Laptop";
product->tags = {"electronics", "computer", "portable"};
product->relatedIds = {10, 20, 30};

// JSON output:
// {
//   "id": 1,
//   "name": "Laptop",
//   "tags": ["electronics", "computer", "portable"],
//   "relatedIds": [10, 20, 30]
// }
```

### Vector of DTOs

```cpp
class OrderDto : public oatpp::DTO {
  DTO_INIT(OrderDto, DTO)

  DTO_FIELD(Int32, orderId);
  DTO_FIELD(Vector<Object<ProductDto>>, products);
};

// Usage
auto order = OrderDto::createShared();
order->orderId = 100;

auto product1 = ProductDto::createShared();
product1->id = 1;
product1->name = "Laptop";

auto product2 = ProductDto::createShared();
product2->id = 2;
product2->name = "Mouse";

order->products = {product1, product2};
```

### Lists

```cpp
class DataDto : public oatpp::DTO {
  DTO_INIT(DataDto, DTO)

  DTO_FIELD(List<String>, items);
};

// Usage
auto data = DataDto::createShared();
data->items = {"item1", "item2", "item3"};
```

### Maps (Fields/UnorderedFields)

```cpp
class ConfigDto : public oatpp::DTO {
  DTO_INIT(ConfigDto, DTO)

  DTO_FIELD(Fields<String>, metadata);         // Ordered map
  DTO_FIELD(UnorderedFields<Int32>, counters); // Unordered map
};

// Usage
auto config = ConfigDto::createShared();
config->metadata = {
  {"version", "1.0"},
  {"author", "John Doe"},
  {"license", "MIT"}
};

config->counters = {
  {"logins", 42},
  {"errors", 3},
  {"requests", 1000}
};

// JSON output:
// {
//   "metadata": {
//     "version": "1.0",
//     "author": "John Doe",
//     "license": "MIT"
//   },
//   "counters": {
//     "logins": 42,
//     "errors": 3,
//     "requests": 1000
//   }
// }
```

---

## Optional Fields

All DTO fields are nullable by default in Oat++ 1.4.0.

### Checking for Null

```cpp
class UserDto : public oatpp::DTO {
  DTO_INIT(UserDto, DTO)

  DTO_FIELD(Int32, id);
  DTO_FIELD(String, name);
  DTO_FIELD(String, email);      // Optional
  DTO_FIELD(String, phoneNumber); // Optional
};

// Usage
auto user = UserDto::createShared();
user->id = 1;
user->name = "John Doe";
// email and phoneNumber are null by default

// Check if field has a value
if (user->email) {
  OATPP_LOGd("User", "Email: %s", user->email->c_str());
} else {
  OATPP_LOGd("User", "No email provided");
}

// Set to null explicitly
user->email = nullptr;

// Provide a value
user->email = "john@example.com";
```

### Default Values

```cpp
class SettingsDto : public oatpp::DTO {
  DTO_INIT(SettingsDto, DTO)

  DTO_FIELD(Int32, timeout);
  DTO_FIELD(Boolean, debug);
};

// Setting defaults in code
auto settings = SettingsDto::createShared();
if (!settings->timeout) {
  settings->timeout = 30; // Default timeout
}
if (!settings->debug) {
  settings->debug = false; // Default debug flag
}
```

---

## Field Metadata

### Custom JSON Field Names

```cpp
class PersonDto : public oatpp::DTO {
  DTO_INIT(PersonDto, DTO)

  DTO_FIELD(String, firstName, "first_name");    // Maps to "first_name" in JSON
  DTO_FIELD(String, lastName, "last_name");      // Maps to "last_name" in JSON
  DTO_FIELD(Int32, age);                         // Maps to "age" in JSON
};

// JSON output:
// {
//   "first_name": "John",
//   "last_name": "Doe",
//   "age": 30
// }
```

### Field Information (for Swagger)

```cpp
class ProductDto : public oatpp::DTO {
  DTO_INIT(ProductDto, DTO)

  DTO_FIELD_INFO(id) {
    info->description = "Product unique identifier";
  }
  DTO_FIELD(Int32, id);

  DTO_FIELD_INFO(name) {
    info->description = "Product name";
    info->required = true;
  }
  DTO_FIELD(String, name);

  DTO_FIELD_INFO(price) {
    info->description = "Product price in USD";
  }
  DTO_FIELD(Float64, price);
};
```

---

## Validation

### Manual Validation

```cpp
class UserDto : public oatpp::DTO {
  DTO_INIT(UserDto, DTO)

  DTO_FIELD(String, email);
  DTO_FIELD(Int32, age);
};

// Validation function
bool validateUser(const oatpp::Object<UserDto>& user, std::string& error) {
  if (!user->email) {
    error = "Email is required";
    return false;
  }

  if (user->email->find('@') == std::string::npos) {
    error = "Invalid email format";
    return false;
  }

  if (user->age && user->age < 0) {
    error = "Age must be non-negative";
    return false;
  }

  if (user->age && user->age > 150) {
    error = "Age must be reasonable";
    return false;
  }

  return true;
}

// Usage
auto user = UserDto::createShared();
user->email = "john@example.com";
user->age = 25;

std::string error;
if (!validateUser(user, error)) {
  OATPP_LOGe("Validation", "Error: %s", error.c_str());
}
```

---

## Complete Examples

### REST API Response DTOs

```cpp
#include "oatpp/Types.hpp"
#include "oatpp/macro/codegen.hpp"

#include OATPP_CODEGEN_BEGIN(DTO)

// Generic response wrapper
template<typename T>
class ResponseDto : public oatpp::DTO {
  DTO_INIT(ResponseDto, DTO)

  DTO_FIELD(Boolean, success);
  DTO_FIELD(String, message);
  DTO_FIELD(T, data);
};

// Error response
class ErrorDto : public oatpp::DTO {
  DTO_INIT(ErrorDto, DTO)

  DTO_FIELD(Int32, code);
  DTO_FIELD(String, message);
  DTO_FIELD(String, details);
  DTO_FIELD(String, timestamp);
};

// Paginated response
template<typename T>
class PageDto : public oatpp::DTO {
  DTO_INIT(PageDto, DTO)

  DTO_FIELD(Vector<T>, items);
  DTO_FIELD(Int32, page);
  DTO_FIELD(Int32, pageSize);
  DTO_FIELD(Int32, totalPages);
  DTO_FIELD(Int64, totalItems);
};

#include OATPP_CODEGEN_END(DTO)
```

### E-commerce DTOs

```cpp
#include OATPP_CODEGEN_BEGIN(DTO)

class MoneyDto : public oatpp::DTO {
  DTO_INIT(MoneyDto, DTO)

  DTO_FIELD(Float64, amount);
  DTO_FIELD(String, currency);
};

class ProductDto : public oatpp::DTO {
  DTO_INIT(ProductDto, DTO)

  DTO_FIELD(String, id);
  DTO_FIELD(String, name);
  DTO_FIELD(String, description);
  DTO_FIELD(Object<MoneyDto>, price);
  DTO_FIELD(Int32, stock);
  DTO_FIELD(Vector<String>, images);
  DTO_FIELD(Fields<String>, specifications);
  DTO_FIELD(Vector<String>, categories);
};

class CartItemDto : public oatpp::DTO {
  DTO_INIT(CartItemDto, DTO)

  DTO_FIELD(Object<ProductDto>, product);
  DTO_FIELD(Int32, quantity);
  DTO_FIELD(Object<MoneyDto>, subtotal);
};

class CartDto : public oatpp::DTO {
  DTO_INIT(CartDto, DTO)

  DTO_FIELD(String, cartId);
  DTO_FIELD(Vector<Object<CartItemDto>>, items);
  DTO_FIELD(Object<MoneyDto>, total);
  DTO_FIELD(String, createdAt);
  DTO_FIELD(String, updatedAt);
};

class OrderDto : public oatpp::DTO {
  DTO_INIT(OrderDto, DTO)

  DTO_FIELD(String, orderId);
  DTO_FIELD(String, userId);
  DTO_FIELD(Vector<Object<CartItemDto>>, items);
  DTO_FIELD(Object<MoneyDto>, total);
  DTO_FIELD(String, status);
  DTO_FIELD(String, shippingAddress);
  DTO_FIELD(String, createdAt);
};

#include OATPP_CODEGEN_END(DTO)
```

### User Management DTOs

```cpp
#include OATPP_CODEGEN_BEGIN(DTO)

class LoginRequestDto : public oatpp::DTO {
  DTO_INIT(LoginRequestDto, DTO)

  DTO_FIELD(String, username);
  DTO_FIELD(String, password);
};

class LoginResponseDto : public oatpp::DTO {
  DTO_INIT(LoginResponseDto, DTO)

  DTO_FIELD(String, token);
  DTO_FIELD(String, refreshToken);
  DTO_FIELD(Int64, expiresIn);
  DTO_FIELD(String, tokenType);
};

class UserProfileDto : public oatpp::DTO {
  DTO_INIT(UserProfileDto, DTO)

  DTO_FIELD(String, userId);
  DTO_FIELD(String, username);
  DTO_FIELD(String, email);
  DTO_FIELD(String, displayName);
  DTO_FIELD(String, avatarUrl);
  DTO_FIELD(String, bio);
  DTO_FIELD(String, createdAt);
  DTO_FIELD(Vector<String>, roles);
  DTO_FIELD(Fields<String>, preferences);
};

class UpdateProfileDto : public oatpp::DTO {
  DTO_INIT(UpdateProfileDto, DTO)

  DTO_FIELD(String, displayName);
  DTO_FIELD(String, bio);
  DTO_FIELD(String, avatarUrl);
  DTO_FIELD(Fields<String>, preferences);
};

#include OATPP_CODEGEN_END(DTO)
```

---

## Best Practices

### 1. File Organization

```
src/
  dto/
    Common.hpp       // Generic DTOs (responses, errors, etc.)
    User.hpp         // User-related DTOs
    Product.hpp      // Product-related DTOs
    Order.hpp        // Order-related DTOs
```

### 2. Naming Conventions

- Use `Dto` suffix: `UserDto`, `ProductDto`
- Use descriptive names: `LoginRequestDto`, `LoginResponseDto`
- Group related DTOs in the same file

### 3. Reusability

```cpp
// Common error response
class ErrorDto : public oatpp::DTO {
  DTO_INIT(ErrorDto, DTO)

  DTO_FIELD(Int32, code);
  DTO_FIELD(String, message);
};

// Reuse in different contexts
class UserErrorResponseDto : public oatpp::DTO {
  DTO_INIT(UserErrorResponseDto, DTO)

  DTO_FIELD(Object<ErrorDto>, error);
  DTO_FIELD(Vector<String>, validationErrors);
};
```

### 4. Documentation

Always add field info for Swagger/OpenAPI:

```cpp
class UserDto : public oatpp::DTO {
  DTO_INIT(UserDto, DTO)

  DTO_FIELD_INFO(id) {
    info->description = "Unique user identifier";
  }
  DTO_FIELD(String, id);

  DTO_FIELD_INFO(email) {
    info->description = "User email address";
    info->required = true;
  }
  DTO_FIELD(String, email);
};
```

### 5. Keep DTOs Simple

- One DTO per logical entity
- Avoid business logic in DTOs
- Use DTOs only for data transfer
- Put validation logic in service layer

---

## Common Patterns

### Request/Response Pairs

```cpp
// Request
class CreateUserRequestDto : public oatpp::DTO {
  DTO_INIT(CreateUserRequestDto, DTO)

  DTO_FIELD(String, username);
  DTO_FIELD(String, email);
  DTO_FIELD(String, password);
};

// Response
class CreateUserResponseDto : public oatpp::DTO {
  DTO_INIT(CreateUserResponseDto, DTO)

  DTO_FIELD(String, userId);
  DTO_FIELD(String, username);
  DTO_FIELD(String, email);
  DTO_FIELD(String, createdAt);
};
```

### Partial Updates

```cpp
// Full DTO
class UserDto : public oatpp::DTO {
  DTO_INIT(UserDto, DTO)

  DTO_FIELD(String, id);
  DTO_FIELD(String, username);
  DTO_FIELD(String, email);
  DTO_FIELD(String, displayName);
};

// Update DTO (all fields optional)
class UpdateUserDto : public oatpp::DTO {
  DTO_INIT(UpdateUserDto, DTO)

  DTO_FIELD(String, username);    // Only update if present
  DTO_FIELD(String, email);       // Only update if present
  DTO_FIELD(String, displayName); // Only update if present
};
```

---

## Version Information

- Document Version: 1.0
- Oat++ Version: 1.4.0
- Last Updated: 2025-10-28
