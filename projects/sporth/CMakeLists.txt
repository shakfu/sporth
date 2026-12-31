cmake_minimum_required(VERSION 3.14)

# Sporth unit generators (from config.mk)
set(SPORTH_UGENS
    adsr
    autowah
    basic
    biscale
    bitcrush
    bitwise
    blsaw
    blsquare
    bltriangle
    bpm
    brown
    butlp
    buthp
    butbp
    butbr
    cdb
    changed
    clock
    count
    crossfade
    dcblock
    delay
    diode
    dmetro
    dtrig
    eqfil
    eval
    expon
    f
    fm
    fosc
    ftsum
    gen_eval
    gen_padsynth
    gen_sine
    gen_sporth
    gen_vals
    in
    incr
    jcrev
    jitter
    line
    load
    loadwav
    loadspa
    lpc
    lsys
    mark
    maygate
    maytrig
    metro
    mode
    moogladder
    noise
    nsmp
    osc
    oscmorph
    p
    paulstretch
    peaklim
    phaser
    phasor
    phasewarp
    pinknoise
    polysporth
    port
    print
    prop
    pshift
    rand
    randi
    randh
    ref
    render
    reverse
    revsc
    rpt
    samphold
    saturator
    say
    scale
    scrambler
    scrubby
    sdelay
    slice
    slist
    smoothdelay
    spa
    sparec
    srand
    switch
    t
    tabread
    tadsr
    talkbox
    tblrec
    tdiv
    tenv
    tenv2
    tenvx
    tgate
    thresh
    tin
    tick
    timer
    tog
    tphasor
    trand
    tseg
    tseq
    v
    vdelay
    voc
    writecode
    wpkorg35
    zeros
    zitarev
)

# Generate ugen source file list
set(SPORTH_UGEN_SOURCES "")
foreach(ugen ${SPORTH_UGENS})
    list(APPEND SPORTH_UGEN_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/ugens/${ugen}.c)
endforeach()

# Core sporth sources
set(SPORTH_CORE_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/func.c
    ${CMAKE_CURRENT_SOURCE_DIR}/plumber.c
    ${CMAKE_CURRENT_SOURCE_DIR}/stack.c
    ${CMAKE_CURRENT_SOURCE_DIR}/parse.c
    ${CMAKE_CURRENT_SOURCE_DIR}/hash.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ftmap.c
)

# CDB sources
set(CDB_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_find.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_findnext.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_hash.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_init.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_make_add.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_make.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_make_put.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_seek.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_seq.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb_unpack.c
)

# JSMN sources
set(JSMN_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/jsmn/jsmn.c
)

# Polysporth sources
set(POLYSPORTH_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/polysporth/dvector.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/polysporth/ps.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/polysporth/scheme.c
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/polysporth/f.c
)

# Dynamic loading source (if enabled)
set(DYNLOAD_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/polysporth/dynload.c
)

# Live coding listener source
set(LISTENER_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/util/listener.c
)

# JACK driver source
set(JACK_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/util/sp_jack.c
)

# Collect all library sources
set(SPORTH_LIB_SOURCES
    ${SPORTH_CORE_SOURCES}
    ${SPORTH_UGEN_SOURCES}
    ${CDB_SOURCES}
    ${JSMN_SOURCES}
)

# Add polysporth sources if enabled
if(BUILD_POLYSPORTH)
    list(APPEND SPORTH_LIB_SOURCES ${POLYSPORTH_SOURCES})
    if(NOT NO_LIBDL)
        list(APPEND SPORTH_LIB_SOURCES ${DYNLOAD_SOURCES})
    endif()
endif()

# Add live coding listener if enabled
if(LIVE_CODING)
    list(APPEND SPORTH_LIB_SOURCES ${LISTENER_SOURCES})
endif()

# Add JACK sources if enabled
if(BUILD_JACK)
    list(APPEND SPORTH_LIB_SOURCES ${JACK_SOURCES})
endif()

# Create sporth static library
add_library(sporth_lib STATIC ${SPORTH_LIB_SOURCES})

target_include_directories(sporth_lib
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/h>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb
        ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/jsmn
        ${CMAKE_CURRENT_SOURCE_DIR}/ugens/polysporth
)

# System include paths
target_include_directories(sporth_lib PRIVATE
    /usr/local/include
    /opt/homebrew/include
)

target_compile_options(sporth_lib PRIVATE
    -Wall
    -ansi
    -O3
    -fPIC
    -g
)

# Compile definitions
target_compile_definitions(sporth_lib PRIVATE STANDALONE=0)

if(DEBUG_MODE)
    target_compile_definitions(sporth_lib PRIVATE DEBUG_MODE POLY_DEBUG)
endif()

if(LIVE_CODING OR BUILD_JACK)
    target_compile_definitions(sporth_lib PRIVATE LIVE_CODING)
endif()

if(BUILD_JACK)
    target_compile_definitions(sporth_lib PRIVATE BUILD_JACK)
endif()

if(NO_LIBDL)
    target_compile_definitions(sporth_lib PRIVATE NO_LIBDL)
else()
    target_compile_definitions(sporth_lib PRIVATE USE_DL)
endif()

if(NOT BUILD_POLYSPORTH)
    target_compile_definitions(sporth_lib PRIVATE NO_POLYSPORTH)
endif()

# Link soundpipe
target_link_libraries(sporth_lib PUBLIC soundpipe)

# Link system libraries
if(SNDFILE_LIBRARY)
    target_link_libraries(sporth_lib PUBLIC ${SNDFILE_LIBRARY})
endif()

if(MATH_LIBRARY)
    target_link_libraries(sporth_lib PUBLIC ${MATH_LIBRARY})
endif()

if(NOT NO_LIBDL)
    target_link_libraries(sporth_lib PUBLIC ${CMAKE_DL_LIBS})
endif()

if(LIVE_CODING)
    target_link_libraries(sporth_lib PUBLIC Threads::Threads)
endif()

if(BUILD_JACK AND JACK_LIBRARY)
    target_link_libraries(sporth_lib PUBLIC ${JACK_LIBRARY})
endif()

# Set output properties
set_target_properties(sporth_lib PROPERTIES
    OUTPUT_NAME sporth
    ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib
)

# Create sporth executable
add_executable(sporth_exe ${CMAKE_CURRENT_SOURCE_DIR}/sporth.c)

target_include_directories(sporth_exe PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/h
    /usr/local/include
    /opt/homebrew/include
)

target_compile_options(sporth_exe PRIVATE
    -Wall
    -ansi
    -O3
    -g
)

target_link_libraries(sporth_exe PRIVATE sporth_lib)

# Link directories
target_link_directories(sporth_exe PRIVATE
    /usr/local/lib
    /opt/homebrew/lib
)

set_target_properties(sporth_exe PROPERTIES
    OUTPUT_NAME sporth
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

# Utility executables
add_executable(val ${CMAKE_CURRENT_SOURCE_DIR}/util/val.c)
set_target_properties(val PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

add_executable(float2bin ${CMAKE_CURRENT_SOURCE_DIR}/util/float2bin.c)
set_target_properties(float2bin PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

add_executable(sporthdot ${CMAKE_CURRENT_SOURCE_DIR}/util/sporthdot.c)
target_include_directories(sporthdot PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/h)
target_link_libraries(sporthdot PRIVATE sporth_lib)
target_compile_options(sporthdot PRIVATE -Wall -ansi -O3 -fPIC -g)
set_target_properties(sporthdot PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

add_executable(lsys ${CMAKE_CURRENT_SOURCE_DIR}/ugens/lsys.c)
target_compile_definitions(lsys PRIVATE LSYS_STANDALONE)
set_target_properties(lsys PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

add_executable(ugen_dump ${CMAKE_CURRENT_SOURCE_DIR}/util/ugen_dump.c)
target_include_directories(ugen_dump PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/h
    ${CMAKE_BINARY_DIR}/projects/soundpipe  # For generated soundpipe.h
    ${CMAKE_SOURCE_DIR}/projects/soundpipe/h
)
add_dependencies(ugen_dump soundpipe_headers)
target_compile_options(ugen_dump PRIVATE -Wall -ansi -O3 -fPIC -g)
set_target_properties(ugen_dump PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

add_executable(sporth_tex ${CMAKE_CURRENT_SOURCE_DIR}/util/sporth_tex.c)
target_include_directories(sporth_tex PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/h)
target_link_libraries(sporth_tex PRIVATE sporth_lib)
target_compile_options(sporth_tex PRIVATE -Wall -ansi -O3 -fPIC -g)
set_target_properties(sporth_tex PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

# CDB utility
add_executable(cdb_util
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdb.c
    ${CDB_SOURCES}
)
target_include_directories(cdb_util PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb)
set_target_properties(cdb_util PROPERTIES
    OUTPUT_NAME cdb
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

# CDBJSON utility
add_executable(cdbjson
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/cdbjson.c
    ${CDB_SOURCES}
    ${JSMN_SOURCES}
)
target_include_directories(cdbjson PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb
    ${CMAKE_CURRENT_SOURCE_DIR}/ugens/cdb/jsmn
)
target_link_libraries(cdbjson PRIVATE soundpipe)
if(SNDFILE_LIBRARY)
    target_link_libraries(cdbjson PRIVATE ${SNDFILE_LIBRARY})
endif()
if(MATH_LIBRARY)
    target_link_libraries(cdbjson PRIVATE ${MATH_LIBRARY})
endif()
set_target_properties(cdbjson PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

# Generate sporth.h header (aggregates ugen definitions)
add_custom_command(
    OUTPUT ${CMAKE_BINARY_DIR}/include/sporth.h
    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_BINARY_DIR}/include
    COMMAND sh ${CMAKE_CURRENT_SOURCE_DIR}/util/header_gen.sh ${CMAKE_BINARY_DIR}/include/sporth.h
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    DEPENDS ${SPORTH_LIB_SOURCES}
    COMMENT "Generating sporth.h"
)

add_custom_target(sporth_header DEPENDS ${CMAKE_BINARY_DIR}/include/sporth.h)
