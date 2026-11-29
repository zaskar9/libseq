// The TTSSEQ 1.01 file functions for the script runner: loading and saving `.WRK` and MIDI files
// with the program's callback, the `SeqIO` functions the callbacks use, and the kinds of string
// events with their procedures.
#include "api.hpp"

#include <array>
#include <utility>

#include <vector>

namespace ttsrun {

namespace {

/// The program's load or save callback: (code, word, value) as four words.
std::uint16_t fileProc(const std::uint16_t code, const std::uint16_t word, const std::uint32_t value) {
    const Glue& g = glue();
    return static_cast<std::uint16_t>(g.probe->callback(g.fileCb, {code, word, hi(value), lo(value)}));
}

/// An event procedure: (message, pointer to the event, length). The probe's procedure gets the
/// event where the caller of SeqCallEventProc has it, otherwise a place of its own in the
/// engine's memory. Each registration has a procedure of its own (a slot), since a procedure
/// cannot always tell its kind from the event: a MIDI file load asks every procedure about an
/// event that has no kind yet.
constexpr std::size_t kSlots = 64;

std::uint16_t eventProcOf(const std::size_t slot, const std::uint16_t message, SEQEVENT* event,
                          const std::uint16_t length) {
    Glue& g = glue();
    Probe& pr = *g.probe;
    FarPtr at;
    if (event == g.callerEvent) {
        at = g.callerFar;
        g.callerEvent = nullptr;
    } else {
        std::vector<std::uint8_t> bytes(sizeof(SEQEVENT));
        std::memcpy(bytes.data(), event, sizeof(SEQEVENT));
        at = pr.mem.window(bytes);
    }
    const std::uint32_t r = pr.callback(g.kindProcs[slot], {message, at.seg, at.off, length});
    readEvent(pr, at, *event);
    return static_cast<std::uint16_t>(r);
}

template <std::size_t N>
std::uint16_t eventProc(const std::uint16_t message, SEQEVENT* event, const std::uint16_t length) {
    return eventProcOf(N, message, event, length);
}

template <std::size_t... N>
constexpr std::array<SEQEVENTPROC, sizeof...(N)> eventProcs(std::index_sequence<N...> /*slots*/) {
    return {&eventProc<N>...};
}

constexpr auto kEventProcs = eventProcs(std::make_index_sequence<kSlots>{});

} // namespace

void defineFiles101(Probe& p) {
    p.define("SEQLOADCAKEWALKFILE", [](Args& a, Probe& pr) -> std::uint32_t {
        const FarPtr name = a.ptr(); // (null: the "file" is the memory block)
        const std::string path = pr.mapPath(pr.mem.string(name));
        const std::uint16_t memory = a.word();
        const FarPtr fn = a.ptr();
        const Scoped s(glue().fileCb, fn);
        return SeqLoadCakewalkFile(name.null() ? nullptr : path.c_str(), memory, fn.null() ? nullptr : fileProc,
                                   a.dword());
    });
    p.define("SEQSAVECAKEWALKFILE", [](Args& a, Probe& pr) -> std::uint32_t {
        const HSEQ seq = a.word();
        const FarPtr name = a.ptr();
        const std::string path = pr.mapPath(pr.mem.string(name));
        Out<std::uint16_t> memory(pr, a.ptr()); // where the handle of a save into memory goes
        const FarPtr fn = a.ptr();
        const Scoped s(glue().fileCb, fn);
        return SeqSaveCakewalkFile(seq, name.null() ? nullptr : path.c_str(), memory.ptr(),
                                   fn.null() ? nullptr : fileProc, a.dword());
    });
    p.define("SEQLOADMIDIFILE", [](Args& a, Probe& pr) -> std::uint32_t {
        const FarPtr name = a.ptr();
        const std::string path = pr.mapPath(pr.mem.string(name));
        return SeqLoadMidiFile(name.null() ? nullptr : path.c_str(), a.word());
    });
    p.define("SEQSAVEMIDIFILE", [](Args& a, Probe& pr) -> std::uint32_t {
        const HSEQ seq = a.word();
        const FarPtr name = a.ptr();
        const std::string path = pr.mapPath(pr.mem.string(name));
        Out<std::uint16_t> memory(pr, a.ptr());
        return SeqSaveMidiFile(seq, name.null() ? nullptr : path.c_str(), memory.ptr());
    });

    // ---- the file the engine has open
    p.define("SEQIOSEEK", [](Args& a, Probe&) -> std::uint32_t {
        const std::uint16_t file = a.word();
        const auto offset = static_cast<std::int32_t>(a.dword());
        return SeqIOSeek(file, offset, a.word());
    });
    p.define("SEQIOREAD", [](Args& a, Probe& pr) -> std::uint32_t {
        const std::uint16_t file = a.word();
        const FarPtr to = a.ptr();
        const std::uint16_t n = a.word();
        return SeqIORead(file, pr.mem.at(to, n), n);
    });
    p.define("SEQIOWRITE", [](Args& a, Probe& pr) -> std::uint32_t {
        const std::uint16_t file = a.word();
        const FarPtr from = a.ptr();
        const std::uint16_t n = a.word();
        return SeqIOWrite(file, pr.mem.at(from, n), n);
    });

    // ---- kinds of string events
    p.define("SEQREGISTEREVENTKIND", [](Args& a, Probe& pr) -> std::uint32_t {
        // TTSSEQ keeps the name the program passes; libseq keeps a copy
        const std::string name = pr.mem.string(a.ptr());
        const FarPtr fn = a.ptr();
        Glue& g = glue();
        const std::size_t slot = g.kindSlot++ % kSlots;
        g.kindProcs[slot] = fn;
        return SeqRegisterEventKind(name.c_str(), fn.null() ? nullptr : kEventProcs[slot], a.dword());
    });
    p.define("SEQUNREGISTEREVENTKIND", [](Args& a, Probe& pr) -> std::uint32_t {
        return SeqUnregisterEventKind(pr.mem.string(a.ptr()).c_str());
    });
    p.define("SEQCALLEVENTPROC", [](Args& a, Probe& pr) -> std::uint32_t {
        const std::uint16_t message = a.word();
        const FarPtr at = a.ptr();
        const std::uint16_t length = a.word();
        SEQEVENT ev{};
        if (!readEvent(pr, at, ev)) {
            return 0;
        }
        Glue& g = glue();
        g.callerEvent = &ev;
        g.callerFar = at;
        const std::uint16_t r = SeqCallEventProc(message, &ev, length);
        g.callerEvent = nullptr;
        writeEvent(pr, at, ev);
        return r;
    });
}

} // namespace ttsrun
