cmake_minimum_required(VERSION 3.14)
project(sporth_project VERSION 1.0.0 LANGUAGES C)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED OFF)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# Build options
option(BUILD_POLYSPORTH "Enable polysporth support" ON)
option(LIVE_CODING "Enable live coding UDP listener" ON)
option(BUILD_JACK "Enable JACK audio driver" OFF)
option(NO_LIBDL "Disable dynamic loading" OFF)
option(USE_DOUBLE "Use double precision floats" OFF)
option(DEBUG_MODE "Enable debug mode" OFF)
option(NO_LIBSNDFILE "Disable libsndfile support" OFF)

# Find required packages
if(NOT NO_LIBSNDFILE)
    find_library(SNDFILE_LIBRARY sndfile HINTS /usr/local/lib /opt/homebrew/lib)
    find_path(SNDFILE_INCLUDE_DIR sndfile.h HINTS /usr/local/include /opt/homebrew/include)
endif()

find_library(MATH_LIBRARY m)

if(BUILD_JACK)
    find_library(JACK_LIBRARY jack HINTS /usr/local/lib /opt/homebrew/lib)
endif()

if(LIVE_CODING)
    find_package(Threads REQUIRED)
endif()

# Add subdirectories
add_subdirectory(projects/soundpipe)
add_subdirectory(projects/sporth)
