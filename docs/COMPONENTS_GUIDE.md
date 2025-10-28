# Oat++ 1.4.0 Components & Dependency Injection Guide

A comprehensive guide to Oat++'s component system and dependency injection in version 1.4.0.

## Table of Contents
1. [What are Components?](#what-are-components)
2. [Component Basics](#component-basics)
3. [Creating Components](#creating-components)
4. [Using Components](#using-components)
5. [Common Components](#common-components)
6. [Component Scopes](#component-scopes)
7. [Best Practices](#best-practices)
8. [Complete Examples](#complete-examples)

---

## What are Components?

Components in Oat++ are a dependency injection (DI) mechanism that allows you to:
- Declare dependencies in a centralized location
- Share instances across your application
- Manage object lifecycles
- Test code with mock components

Think of components as a **service registry** where you register services once and inject them wherever needed.

---

## Component Basics

### Key Concepts

1. **Component** - A registered service/object in the DI container
2. **OATPP_CREATE_COMPONENT** - Macro to register a component
3. **OATPP_COMPONENT** - Macro to inject/retrieve a component
4. **AppComponent** - Common class name for component configuration

### Simple Example

```cpp
#include "oatpp/macro/component.hpp"

class AppComponent {
public:

  // Create and register a component
  OATPP_CREATE_COMPONENT(std::shared_ptr<MyService>, myService)([] {
    return std::make_shared<MyService>();
  }());

};

// Usage: Inject the component
void someFunction() {
  OATPP_COMPONENT(std::shared_ptr<MyService>, myService);
  myService->doSomething();
}
```

---

## Creating Components

### Basic Component Registration

```cpp
#include "oatpp/macro/component.hpp"

class AppComponent {
public:

  /**
   * Component declaration syntax:
   * OATPP_CREATE_COMPONENT(Type, componentName)(lambda function)
   */

  OATPP_CREATE_COMPONENT(std::shared_ptr<MyClass>, myComponent)([] {
    return std::make_shared<MyClass>();
  }());

};
```

### Component with Dependencies

```cpp
class AppComponent {
public:

  // First component (no dependencies)
  OATPP_CREATE_COMPONENT(std::shared_ptr<DatabaseConnection>, dbConnection)([] {
    return std::make_shared<DatabaseConnection>("localhost", 5432);
  }());

  // Second component (depends on first)
  OATPP_CREATE_COMPONENT(std::shared_ptr<UserRepository>, userRepository)([] {
    OATPP_COMPONENT(std::shared_ptr<DatabaseConnection>, db); // Inject dependency
    return std::make_shared<UserRepository>(db);
  }());

};
```

### Component with Configuration

```cpp
class AppComponent {
public:

  OATPP_CREATE_COMPONENT(std::shared_ptr<HttpClient>, httpClient)([] {
    auto config = HttpClient::Config();
    config.timeout = std::chrono::seconds(30);
    config.maxRetries = 3;
    return std::make_shared<HttpClient>(config);
  }());

};
```

---

## Using Components

### Injecting Components

```cpp
// In a function
void myFunction() {
  OATPP_COMPONENT(std::shared_ptr<MyService>, service);
  service->doWork();
}

// In a class constructor
class MyController {
private:
  std::shared_ptr<UserService> m_userService;

public:
  MyController() {
    OATPP_COMPONENT(std::shared_ptr<UserService>, userService);
    m_userService = userService;
  }
};

// As a function parameter pattern
class MyHandler {
public:
  void handleRequest() {
    OATPP_COMPONENT(std::shared_ptr<Logger>, logger);
    OATPP_COMPONENT(std::shared_ptr<Database>, database);

    logger->info("Handling request");
    auto data = database->query("SELECT * FROM users");
  }
};
```

### Component Lifecycle

```cpp
int main() {
  oatpp::Environment::init();

  {
    // Components are created when AppComponent is instantiated
    AppComponent components;

    // Components are available within this scope
    OATPP_COMPONENT(std::shared_ptr<MyService>, service);
    service->start();

    // Run application...

  } // Components are destroyed when scope ends

  oatpp::Environment::destroy();
  return 0;
}
```

---

## Common Components

### Network Connection Provider

```cpp
#include "oatpp/network/tcp/server/ConnectionProvider.hpp"
#include "oatpp/macro/component.hpp"

class AppComponent {
public:

  /**
   * Create ConnectionProvider component which listens on the port
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    return oatpp::network::tcp::server::ConnectionProvider::createShared(
      {"localhost", 8000, oatpp::network::Address::IP_4}
    );
  }());

};
```

### HTTP Router

```cpp
#include "oatpp/web/server/HttpRouter.hpp"

class AppComponent {
public:

  /**
   * Create Router component
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, httpRouter)([] {
    return oatpp::web::server::HttpRouter::createShared();
  }());

};
```

### Connection Handler

```cpp
#include "oatpp/web/server/HttpConnectionHandler.hpp"

class AppComponent {
public:

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, httpRouter)([] {
    return oatpp::web::server::HttpRouter::createShared();
  }());

  /**
   * Create ConnectionHandler component which uses Router component to route requests
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ConnectionHandler>, serverConnectionHandler)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, router);
    return oatpp::web::server::HttpConnectionHandler::createShared(router);
  }());

};
```

### Object Mapper (JSON)

```cpp
#include "oatpp/json/ObjectMapper.hpp"

class AppComponent {
public:

  /**
   * Create ObjectMapper component to serialize/deserialize DTOs in Controller's API
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, apiObjectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};
```

---

## Component Scopes

### Application-Wide Components

```cpp
// These components exist for the entire application lifecycle
class AppComponent {
public:

  OATPP_CREATE_COMPONENT(std::shared_ptr<Logger>, logger)([] {
    return std::make_shared<Logger>("app.log");
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<ConfigManager>, config)([] {
    return std::make_shared<ConfigManager>("config.json");
  }());

};

int main() {
  oatpp::Environment::init();

  AppComponent components; // Components created here

  // Components available throughout main()

  oatpp::Environment::destroy();
  return 0;
} // Components destroyed here
```

### Request-Scoped Components (Manual)

```cpp
// Oat++ doesn't have built-in request scoping,
// but you can implement it manually:

class RequestContext {
private:
  std::string m_requestId;
  std::shared_ptr<Logger> m_logger;

public:
  RequestContext(const std::string& requestId) : m_requestId(requestId) {
    OATPP_COMPONENT(std::shared_ptr<Logger>, logger);
    m_logger = logger;
  }

  std::shared_ptr<Logger> getLogger() {
    return m_logger;
  }

  std::string getRequestId() {
    return m_requestId;
  }
};

// Use in endpoint
ENDPOINT("GET", "/users", getUsers) {
  auto context = std::make_shared<RequestContext>(generateRequestId());
  context->getLogger()->info("Processing request: " + context->getRequestId());
  // ...
}
```

---

## Best Practices

### 1. Organize Components by Category

```cpp
class AppComponent {
public:

  // ========== Network Components ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    return oatpp::network::tcp::server::ConnectionProvider::createShared(
      {"localhost", 8000, oatpp::network::Address::IP_4}
    );
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, httpRouter)([] {
    return oatpp::web::server::HttpRouter::createShared();
  }());

  // ========== Data Components ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<DatabaseConnection>, database)([] {
    return std::make_shared<DatabaseConnection>("localhost", 5432);
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

  // ========== Service Components ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<UserService>, userService)([] {
    OATPP_COMPONENT(std::shared_ptr<DatabaseConnection>, db);
    return std::make_shared<UserService>(db);
  }());

};
```

### 2. Use Descriptive Component Names

```cpp
class AppComponent {
public:

  // Good: Clear what it's for
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, apiObjectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

  // Less clear
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, mapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};
```

### 3. Document Complex Components

```cpp
class AppComponent {
public:

  /**
   * Database connection pool component
   * - Connects to PostgreSQL on localhost:5432
   * - Uses connection pooling with max 10 connections
   * - Connection timeout: 30 seconds
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<DatabasePool>, databasePool)([] {
    auto config = DatabasePool::Config();
    config.host = "localhost";
    config.port = 5432;
    config.maxConnections = 10;
    config.connectionTimeout = std::chrono::seconds(30);
    return std::make_shared<DatabasePool>(config);
  }());

};
```

### 4. Separate Components for Testing

```cpp
// AppComponent.hpp - Production components
class AppComponent {
public:
  OATPP_CREATE_COMPONENT(std::shared_ptr<UserService>, userService)([] {
    return std::make_shared<UserService>();
  }());
};

// TestComponent.hpp - Test components
class TestComponent {
public:
  OATPP_CREATE_COMPONENT(std::shared_ptr<UserService>, userService)([] {
    return std::make_shared<MockUserService>(); // Mock implementation
  }());
};
```

---

## Complete Examples

### Full Web Server Setup

```cpp
#ifndef AppComponent_hpp
#define AppComponent_hpp

#include "oatpp/json/ObjectMapper.hpp"
#include "oatpp/web/server/HttpConnectionHandler.hpp"
#include "oatpp/network/tcp/server/ConnectionProvider.hpp"
#include "oatpp/macro/component.hpp"

class AppComponent {
public:

  /**
   * Create ConnectionProvider component which listens on the port
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    return oatpp::network::tcp::server::ConnectionProvider::createShared(
      {"localhost", 8000, oatpp::network::Address::IP_4}
    );
  }());

  /**
   * Create Router component
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, httpRouter)([] {
    return oatpp::web::server::HttpRouter::createShared();
  }());

  /**
   * Create ConnectionHandler component which uses Router component to route requests
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ConnectionHandler>, serverConnectionHandler)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, router);
    return oatpp::web::server::HttpConnectionHandler::createShared(router);
  }());

  /**
   * Create ObjectMapper component to serialize/deserialize DTOs in Controller's API
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, apiObjectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};

#endif
```

### Database-Backed Application

```cpp
#include "oatpp/json/ObjectMapper.hpp"
#include "oatpp/web/server/HttpConnectionHandler.hpp"
#include "oatpp/network/tcp/server/ConnectionProvider.hpp"
#include "oatpp/macro/component.hpp"

#include "database/DatabaseClient.hpp"
#include "service/UserService.hpp"

class AppComponent {
public:

  // ========== Network ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    return oatpp::network::tcp::server::ConnectionProvider::createShared(
      {"0.0.0.0", 8000, oatpp::network::Address::IP_4}
    );
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, httpRouter)([] {
    return oatpp::web::server::HttpRouter::createShared();
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ConnectionHandler>, serverConnectionHandler)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, router);
    return oatpp::web::server::HttpConnectionHandler::createShared(router);
  }());

  // ========== Serialization ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper)([] {
    auto mapper = std::make_shared<oatpp::json::ObjectMapper>();
    mapper->serializerConfig().json.useBeautifier = true;
    return mapper;
  }());

  // ========== Database ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<DatabaseClient>, databaseClient)([] {
    return std::make_shared<DatabaseClient>("localhost", 5432, "mydb", "user", "pass");
  }());

  // ========== Services ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<UserService>, userService)([] {
    OATPP_COMPONENT(std::shared_ptr<DatabaseClient>, db);
    OATPP_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, mapper);
    return std::make_shared<UserService>(db, mapper);
  }());

};
```

### Microservice with External APIs

```cpp
#include "oatpp/json/ObjectMapper.hpp"
#include "oatpp/web/client/HttpRequestExecutor.hpp"
#include "oatpp/network/tcp/client/ConnectionProvider.hpp"
#include "oatpp/macro/component.hpp"

class AppComponent {
public:

  // ========== Server Components ==========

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

  // ========== Client Components for External API ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, externalApiConnectionProvider)([] {
    return oatpp::network::tcp::client::ConnectionProvider::createShared(
      {"api.external.com", 443}
    );
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::web::client::RequestExecutor>, externalApiRequestExecutor)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::ClientConnectionProvider>, connectionProvider);
    return oatpp::web::client::HttpRequestExecutor::createShared(connectionProvider);
  }());

  // ========== Shared Components ==========

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, objectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};
```

### Testing Components

```cpp
#ifndef TestComponent_hpp
#define TestComponent_hpp

#include "oatpp/web/server/HttpConnectionHandler.hpp"
#include "oatpp/network/virtual_/client/ConnectionProvider.hpp"
#include "oatpp/network/virtual_/server/ConnectionProvider.hpp"
#include "oatpp/network/virtual_/Interface.hpp"
#include "oatpp/json/ObjectMapper.hpp"
#include "oatpp/macro/component.hpp"

/**
 * Test Components config - uses virtual network for testing
 */
class TestComponent {
public:

  /**
   * Create oatpp virtual network interface for test networking
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, virtualInterface)([] {
    return oatpp::network::virtual_::Interface::obtainShared("virtualhost");
  }());

  /**
   * Create server ConnectionProvider of oatpp virtual connections for test
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::network::virtual_::Interface>, interface);
    return oatpp::network::virtual_::server::ConnectionProvider::createShared(interface);
  }());

  /**
   * Create client ConnectionProvider of oatpp virtual connections for test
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
   * Create ConnectionHandler component which uses Router component to route requests
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ConnectionHandler>, serverConnectionHandler)([] {
    OATPP_COMPONENT(std::shared_ptr<oatpp::web::server::HttpRouter>, router);
    return oatpp::web::server::HttpConnectionHandler::createShared(router);
  }());

  /**
   * Create ObjectMapper component to serialize/deserialize DTOs
   */
  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::data::mapping::ObjectMapper>, apiObjectMapper)([] {
    return std::make_shared<oatpp::json::ObjectMapper>();
  }());

};

#endif
```

---

## Advanced Patterns

### Factory Pattern with Components

```cpp
class AppComponent {
public:

  // Register a factory as a component
  OATPP_CREATE_COMPONENT(std::shared_ptr<UserRepositoryFactory>, userRepositoryFactory)([] {
    return std::make_shared<UserRepositoryFactory>();
  }());

  // Use factory to create instances
  OATPP_CREATE_COMPONENT(std::shared_ptr<UserService>, userService)([] {
    OATPP_COMPONENT(std::shared_ptr<UserRepositoryFactory>, factory);
    auto repository = factory->create();
    return std::make_shared<UserService>(repository);
  }());

};
```

### Configuration-Driven Components

```cpp
class AppComponent {
private:
  std::shared_ptr<Config> m_config;

public:

  AppComponent() : m_config(std::make_shared<Config>("config.json")) {}

  OATPP_CREATE_COMPONENT(std::shared_ptr<oatpp::network::ServerConnectionProvider>, serverConnectionProvider)([this] {
    return oatpp::network::tcp::server::ConnectionProvider::createShared(
      {m_config->getHost(), m_config->getPort(), oatpp::network::Address::IP_4}
    );
  }());

  OATPP_CREATE_COMPONENT(std::shared_ptr<DatabaseClient>, databaseClient)([this] {
    return std::make_shared<DatabaseClient>(
      m_config->getDbHost(),
      m_config->getDbPort(),
      m_config->getDbName()
    );
  }());

};
```

---

## Troubleshooting

### Common Issues

**Issue: Component not found**
```cpp
// Error: Component 'myService' not found
OATPP_COMPONENT(std::shared_ptr<MyService>, myService);
```

**Solution:** Ensure AppComponent is instantiated before injecting:
```cpp
int main() {
  oatpp::Environment::init();

  AppComponent components; // Must be created first!

  OATPP_COMPONENT(std::shared_ptr<MyService>, myService); // Now works

  oatpp::Environment::destroy();
  return 0;
}
```

**Issue: Circular dependencies**
```cpp
// ServiceA depends on ServiceB
// ServiceB depends on ServiceA
// This will cause issues!
```

**Solution:** Refactor to break the circular dependency, perhaps by extracting shared functionality into a third service.

---

## Version Information

- Document Version: 1.0
- Oat++ Version: 1.4.0
- Last Updated: 2025-10-28
