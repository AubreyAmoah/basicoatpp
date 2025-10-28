# Utility Scripts

This directory contains utility scripts for the logger_service project.

## install-oatpp-modules.sh

Automated installation script for Oat++ 1.4.0 and its modules.

### Quick Start

```bash
# Basic installation (installs to /usr/local)
./install-oatpp-modules.sh

# Install with tests
./install-oatpp-modules.sh --tests

# Clean install
./install-oatpp-modules.sh --clean

# Install to custom location
./install-oatpp-modules.sh --prefix /opt/oatpp
```

### Features

- ✅ Installs Oat++ 1.4.0 from source
- ✅ Automatic dependency checking
- ✅ Parallel compilation (uses all CPU cores)
- ✅ Optional test execution
- ✅ Clean build option
- ✅ Custom installation prefix
- ✅ Colored output for better readability
- ✅ Support for additional modules (Swagger, WebSocket, Database modules)

### Prerequisites

The script will check for these dependencies:
- git
- cmake (>= 3.10)
- g++ (C++17 support)
- make

On Ubuntu/Debian, install with:
```bash
sudo apt-get update
sudo apt-get install git cmake g++ make
```

### Options

| Option | Description | Default |
|--------|-------------|---------|
| `--version VERSION` | Install specific version | 1.4.0 |
| `--prefix PATH` | Installation directory | /usr/local |
| `--clean` | Clean build before compiling | false |
| `--tests` | Build and run tests | false |
| `--help` | Show help message | - |

### Examples

#### Standard Installation
```bash
./install-oatpp-modules.sh
```
This installs Oat++ 1.4.0 to `/usr/local`.

#### Install with Tests
```bash
./install-oatpp-modules.sh --tests
```
Builds and runs all tests to verify the installation.

#### Clean Install
```bash
./install-oatpp-modules.sh --clean
```
Removes any previous build files and performs a fresh installation.

#### Custom Installation Location
```bash
./install-oatpp-modules.sh --prefix $HOME/oatpp
```
Installs to a user directory (no sudo required for this location).

#### Install Specific Version
```bash
./install-oatpp-modules.sh --version 1.3.0
```
Installs a different version of Oat++.

#### Combined Options
```bash
./install-oatpp-modules.sh --clean --tests --prefix /opt/oatpp
```
Clean build, run tests, and install to `/opt/oatpp`.

### Installing Additional Modules

To install additional Oat++ modules (Swagger, WebSocket, Database modules), edit the script and uncomment the desired modules:

```bash
# Edit the script
nano install-oatpp-modules.sh

# Find this section near the end:
# Install commonly used modules (uncomment as needed)

# Swagger module (for API documentation)
# install_module "oatpp-swagger" "https://github.com/oatpp/oatpp-swagger.git"

# Remove the '#' to enable installation:
install_module "oatpp-swagger" "https://github.com/oatpp/oatpp-swagger.git"
```

Available modules:
- **oatpp-swagger** - OpenAPI/Swagger documentation generator
- **oatpp-websocket** - WebSocket support
- **oatpp-postgresql** - PostgreSQL database client
- **oatpp-sqlite** - SQLite database client
- **oatpp-mongo** - MongoDB database client
- **oatpp-consul** - Consul service discovery

### Verification

After installation, verify the installation:

```bash
# Check header files
ls -la /usr/local/include/oatpp-1.4.0/oatpp/oatpp/

# Check libraries
ls -la /usr/local/lib/oatpp-1.4.0/

# Verify with pkg-config (if available)
pkg-config --modversion oatpp
```

### Troubleshooting

#### Permission Denied

If you get permission errors:
```bash
chmod +x install-oatpp-modules.sh
```

#### Missing Dependencies

If the script reports missing dependencies, install them:
```bash
sudo apt-get update
sudo apt-get install git cmake g++ make
```

#### Installation Fails

1. Try a clean installation:
   ```bash
   ./install-oatpp-modules.sh --clean
   ```

2. Check the output for specific errors

3. Ensure you have sudo privileges for system-wide installation

4. Try installing to a user directory:
   ```bash
   ./install-oatpp-modules.sh --prefix $HOME/oatpp
   ```

#### Library Not Found After Installation

Update the library cache:
```bash
sudo ldconfig
```

If using a custom prefix, add it to your library path:
```bash
export LD_LIBRARY_PATH=/path/to/prefix/lib/oatpp-1.4.0:$LD_LIBRARY_PATH
```

### Uninstallation

To uninstall Oat++:

```bash
# If installed to /usr/local
sudo rm -rf /usr/local/include/oatpp-1.4.0
sudo rm -rf /usr/local/lib/oatpp-1.4.0
sudo ldconfig

# If installed to custom prefix
rm -rf /custom/prefix/include/oatpp-1.4.0
rm -rf /custom/prefix/lib/oatpp-1.4.0
```

### Using Installed Oat++ in CMake

After installation, use Oat++ in your CMakeLists.txt:

```cmake
cmake_minimum_required(VERSION 3.10)
project(my_project)

set(CMAKE_CXX_STANDARD 17)

# Find Oat++ 1.4.0
find_package(oatpp 1.4.0 REQUIRED)

add_executable(my_app src/main.cpp)

target_link_libraries(my_app
    PUBLIC oatpp::oatpp
)
```

### Notes

- The script uses all available CPU cores for faster compilation
- Build artifacts are cleaned up by default (use `--clean=false` to keep them)
- The script requires sudo for system-wide installation
- Installation typically takes 5-10 minutes depending on your system

### Support

For issues with the script, check:
1. Script output for error messages
2. Build logs in the temporary directory
3. Oat++ official documentation: https://oatpp.io
4. Project documentation in `../docs/`

---

**Last Updated:** 2025-10-28
**Oat++ Version:** 1.4.0
