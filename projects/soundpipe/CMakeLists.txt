cmake_minimum_required(VERSION 3.14)

set(SOUNDPIPE_VERSION "1.8.1")

# Soundpipe modules
set(SOUNDPIPE_MODULES
    adsr
    allpass
    atone
    autowah
    bal
    bar
    base
    biquad
    biscale
    bitcrush
    blsaw
    blsquare
    bltriangle
    brown
    butbp
    butbr
    buthp
    butlp
    clamp
    clip
    clock
    comb
    compressor
    conv
    count
    crossfade
    dcblock
    delay
    diode
    dist
    dmetro
    drip
    dtrig
    dust
    eqfil
    expon
    fftwrapper
    fof
    fofilt
    fog
    fold
    foo
    fosc
    ftbl
    gbuzz
    granule
    hilbert
    in
    incr
    jcrev
    jitter
    line
    loadwav
    lpc
    lpf18
    maygate
    metro
    mincer
    mode
    moogladder
    noise
    nsmp
    osc
    oscmorph
    padsynth
    pan2
    panst
    pareq
    paulstretch
    pdhalf
    peaklim
    phaser
    phasor
    pinknoise
    pitchamdf
    pluck
    port
    posc3
    progress
    prop
    pshift
    ptrack
    randh
    randi
    randmt
    random
    reson
    reverse
    revsc
    rms
    rpt
    rspline
    samphold
    saturator
    scale
    scrambler
    sdelay
    slice
    smoothdelay
    sndwarp
    spa
    sparec
    streson
    switch
    tabread
    tadsr
    talkbox
    tblrec
    tbvcf
    tdiv
    tenv
    tenv2
    tenvx
    tevent
    tgate
    thresh
    timer
    tin
    tone
    trand
    tseg
    tseq
    vdelay
    voc
    vocoder
    waveset
    wavin
    wavout
    wpkorg35
    zitarev
)

# Add diskin module if libsndfile is available
if(NOT NO_LIBSNDFILE)
    list(APPEND SOUNDPIPE_MODULES diskin)
endif()

# Generate module source file list
set(SOUNDPIPE_MODULE_SOURCES "")
foreach(mod ${SOUNDPIPE_MODULES})
    list(APPEND SOUNDPIPE_MODULE_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/modules/${mod}.c)
endforeach()

# Library sources
set(SOUNDPIPE_LIB_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/inih/ini.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/kissfft/kiss_fft.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/kissfft/kiss_fftr.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/spa/spa.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/dr_wav/dr_wav.c
)

# FFT library - needs concatenation of fftlib.c and sp_fft.c
set(FFT_GENERATED_SOURCE ${CMAKE_CURRENT_BINARY_DIR}/fft.c)
add_custom_command(
    OUTPUT ${FFT_GENERATED_SOURCE}
    COMMAND ${CMAKE_COMMAND} -E echo "/* THIS IS A GENERATED FILE. DO NOT EDIT BY HAND */" > ${FFT_GENERATED_SOURCE}
    COMMAND ${CMAKE_COMMAND} -E cat ${CMAKE_CURRENT_SOURCE_DIR}/lib/fft/fftlib.c >> ${FFT_GENERATED_SOURCE}
    COMMAND ${CMAKE_COMMAND} -E cat ${CMAKE_CURRENT_SOURCE_DIR}/lib/fft/sp_fft.c >> ${FFT_GENERATED_SOURCE}
    DEPENDS
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/fft/fftlib.c
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/fft/sp_fft.c
    COMMENT "Generating fft.c"
    VERBATIM
)

# OpenLPC - needs concatenation
set(OPENLPC_GENERATED_SOURCE ${CMAKE_CURRENT_BINARY_DIR}/openlpc.c)
add_custom_command(
    OUTPUT ${OPENLPC_GENERATED_SOURCE}
    COMMAND ${CMAKE_COMMAND} -E copy ${CMAKE_CURRENT_SOURCE_DIR}/lib/openlpc/openlpc.c ${OPENLPC_GENERATED_SOURCE}
    DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/lib/openlpc/openlpc.c
    COMMENT "Copying openlpc.c"
)

# Generate soundpipe.h header by concatenating module headers
# base.h must come first (defines SPFLOAT, sp_data, etc.)
# ftbl.h and fold.h must come early as they define types used by other modules
set(SOUNDPIPE_HEADER_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/h/base.h
    ${CMAKE_CURRENT_SOURCE_DIR}/h/ftbl.h
    ${CMAKE_CURRENT_SOURCE_DIR}/h/fold.h
)
foreach(mod ${SOUNDPIPE_MODULES})
    # Skip base, ftbl, fold as they're already included
    if(NOT mod STREQUAL "base" AND NOT mod STREQUAL "ftbl" AND NOT mod STREQUAL "fold")
        list(APPEND SOUNDPIPE_HEADER_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/h/${mod}.h)
    endif()
endforeach()
# Add spa.h from lib
list(APPEND SOUNDPIPE_HEADER_SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/lib/spa/spa.h)

set(SOUNDPIPE_GENERATED_HEADER ${CMAKE_CURRENT_BINARY_DIR}/soundpipe.h)

# Custom command to generate soundpipe.h
add_custom_command(
    OUTPUT ${SOUNDPIPE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "#ifndef SOUNDPIPE_H" > ${SOUNDPIPE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "$<$<BOOL:${USE_DOUBLE}>:#define USE_DOUBLE>" >> ${SOUNDPIPE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "#define SOUNDPIPE_H" >> ${SOUNDPIPE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E cat ${SOUNDPIPE_HEADER_SOURCES} >> ${SOUNDPIPE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "#endif" >> ${SOUNDPIPE_GENERATED_HEADER}
    DEPENDS ${SOUNDPIPE_HEADER_SOURCES}
    COMMENT "Generating soundpipe.h"
    VERBATIM
)

# Generate sp_base.h
set(SP_BASE_GENERATED_HEADER ${CMAKE_CURRENT_BINARY_DIR}/sp_base.h)
add_custom_command(
    OUTPUT ${SP_BASE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "#ifndef SOUNDPIPE_H" > ${SP_BASE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "$<$<BOOL:${USE_DOUBLE}>:#define USE_DOUBLE>" >> ${SP_BASE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "#define SOUNDPIPE_H" >> ${SP_BASE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E cat ${CMAKE_CURRENT_SOURCE_DIR}/h/base.h >> ${SP_BASE_GENERATED_HEADER}
    COMMAND ${CMAKE_COMMAND} -E echo "#endif" >> ${SP_BASE_GENERATED_HEADER}
    DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/h/base.h
    COMMENT "Generating sp_base.h"
    VERBATIM
)

# Custom target for generated headers
add_custom_target(soundpipe_headers DEPENDS ${SOUNDPIPE_GENERATED_HEADER} ${SP_BASE_GENERATED_HEADER})

# Create soundpipe library
add_library(soundpipe STATIC
    ${SOUNDPIPE_MODULE_SOURCES}
    ${SOUNDPIPE_LIB_SOURCES}
    ${FFT_GENERATED_SOURCE}
    ${OPENLPC_GENERATED_SOURCE}
)

add_dependencies(soundpipe soundpipe_headers)

# Set SPFLOAT type
if(USE_DOUBLE)
    set(SPFLOAT "double")
    # empty value, to match the #define in the generated header
    target_compile_definitions(soundpipe PUBLIC USE_DOUBLE=)
else()
    set(SPFLOAT "float")
endif()

target_compile_definitions(soundpipe PRIVATE
    SP_VERSION=${SOUNDPIPE_VERSION}
    SPFLOAT=${SPFLOAT}
    kiss_fft_scalar=${SPFLOAT}
)

if(NO_LIBSNDFILE)
    target_compile_definitions(soundpipe PRIVATE NO_LIBSNDFILE)
endif()

target_include_directories(soundpipe
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/h>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/inih
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/faust
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/kissfft
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/spa
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/openlpc
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/dr_wav
)

# System include paths
target_include_directories(soundpipe PRIVATE
    /usr/local/include
    /opt/homebrew/include
)

target_compile_options(soundpipe PRIVATE
    -Wall
    -O3
    -fPIC
    -g
)

# Link math library
if(MATH_LIBRARY)
    target_link_libraries(soundpipe PUBLIC ${MATH_LIBRARY})
endif()

# Edge-case tests, run by `make test`
add_executable(soundpipe_edge_tests ${CMAKE_CURRENT_SOURCE_DIR}/test/edge_cases.c)
target_link_libraries(soundpipe_edge_tests PRIVATE soundpipe)
if(NOT NO_LIBSNDFILE AND SNDFILE_LIBRARY)
    target_link_libraries(soundpipe_edge_tests PRIVATE ${SNDFILE_LIBRARY})
endif()
set_target_properties(soundpipe_edge_tests PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)

# Export the library for other targets
set_target_properties(soundpipe PROPERTIES
    ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib
    PUBLIC_HEADER "${SOUNDPIPE_GENERATED_HEADER};${SP_BASE_GENERATED_HEADER}"
)
