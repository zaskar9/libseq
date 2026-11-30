cmake_minimum_required(VERSION 3.20)
project(libseq VERSION 1.1.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(LIBSEQ_BUILD_TESTS "Build the tests" ON)

add_library(libseq
    src/bytes.cpp
    src/engine.cpp
    src/timemap.cpp
    src/wrk_read.cpp
    src/wrk_write.cpp
    src/playback.cpp
    src/smf_read.cpp
    src/smf_write.cpp
    src/direct.cpp
    src/input.cpp
    src/record.cpp
    src/sync.cpp
    src/swift.cpp
    src/ttsseq.cpp
)
target_include_directories(libseq PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    $<INSTALL_INTERFACE:include>
)
set(LIBSEQ_WARNINGS $<$<CXX_COMPILER_ID:GNU,Clang,AppleClang>:-Wall -Wextra -Wpedantic -Wshadow -Wold-style-cast -Wconversion -Wsign-conversion>)
target_compile_options(libseq PRIVATE ${LIBSEQ_WARNINGS})
set_target_properties(libseq PROPERTIES OUTPUT_NAME seq) # libseq.a, not liblibseq.a
add_library(libseq::libseq ALIAS libseq)

if(LIBSEQ_BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests/runner)
    # the C interface from C
    add_executable(ttsseq_c tests/c/ttsseq_c.c)
    target_link_libraries(ttsseq_c PRIVATE libseq)
    set_target_properties(ttsseq_c PROPERTIES C_STANDARD 99 C_STANDARD_REQUIRED ON C_EXTENSIONS OFF LINKER_LANGUAGE CXX)
    target_compile_options(ttsseq_c PRIVATE $<$<C_COMPILER_ID:GNU,Clang,AppleClang>:-Wall -Wextra -Wpedantic -Werror>)
    add_test(NAME ttsseq_c COMMAND ttsseq_c)
    # the class the Swift package builds on
    add_executable(shared_engine tests/cpp/shared_engine.cpp)
    target_link_libraries(shared_engine PRIVATE libseq)
    target_compile_options(shared_engine PRIVATE ${LIBSEQ_WARNINGS})
    add_test(NAME shared_engine COMMAND shared_engine ${CMAKE_CURRENT_SOURCE_DIR}/tests/data/songs/corpus)
    # the MIDI reader's corrections of 1.1.1, each on its own
    add_executable(midi_reader tests/cpp/midi_reader.cpp)
    target_link_libraries(midi_reader PRIVATE libseq)
    target_compile_options(midi_reader PRIVATE ${LIBSEQ_WARNINGS})
    add_test(NAME midi_reader COMMAND midi_reader)
endif()

install(TARGETS libseq EXPORT libseqTargets)
install(DIRECTORY include/ DESTINATION include)
