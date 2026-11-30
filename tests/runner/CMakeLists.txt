# The script runner and the oracle tests: every suite listed in suites101.txt runs against
# libseq and must print exactly what TTSSEQ.DLL 1.01 printed (tests/data/ttsseq/101), and send the
# same MIDI (SUITE.midi; none when there is no such file).
add_executable(ttsrun main.cpp probe.cpp api101.cpp api101_events.cpp api101_files.cpp api101_marks.cpp api101_play.cpp api101_record.cpp api101_time.cpp)
target_link_libraries(ttsrun PRIVATE libseq)
target_compile_options(ttsrun PRIVATE ${LIBSEQ_WARNINGS})

set(TTSSEQ_DATA ${CMAKE_SOURCE_DIR}/tests/data/ttsseq/101)
# A patch release may depart from the DLL (CHANGELOG.md). tests/data/departures then holds what
# libseq is to give for a suite, in place of the DLL's output, and departures.txt lists the
# sections in which the two differ. A second test checks that they differ nowhere else.
set(DEPARTURES ${CMAKE_SOURCE_DIR}/tests/data/departures)
file(STRINGS suites101.txt SUITES REGEX "^[a-zA-Z_0-9]+")
foreach(suite IN LISTS SUITES)
    set(data ${TTSSEQ_DATA})
    set(midi ${TTSSEQ_DATA}/${suite}.midi)
    if(EXISTS ${DEPARTURES}/${suite}.out)
        set(data ${DEPARTURES})
        if(EXISTS ${DEPARTURES}/${suite}.midi)
            set(midi ${DEPARTURES}/${suite}.midi)
        endif()
        add_test(NAME departure_${suite}
                 COMMAND ttsrun --departs ${DEPARTURES}/departures.txt ${TTSSEQ_DATA} ${DEPARTURES} ${suite})
    endif()
    add_test(NAME oracle101_${suite}
             COMMAND ttsrun --songs ${CMAKE_SOURCE_DIR}/tests/data/songs
                     --out ${CMAKE_CURRENT_BINARY_DIR}/out/${suite} --files ${data}/${suite}
                     --midi ${midi}
                     ${TTSSEQ_DATA}/${suite}.txt ${data}/${suite}.out)
endforeach()

# The state matrix (tools/ttsprobe/matrix): every function called once in each engine state, each
# on a new engine. matrix101.txt lists the sections in which libseq differs from the DLL on
# purpose; every other section must agree.
file(GLOB MATRIX ${TTSSEQ_DATA}/matrix/*.mtx)
foreach(file IN LISTS MATRIX)
    get_filename_component(state ${file} NAME_WE)
    add_test(NAME matrix101_${state}
             COMMAND ttsrun --songs ${CMAKE_SOURCE_DIR}/tests/data/songs
                     --out ${CMAKE_CURRENT_BINARY_DIR}/out/matrix_${state}
                     --matrix ${file} --except ${CMAKE_CURRENT_SOURCE_DIR}/matrix101.txt)
endforeach()
