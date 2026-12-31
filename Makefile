# Makefile frontend for CMake build system
# Usage:
#   make              - Build everything
#   make clean        - Clean build directory
#   make test         - Run tests
#   make install      - Install to system
#   make debug        - Build with debug flags
#   make rebuild      - Clean and rebuild

# Build directory
BUILD_DIR := build

# CMake options (can be overridden from command line)
CMAKE_BUILD_TYPE ?= Release
BUILD_POLYSPORTH ?= ON
LIVE_CODING ?= ON
BUILD_JACK ?= OFF
NO_LIBDL ?= OFF
USE_DOUBLE ?= OFF
DEBUG_MODE ?= OFF
NO_LIBSNDFILE ?= OFF

# Number of parallel jobs
JOBS ?= $(shell nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)

# CMake flags
CMAKE_FLAGS := \
	-DCMAKE_BUILD_TYPE=$(CMAKE_BUILD_TYPE) \
	-DBUILD_POLYSPORTH=$(BUILD_POLYSPORTH) \
	-DLIVE_CODING=$(LIVE_CODING) \
	-DBUILD_JACK=$(BUILD_JACK) \
	-DNO_LIBDL=$(NO_LIBDL) \
	-DUSE_DOUBLE=$(USE_DOUBLE) \
	-DDEBUG_MODE=$(DEBUG_MODE) \
	-DNO_LIBSNDFILE=$(NO_LIBSNDFILE)

.PHONY: all clean test install debug rebuild configure help sporth libsporth

# Default target
all: configure
	@cmake --build $(BUILD_DIR) -j$(JOBS)

# Configure with CMake
configure: $(BUILD_DIR)/Makefile

$(BUILD_DIR)/Makefile:
	@mkdir -p $(BUILD_DIR)
	@cd $(BUILD_DIR) && cmake $(CMAKE_FLAGS) ..

# Build just the sporth executable
sporth: configure
	@cmake --build $(BUILD_DIR) --target sporth_exe -j$(JOBS)

# Build just the library
libsporth: configure
	@cmake --build $(BUILD_DIR) --target sporth_lib -j$(JOBS)

# Build soundpipe library
libsoundpipe: configure
	@cmake --build $(BUILD_DIR) --target soundpipe -j$(JOBS)

# Clean build directory
clean:
	@rm -rf $(BUILD_DIR)

# Run tests
test: all
	@$(BUILD_DIR)/bin/soundpipe_edge_tests
	@./test.sh

# Install to system (requires sudo for system directories)
install: all
	@cmake --install $(BUILD_DIR)

# Debug build
debug:
	@$(MAKE) CMAKE_BUILD_TYPE=Debug DEBUG_MODE=ON all

# Rebuild from scratch
rebuild: clean all

# Reconfigure with new options
reconfigure:
	@rm -f $(BUILD_DIR)/CMakeCache.txt
	@$(MAKE) configure

# Help target
help:
	@echo "Sporth Build System"
	@echo ""
	@echo "Targets:"
	@echo "  all (default)  - Build everything"
	@echo "  sporth         - Build sporth executable only"
	@echo "  libsporth      - Build sporth library only"
	@echo "  libsoundpipe   - Build soundpipe library only"
	@echo "  clean          - Remove build directory"
	@echo "  test           - Run test suite"
	@echo "  install        - Install to system"
	@echo "  debug          - Build with debug symbols"
	@echo "  rebuild        - Clean and rebuild"
	@echo "  reconfigure    - Reconfigure CMake"
	@echo ""
	@echo "Options (pass as VAR=value):"
	@echo "  BUILD_POLYSPORTH  - Enable polysporth (default: ON)"
	@echo "  LIVE_CODING       - Enable live coding (default: ON)"
	@echo "  BUILD_JACK        - Enable JACK driver (default: OFF)"
	@echo "  NO_LIBDL          - Disable dynamic loading (default: OFF)"
	@echo "  USE_DOUBLE        - Use double precision (default: OFF)"
	@echo "  DEBUG_MODE        - Enable debug mode (default: OFF)"
	@echo "  NO_LIBSNDFILE     - Disable libsndfile (default: OFF)"
	@echo "  JOBS              - Parallel build jobs (default: auto)"
	@echo ""
	@echo "Example:"
	@echo "  make BUILD_JACK=ON debug"
