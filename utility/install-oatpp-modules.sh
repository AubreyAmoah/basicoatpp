#!/bin/bash

###############################################################################
# Oat++ 1.4.0 Modules Installation Script
###############################################################################
#
# This script installs Oat++ framework and its modules from source.
# Tested on Ubuntu/Debian systems.
#
# Usage:
#   ./install-oatpp-modules.sh [options]
#
# Options:
#   --version VERSION    Install specific version (default: 1.4.0)
#   --prefix PATH        Installation prefix (default: /usr/local)
#   --clean              Clean build directories before building
#   --tests              Build and run tests
#   --help               Show this help message
#
###############################################################################

set -e  # Exit on error

# Default configuration
OATPP_VERSION="1.4.0"
INSTALL_PREFIX="/usr/local"
CLEAN_BUILD=false
BUILD_TESTS=false
JOBS=$(nproc)

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --version)
      OATPP_VERSION="$2"
      shift 2
      ;;
    --prefix)
      INSTALL_PREFIX="$2"
      shift 2
      ;;
    --clean)
      CLEAN_BUILD=true
      shift
      ;;
    --tests)
      BUILD_TESTS=true
      shift
      ;;
    --help)
      head -n 20 "$0" | tail -n +2
      exit 0
      ;;
    *)
      echo -e "${RED}Unknown option: $1${NC}"
      echo "Use --help for usage information"
      exit 1
      ;;
  esac
done

# Function to print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
check_prerequisites() {
    print_info "Checking prerequisites..."

    local missing_deps=()

    if ! command_exists git; then
        missing_deps+=("git")
    fi

    if ! command_exists cmake; then
        missing_deps+=("cmake")
    fi

    if ! command_exists g++; then
        missing_deps+=("g++")
    fi

    if ! command_exists make; then
        missing_deps+=("make")
    fi

    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_error "Missing dependencies: ${missing_deps[*]}"
        print_info "Install them with: sudo apt-get install ${missing_deps[*]}"
        exit 1
    fi

    print_success "All prerequisites satisfied"
}

# Function to install oatpp core
install_oatpp() {
    print_info "Installing oatpp ${OATPP_VERSION}..."

    local BUILD_DIR="oatpp-build"

    # Clean if requested
    if [ "$CLEAN_BUILD" = true ] && [ -d "$BUILD_DIR" ]; then
        print_info "Cleaning previous build..."
        rm -rf "$BUILD_DIR"
    fi

    # Clone or update repository
    if [ ! -d "$BUILD_DIR" ]; then
        print_info "Cloning oatpp repository..."
        git clone --depth=1 --branch "$OATPP_VERSION" https://github.com/oatpp/oatpp.git "$BUILD_DIR"
    else
        print_info "Using existing repository..."
        cd "$BUILD_DIR"
        git fetch --depth=1 origin tag "$OATPP_VERSION"
        git checkout "$OATPP_VERSION"
        cd ..
    fi

    cd "$BUILD_DIR"

    # Create build directory
    mkdir -p build
    cd build

    # Configure
    print_info "Configuring oatpp..."
    cmake .. \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$INSTALL_PREFIX" \
        -DOATPP_BUILD_TESTS="${BUILD_TESTS}"

    # Build
    print_info "Building oatpp (using $JOBS cores)..."
    make -j"$JOBS"

    # Run tests if enabled
    if [ "$BUILD_TESTS" = true ]; then
        print_info "Running oatpp tests..."
        if make test; then
            print_success "All tests passed"
        else
            print_warning "Some tests failed, but continuing installation"
        fi
    fi

    # Install
    print_info "Installing oatpp..."
    sudo make install

    cd ../..

    print_success "oatpp ${OATPP_VERSION} installed successfully"
}

# Function to install oatpp modules
install_module() {
    local MODULE_NAME="$1"
    local MODULE_REPO="$2"

    print_info "Installing ${MODULE_NAME}..."

    local BUILD_DIR="${MODULE_NAME}-build"

    # Clean if requested
    if [ "$CLEAN_BUILD" = true ] && [ -d "$BUILD_DIR" ]; then
        print_info "Cleaning previous build..."
        rm -rf "$BUILD_DIR"
    fi

    # Clone or update repository
    if [ ! -d "$BUILD_DIR" ]; then
        print_info "Cloning ${MODULE_NAME} repository..."
        git clone --depth=1 --branch "$OATPP_VERSION" "$MODULE_REPO" "$BUILD_DIR"
    else
        print_info "Using existing repository..."
        cd "$BUILD_DIR"
        git fetch --depth=1 origin tag "$OATPP_VERSION"
        git checkout "$OATPP_VERSION"
        cd ..
    fi

    cd "$BUILD_DIR"

    # Create build directory
    mkdir -p build
    cd build

    # Configure
    print_info "Configuring ${MODULE_NAME}..."
    cmake .. \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$INSTALL_PREFIX" \
        -DOATPP_BUILD_TESTS="${BUILD_TESTS}"

    # Build
    print_info "Building ${MODULE_NAME} (using $JOBS cores)..."
    make -j"$JOBS"

    # Run tests if enabled
    if [ "$BUILD_TESTS" = true ]; then
        print_info "Running ${MODULE_NAME} tests..."
        if make test; then
            print_success "All tests passed"
        else
            print_warning "Some tests failed, but continuing installation"
        fi
    fi

    # Install
    print_info "Installing ${MODULE_NAME}..."
    sudo make install

    cd ../..

    print_success "${MODULE_NAME} installed successfully"
}

# Main installation
main() {
    echo ""
    echo "========================================"
    echo "  Oat++ 1.4.0 Installation Script"
    echo "========================================"
    echo ""
    echo "Configuration:"
    echo "  Version:        $OATPP_VERSION"
    echo "  Install Prefix: $INSTALL_PREFIX"
    echo "  Clean Build:    $CLEAN_BUILD"
    echo "  Run Tests:      $BUILD_TESTS"
    echo "  CPU Cores:      $JOBS"
    echo ""

    # Check prerequisites
    check_prerequisites

    # Create temporary build directory
    TEMP_DIR=$(mktemp -d)
    cd "$TEMP_DIR"

    print_info "Working directory: $TEMP_DIR"

    # Install oatpp core
    install_oatpp

    # Install commonly used modules (uncomment as needed)

    # Swagger module (for API documentation)
    # install_module "oatpp-swagger" "https://github.com/oatpp/oatpp-swagger.git"

    # WebSocket module
    # install_module "oatpp-websocket" "https://github.com/oatpp/oatpp-websocket.git"

    # PostgreSQL module
    # install_module "oatpp-postgresql" "https://github.com/oatpp/oatpp-postgresql.git"

    # SQLite module
    # install_module "oatpp-sqlite" "https://github.com/oatpp/oatpp-sqlite.git"

    # MongoDB module
    # install_module "oatpp-mongo" "https://github.com/oatpp/oatpp-mongo.git"

    # Consul module (service discovery)
    # install_module "oatpp-consul" "https://github.com/oatpp/oatpp-consul.git"

    # Cleanup
    cd -
    if [ "$CLEAN_BUILD" = true ]; then
        print_info "Cleaning up temporary files..."
        rm -rf "$TEMP_DIR"
    else
        print_info "Build files kept at: $TEMP_DIR"
    fi

    # Update library cache
    print_info "Updating library cache..."
    sudo ldconfig

    # Verify installation
    print_info "Verifying installation..."
    if [ -f "$INSTALL_PREFIX/include/oatpp-$OATPP_VERSION/oatpp/oatpp/Environment.hpp" ]; then
        print_success "Installation verified!"
        echo ""
        echo "Oat++ $OATPP_VERSION has been successfully installed to $INSTALL_PREFIX"
        echo ""
        echo "Header files: $INSTALL_PREFIX/include/oatpp-$OATPP_VERSION/"
        echo "Libraries:    $INSTALL_PREFIX/lib/oatpp-$OATPP_VERSION/"
        echo ""
    else
        print_warning "Installation verification failed. Check the output above for errors."
    fi

    print_success "All done!"
}

# Run main function
main

exit 0
