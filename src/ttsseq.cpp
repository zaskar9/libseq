// libseq: the TTSSEQ.DLL 1.01 interface in C (include/libseq/ttsseq.h), over libseq::Engine.
#include "libseq/ttsseq.h"

#include "cplatform.hpp"
#include "libseq/engine.hpp"

#include <algorithm>
#include <cstring>
#include <fstream>
#include <iterator>
#include <memory>
#include <string>
#include <utility>
#include <vector>

using libseq::Engine;
using libseq::Event;
using libseq::Sequence;
using libseq::Stream;
using libseq::Tick;

namespace {

libseq::CPlatform& platform() {
    static libseq::CPlatform p;
    return p;
}

// ---- the one engine of the process

struct Instance {
    Engine engine;
    /// Where SeqCallEventProc's caller has the event: the procedure gets that pointer.
    SEQEVENT* callerEvent = nullptr;
};

std::unique_ptr<Instance>& slot() {
    static std::unique_ptr<Instance> instance;
    return instance;
}

Instance& instance() {
    std::unique_ptr<Instance>& s = slot();
    if (!s) {
        s = std::make_unique<Instance>();
        s->engine.setPlatform(platform().installed() ? &platform() : nullptr);
    }
    return *s;
}

Engine& engine() {
    return instance().engine;
}

Sequence* sequence(const HSEQ seq) {
    return engine().sequence(seq);
}

Stream* findStream(const HSTREAM h) {
    return engine().stream(h);
}

libseq::SysxBank* findBank(const HSYSXBANK h) {
    Sequence* s = sequence(libseq::seqOf(h));
    return s == nullptr ? nullptr : s->sysxBank(h);
}

// ---- conversions

Event fromC(const SEQEVENT& c) noexcept {
    Event e;
    e.time = Tick{c.time[0]} | (Tick{c.time[1]} << 8) | (Tick{c.time[2]} << 16);
    e.status = c.status;
    e.data1 = c.data1;
    e.data2 = c.data2;
    e.duration = c.duration;
    return e;
}

SEQEVENT toC(const Event& e) noexcept {
    SEQEVENT c{};
    c.time[0] = static_cast<std::uint8_t>(e.time & 0xffU);
    c.time[1] = static_cast<std::uint8_t>((e.time >> 8) & 0xffU);
    c.time[2] = static_cast<std::uint8_t>((e.time >> 16) & 0xffU);
    c.status = e.status;
    c.data1 = e.data1;
    c.data2 = e.data2;
    c.duration = e.duration;
    return c;
}

/// Writes a string and its 0.
void putString(char* to, const std::string& s) {
    if (to != nullptr) {
        std::memcpy(to, s.c_str(), s.size() + 1);
    }
}

std::string str(const char* s) {
    return s != nullptr ? std::string(s) : std::string();
}

template <typename T>
void put(T* to, const T v) {
    if (to != nullptr) {
        *to = v;
    }
}

std::int8_t keyByte(const std::int16_t key) {
    return static_cast<std::int8_t>(static_cast<std::uint16_t>(key) & 0xffU);
}

/// The key as the engine passes it: the signed byte, not sign-extended (0x00FD for 3 flats).
std::uint16_t keyWord(const libseq::MeterEntry& m) {
    return static_cast<std::uint8_t>(m.key);
}

std::uint32_t meterResult(const libseq::MeterEntry& m) {
    return (std::uint32_t{keyWord(m)} << 16) | m.meter();
}

void putMBT(std::uint16_t* m, std::uint16_t* b, std::uint16_t* t, const libseq::MBT& v) {
    put(m, v.measure);
    put(b, v.beat);
    put(t, v.tick);
}

libseq::StartProc startProc(const SEQSTARTPROC proc) {
    if (proc == nullptr) {
        return {};
    }
    return [proc](const std::uint16_t code, const std::uint16_t a, const std::uint16_t b) -> std::uint32_t {
        return proc(code, a, b);
    };
}

/// The memory blocks that stand in for Windows' global memory: what a save with no file name
/// writes into, and what a load with no file name reads. They are the program's: unloading the
/// engine leaves them.
std::map<std::uint16_t, std::vector<std::uint8_t>>& blocks() {
    static std::map<std::uint16_t, std::vector<std::uint8_t>> all;
    return all;
}

std::uint16_t newBlock(std::vector<std::uint8_t> bytes) {
    std::uint16_t h = 1;
    while (blocks().contains(h)) {
        ++h;
    }
    blocks().emplace(h, std::move(bytes));
    return h;
}

libseq::FileProc fileProc(const SEQFILEPROC proc, const std::uint32_t value) {
    if (proc == nullptr) {
        return {};
    }
    return [proc, value](const std::uint16_t code, const std::uint16_t word) -> std::uint32_t {
        return proc(code, word, value);
    };
}

} // namespace

extern "C" {

// NOLINTBEGIN(readability-identifier-naming)

uint16_t SeqGetVersion(void) {
    return Engine::kVersion;
}

uint16_t SeqOpen(uint16_t /*reserved1*/, uint16_t /*reserved2*/) {
    return engine().open() ? 1 : 0;
}

uint16_t SeqClose(void) {
    engine().close();
    return 1;
}

uint16_t SeqIdle(void) {
    return engine().idle();
}

HSEQ SeqCreateSeq(uint16_t /*reserved1*/, uint16_t /*reserved2*/) {
    return engine().createSequence();
}

uint16_t SeqDestroySeq(const HSEQ seq) {
    engine().destroySequence(seq);
    return 1;
}

uint16_t SeqSetSeqParam(const HSEQ seq, const uint16_t param, const int32_t value) {
    return engine().setSeqParam(seq, param, value) ? 1 : 0;
}

int32_t SeqGetSeqParam(const HSEQ seq, const uint16_t param) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->param(param);
}

HSTREAM SeqCreateStream(const HSEQ seq, uint16_t /*reserved1*/, uint16_t /*reserved2*/) {
    Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->createStream().handle();
}

uint16_t SeqDestroyStream(const HSTREAM stream) {
    return engine().destroyStream(stream) ? 1 : 0;
}

uint16_t SeqEnumStreams(const HSEQ seq, const SEQENUMPROC proc, const uint32_t value) {
    if (proc != nullptr) {
        // sequence 0 stands for every sequence there is; a sequence that is not there has no
        // streams, and the last call still comes (suite nohandle)
        const HSEQ first = seq == 0 ? 1 : seq;
        const HSEQ last = seq == 0 ? libseq::Engine::kMaxSequences : seq;
        for (HSEQ h = first; h <= last && h != 0; ++h) {
            // by stream number, each step with the streams as they are then: the callback may
            // destroy and create streams (suite enumcb)
            for (unsigned id = 0; id < 256 && sequence(h) != nullptr; ++id) {
                const libseq::StreamHandle handle = libseq::makeStreamHandle(h, static_cast<std::uint8_t>(id));
                if (sequence(h)->stream(handle) != nullptr) {
                    proc(h, handle, value);
                }
            }
        }
        proc(0, 0, value);
    }
    return 1;
}

uint16_t SeqRegisterEventKind(const char* name, const SEQEVENTPROC proc, const uint32_t flags) {
    return engine().registerEventKind(
        str(name),
        [proc](const std::uint16_t message, Event& ev, const std::uint16_t length) -> std::uint32_t {
            if (proc == nullptr) {
                return 0;
            }
            // the event where the caller of SeqCallEventProc has it, otherwise a copy of its own
            Instance& in = instance();
            SEQEVENT local = toC(ev);
            SEQEVENT* at = in.callerEvent != nullptr ? in.callerEvent : &local;
            in.callerEvent = nullptr;
            *at = toC(ev);
            const std::uint16_t r = proc(message, at, length);
            ev = fromC(*at);
            return r;
        },
        flags);
}

uint16_t SeqUnregisterEventKind(const char* name) {
    return engine().unregisterEventKind(str(name)) ? 1 : 0;
}

uint16_t SeqCallEventProc(const uint16_t message, SEQEVENT* event, const uint16_t length) {
    if (event == nullptr) {
        return 0;
    }
    Instance& in = instance();
    Event ev = fromC(*event);
    in.callerEvent = event;
    const std::uint32_t r = in.engine.callEventProc(message, ev, length);
    in.callerEvent = nullptr;
    *event = toC(ev);
    return static_cast<std::uint16_t>(r & 0xffffU);
}

uint32_t SeqStreamLen(const HSTREAM stream) {
    const Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->events().size());
}

uint32_t SeqStreamDur(const HSTREAM stream) {
    const Stream* s = findStream(stream);
    return s == nullptr ? 0 : s->duration();
}

uint32_t SeqEvtAtTimeGE(const HSTREAM stream, const uint32_t tick) {
    const Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->indexAtOrAfter(tick));
}

uint32_t SeqEvtAtTimeGT(const HSTREAM stream, const uint32_t tick) {
    const Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->indexAfter(tick));
}

uint16_t SeqMeasHasEvts(const HSTREAM stream, const uint16_t measure) {
    const Stream* s = findStream(stream);
    const Sequence* q = sequence(libseq::seqOf(stream));
    if (s == nullptr || q == nullptr) {
        return 0;
    }
    const Tick from = q->meterMap.toTick(measure, 1, 0, q->ppq);
    const Tick to = q->meterMap.toTick(static_cast<std::uint16_t>(measure + 1), 1, 0, q->ppq);
    return s->hasEventsIn(from, to) ? 1 : 0;
}

uint32_t SeqTell(const HSTREAM stream) {
    const Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->cursor);
}

uint16_t SeqEos(const HSTREAM stream) {
    const Stream* s = findStream(stream);
    return s == nullptr || s->cursor >= s->events().size() ? 1 : 0;
}

uint32_t SeqSeek(const HSTREAM stream, const uint16_t origin, const uint32_t offset) {
    Stream* s = findStream(stream);
    if (s == nullptr) {
        return 0;
    }
    const auto count = static_cast<std::uint32_t>(s->events().size());
    std::uint32_t index = offset;
    if (origin == 1) {
        index = static_cast<std::uint32_t>(s->cursor) + offset; // (wraps: 0xFFFFFFFF is one back)
    } else if (origin == 2) {
        index = count - std::min(offset, count);
    }
    // (any other origin: 1.01 takes the offset as it is, also past the end)
    s->cursor = std::min(index, count);
    return static_cast<std::uint32_t>(s->cursor);
}

uint16_t SeqNxtEvt(const HSTREAM stream) {
    Stream* s = findStream(stream);
    if (s == nullptr || s->cursor >= s->events().size()) {
        return 0;
    }
    ++s->cursor;
    return s->cursor < s->events().size() ? 1 : 0;
}

uint16_t SeqGetEvt(const HSTREAM stream, SEQEVENT* event) {
    const Stream* s = findStream(stream);
    if (s == nullptr || event == nullptr || s->cursor >= s->events().size()) {
        return 0;
    }
    *event = toC(s->events()[s->cursor]);
    return 1;
}

uint16_t SeqGetEvtCopy(const HSTREAM stream, SEQEVENT* event) {
    if (event == nullptr) {
        return 0;
    }
    Event copy;
    if (findStream(stream) == nullptr || findStream(stream)->cursor >= findStream(stream)->events().size()) {
        return 0;
    }
    // (the buffer gets the copy also when the program's procedure refuses it)
    const bool ok = engine().eventCopy(stream, copy);
    *event = toC(copy);
    return ok ? 1 : 0;
}

uint16_t SeqPutEvt(const HSTREAM stream, const SEQEVENT* event) {
    Stream* s = findStream(stream);
    return s != nullptr && event != nullptr && s->put(fromC(*event)) ? 1 : 0;
}

uint16_t SeqInsEvt(const HSTREAM stream, const SEQEVENT* event) {
    Stream* s = findStream(stream);
    if (s == nullptr || event == nullptr) {
        return 0;
    }
    s->insert(fromC(*event));
    return 1;
}

uint16_t SeqDelEvt(const HSTREAM stream) {
    Stream* s = findStream(stream);
    return s != nullptr && engine().deleteEvent(*s) ? 1 : 0;
}

uint32_t SeqMoveEvt(const HSTREAM stream, const uint32_t tick) {
    Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->move(tick));
}

HSTREAM SeqCloneStream(const HSEQ seq, const HSTREAM stream, const uint16_t copyParams) {
    return engine().cloneStream(seq, stream, copyParams != 0);
}

HSTREAM SeqAdoptStream(const HSEQ seq, const HSTREAM stream) {
    return engine().adoptStream(seq, stream);
}

HSTREAM SeqMergeStreams(const HSEQ seq, const HSTREAM a, const uint16_t destroyA, const HSTREAM b,
                        const uint16_t destroyB, const uint32_t offset) {
    return engine().mergeStreams(seq, a, destroyA != 0, b, destroyB != 0, offset);
}

uint16_t SeqInsertRange(const HSTREAM dst, const uint32_t index, const HSTREAM src) {
    return engine().insertRange(dst, index, src) ? 1 : 0;
}

uint32_t SeqDeleteRange(const HSTREAM stream, const uint32_t first, const uint32_t end) {
    Stream* s = findStream(stream);
    if (s == nullptr) {
        return 0;
    }
    // AX as the engine leaves it: the first index when the range is empty, the length when
    // nothing changes, else 1
    switch (engine().deleteRange(*s, first, end)) {
    case Stream::RangeResult::Empty:
        return first & 0xffffU;
    case Stream::RangeResult::Unchanged:
        return static_cast<std::uint32_t>(s->events().size()) & 0xffffU;
    case Stream::RangeResult::Done:
        break;
    }
    return 1;
}

uint32_t SeqDisplaceEarlier(const HSTREAM stream, const uint32_t from, const uint32_t amount) {
    Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->displaceEarlier(from, amount));
}

uint32_t SeqDisplaceLater(const HSTREAM stream, const uint32_t from, const uint32_t amount) {
    Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->displaceLater(from, amount));
}

uint32_t SeqTemporalSort(const HSTREAM stream) {
    Stream* s = findStream(stream);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->sort());
}

uint16_t SeqSetStreamParam(const HSTREAM stream, const uint16_t param, const int32_t value) {
    return engine().setStreamParam(stream, param, value) ? 1 : 0;
}

int32_t SeqGetStreamParam(const HSTREAM stream, const uint16_t param) {
    const Stream* s = findStream(stream);
    return s == nullptr ? 0 : s->param(param);
}

uint16_t SeqGetStreamAllParams(const HSTREAM stream, uint8_t* buffer) {
    const Stream* s = findStream(stream);
    if (s == nullptr || buffer == nullptr) {
        return 0;
    }
    // the record's first word is the caller's size: too small, and only the size comes back
    constexpr unsigned kSize = 22;
    if ((buffer[0] | (static_cast<unsigned>(buffer[1]) << 8U)) < kSize) {
        buffer[0] = kSize;
        buffer[1] = 0;
        return kSize;
    }
    s->allParams(buffer);
    return kSize;
}

uint16_t SeqSetStreamName(const HSTREAM stream, const char* name) {
    Stream* s = findStream(stream);
    if (s == nullptr) {
        return 0;
    }
    // an empty name takes the name away and answers 0 (suite nameless)
    const std::string text = str(name);
    if (text.empty()) {
        s->clearName();
        return 0;
    }
    s->setName(text);
    return 1;
}

uint16_t SeqGetStreamName(const HSTREAM stream, char* buffer, const uint16_t size) {
    const Stream* s = findStream(stream);
    if (s == nullptr || buffer == nullptr || size == 0) {
        return 0;
    }
    const std::size_t n = std::min<std::size_t>(s->name().size(), size - 1U);
    std::memcpy(buffer, s->name().data(), n);
    buffer[n] = 0;
    return s->named() ? 1 : 0; // (a stream that was never given a name: an empty string and 0)
}

uint16_t SeqGetMaxPPQ(void) {
    return libseq::kMaxPpq;
}

uint16_t SeqSetPPQ(const HSEQ seq, const uint16_t ppq) {
    return engine().setPpq(seq, ppq) ? 1 : 0;
}

uint32_t SeqRescaleTime(const uint32_t time, const uint16_t fromPpq, const uint16_t toPpq) {
    return libseq::rescaleTime(time, fromPpq, toPpq);
}

uint16_t SeqGetPPQ(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->ppq;
}

uint16_t SeqGetMinTempo(void) {
    return libseq::kMinTempo;
}

uint16_t SeqGetMaxTempo(void) {
    return libseq::kMaxTempo;
}

uint16_t SeqClearTempoMap(const HSEQ seq, const uint16_t tempo) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    s->tempoMap.clear(tempo);
    engine().tempoSet(seq, tempo);
    return 1;
}

uint16_t SeqRecalcTempoMap(const HSEQ seq) {
    Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint16_t>(s->tempoMap.recalc());
}

uint16_t SeqGetTempoMapLen(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint16_t>(s->tempoMap.size());
}

uint16_t SeqTempoIxByTick(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint16_t>(s->tempoMap.indexAt(tick));
}

uint16_t SeqGetTempoAtIx(const HSEQ seq, const uint16_t index, uint32_t* tick) {
    const Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->tempoMap.size()) {
        return 0xffff;
    }
    put(tick, s->tempoMap.entries()[index].tick);
    return s->tempoMap.entries()[index].tempo;
}

uint16_t SeqGetTempo(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->tempoMap.tempoAt(tick);
}

uint16_t SeqSetTempo(const HSEQ seq, const uint32_t tick, const uint16_t tempo) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    s->tempoMap.set(tick, tempo);
    engine().tempoSet(seq, tempo);
    return 1;
}

uint16_t SeqInsTempo(const HSEQ seq, const uint32_t tick, const uint16_t tempo) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    // during its playback a map cannot grow for the first time
    const libseq::TempoMap& m = s->tempoMap;
    const bool adds = std::ranges::none_of(m.entries(), [tick](const libseq::TempoEntry& e) { return e.tick == tick; });
    if (adds && m.size() >= libseq::TempoMap::kRoom && !m.grown() && engine().plays(*s)) {
        return 0;
    }
    s->tempoMap.insert(tick, tempo);
    return 1;
}

uint16_t SeqDelTempo(const HSEQ seq, const uint32_t tick) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    s->tempoMap.remove(tick);
    return 1;
}

uint16_t SeqEnumTempos(const HSEQ seq, const uint32_t from, const uint32_t thru, const SEQENUMTEMPOPROC proc,
                       const uint32_t value) {
    const Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    if (proc != nullptr) {
        // each entry's elapsed time (microseconds times the ppq, 32 bits of it), then (0, 0)
        // each step reads the map as it is then: the callback may change it (suite enumcb)
        for (std::size_t i = 0;; ++i) {
            const Sequence* now = sequence(seq);
            if (now == nullptr || i >= now->tempoMap.enumCount(from, thru)) {
                break;
            }
            proc(static_cast<std::uint32_t>(now->tempoMap.entries()[i].elapsed), value);
        }
        proc(0, 0);
    }
    return 1;
}

uint16_t SeqTempoCopy(const HSEQ src, const HSEQ clip, const uint32_t from, const uint32_t thru, const uint16_t cut,
                      const uint16_t closeUp, uint16_t* flag) {
    Sequence* s = sequence(src);
    Sequence* c = clip == 0 ? nullptr : sequence(clip);
    if (clip == 0 && cut == 0) {
        return 1; // nothing to do
    }
    if (s == nullptr || (clip != 0 && c == nullptr)) {
        return 0;
    }
    const bool found = s->tempoMap.hasIn(from, thru);
    if (c != nullptr) {
        c->tempoMap.copyFrom(s->tempoMap, from, thru);
    }
    if (cut != 0) {
        s->tempoMap.cut(from, thru, closeUp != 0);
    }
    if (found) {
        put<std::uint16_t>(flag, 1);
    }
    return 1;
}

uint16_t SeqTempoPaste(const HSEQ clip, const HSEQ dst, const uint32_t at, const uint32_t length, const uint16_t reps,
                       const uint16_t slide) {
    const Sequence* c = sequence(clip);
    Sequence* d = sequence(dst);
    if (c == nullptr || d == nullptr) {
        return 0;
    }
    // during its playback a map cannot grow for the first time: the paste stops at the entry
    // there is no room for, and returns 0
    const bool bound = !d->tempoMap.grown() && engine().plays(*d);
    return d->tempoMap.paste(c->tempoMap, at, length, reps, slide != 0,
                             bound ? libseq::TempoMap::kRoom : static_cast<std::size_t>(-1))
               ? 1
               : 0;
}

uint16_t SeqSwapTempoMaps(const HSEQ a, const HSEQ b) {
    Sequence* x = sequence(a);
    Sequence* y = sequence(b);
    if (x != nullptr && y != nullptr) {
        std::swap(x->tempoMap, y->tempoMap);
    }
    return 0;
}

uint16_t SeqSetFps(const HSEQ seq, const uint16_t fps) {
    return engine().setFrameRate(seq, fps) ? 1 : 0;
}

uint16_t SeqGetFps(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->fps;
}

uint16_t SeqSetFrameOfs(const HSEQ seq, const uint32_t frames) {
    return engine().setFrameOffset(seq, frames) ? 1 : 0;
}

uint32_t SeqGetFrameOfs(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->frameOffset;
}

uint32_t SeqTick2Frame(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->tickToFrame(tick);
}

uint32_t SeqFrame2TickRndOpt(const HSEQ seq, const uint32_t frame, const uint16_t option) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->frameToTick(frame, option != 0);
}

uint32_t SeqFrame2HMSF(const HSEQ seq, const uint32_t frame, uint16_t* hours, uint16_t* minutes, uint16_t* seconds,
                       uint16_t* frames) {
    const Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    const libseq::HMSF t = libseq::framesToHMSF(frame, s->fps);
    put(hours, t.hours);
    put(minutes, t.minutes);
    put(seconds, t.seconds);
    put(frames, t.frames);
    return t.hours;
}

uint32_t SeqHMSF2Frame(const HSEQ seq, const uint16_t hours, const uint16_t minutes, const uint16_t seconds,
                       const uint16_t frames, const uint16_t notBeforeOffset) {
    const Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    libseq::HMSF t;
    t.hours = hours;
    t.minutes = minutes;
    t.seconds = seconds;
    t.frames = frames;
    const std::uint32_t frame = libseq::hmsfToFrames(t, s->fps);
    // (a time before the frame offset gives the offset, when the caller asks for that)
    return notBeforeOffset != 0 && frame < s->frameOffset ? s->frameOffset : frame;
}

char* SeqTick2HMSFStr(const HSEQ seq, const uint32_t tick, char* buffer) {
    const Sequence* s = sequence(seq);
    if (s != nullptr) {
        putString(buffer, libseq::formatHMSF(libseq::framesToHMSF(s->tickToFrame(tick), s->fps)));
    }
    return buffer;
}

uint16_t SeqHMSFStr2HMSF(const char* string, uint16_t* hours, uint16_t* minutes, uint16_t* seconds, uint16_t* frames) {
    const libseq::HMSF t = libseq::parseHMSF(str(string));
    put(hours, t.hours);
    put(minutes, t.minutes);
    put(seconds, t.seconds);
    put(frames, t.frames);
    return 1;
}

uint16_t SeqHMSFStr2MBT(const HSEQ seq, const char* string, uint16_t* measure, uint16_t* beat, uint16_t* tick) {
    const Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    const Tick t = s->frameToTick(libseq::hmsfToFrames(libseq::parseHMSF(str(string)), s->fps), false);
    putMBT(measure, beat, tick, s->meterMap.toMBT(t, s->ppq));
    return 1;
}

uint16_t SeqGetTempoRatio(const HSEQ seq, const uint16_t index) {
    const Sequence* s = sequence(seq);
    return s == nullptr || index >= s->tempoRatios.size() ? 0 : s->tempoRatios.at(index);
}

uint16_t SeqSetTempoRatio(const HSEQ seq, const uint16_t index, const uint16_t ratio) {
    Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->tempoRatios.size()) {
        return 0;
    }
    s->tempoRatios.at(index) = ratio;
    return 1;
}

uint16_t SeqSelectTempoRatio(const HSEQ seq, const uint16_t index) {
    Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->tempoRatios.size()) {
        return 0;
    }
    s->tempoRatio = index;
    engine().ratioSelected(s->tempoRatios.at(index));
    return 1;
}

uint16_t SeqWhichTempoRatio(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->tempoRatio;
}

char* SeqTempoRatio2Str(const uint16_t ratio, char* buffer) {
    putString(buffer, libseq::tempoRatioString(ratio));
    return buffer;
}

uint16_t SeqClearMeterMap(const HSEQ seq, const int16_t key, const uint16_t meter) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    s->meterMap.clear(keyByte(key), meter);
    return 1;
}

uint16_t SeqRecalcMeterMap(const HSEQ seq) {
    Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint16_t>(s->meterMap.recalc(s->ppq));
}

uint16_t SeqGetMeterMapLen(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint16_t>(s->meterMap.size());
}

uint16_t SeqMeterIxByTick(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint16_t>(s->meterMap.indexAtTick(tick));
}

uint32_t SeqGetMeterAtIx(const HSEQ seq, const uint16_t index, uint16_t* measure) {
    const Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->meterMap.size()) {
        return 0xffffffff;
    }
    const libseq::MeterEntry& m = s->meterMap.entries()[index];
    put(measure, static_cast<std::uint16_t>(m.measure + 1));
    return meterResult(m);
}

uint32_t SeqGetMeter(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : meterResult(s->meterMap.entries()[s->meterMap.indexAtTick(tick)]);
}

uint16_t SeqSetMeter(const HSEQ seq, const uint32_t tick, const int16_t key, const uint16_t meter) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    s->meterMap.set(tick, keyByte(key), meter, s->ppq);
    return 1;
}

uint16_t SeqInsMeter(const HSEQ seq, const uint16_t measure, const int16_t key, const uint16_t meter) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    const libseq::MeterMap& m = s->meterMap;
    const bool adds =
        std::ranges::none_of(m.entries(), [measure](const libseq::MeterEntry& e) { return e.measure + 1U == measure; });
    if (adds && m.size() >= libseq::MeterMap::kRoom && !m.grown() && engine().plays(*s)) {
        return 0; // as SeqInsTempo
    }
    s->meterMap.insert(measure, keyByte(key), meter, s->ppq);
    return 1;
}

uint16_t SeqDelMeter(const HSEQ seq, const uint16_t measure) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    s->meterMap.remove(measure);
    return 1;
}

uint16_t SeqEnumMeters(const HSEQ seq, const uint16_t from, const uint16_t thru, const SEQENUMMETERPROC proc,
                       const uint32_t value) {
    const Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    if (proc != nullptr) {
        for (std::size_t i = 0;; ++i) {
            const Sequence* now = sequence(seq);
            if (now == nullptr || i >= now->meterMap.enumCount(from, thru)) {
                break;
            }
            const libseq::MeterEntry m = now->meterMap.entries()[i];
            proc(keyWord(m), m.meter(), value);
        }
        proc(0, 0, 0);
    }
    return 1;
}

uint16_t SeqMeterCopy(const HSEQ src, const HSEQ clip, const uint16_t from, const uint16_t thru, const uint16_t cut,
                      const uint16_t closeUp, uint16_t* flag) {
    Sequence* s = sequence(src);
    Sequence* c = clip == 0 ? nullptr : sequence(clip);
    if (from == 0 || thru == 0 || from > thru || s == nullptr || (clip != 0 && c == nullptr)) {
        return 0;
    }
    if (clip == 0 && cut == 0) {
        return 1; // nothing to do
    }
    const bool found = s->meterMap.hasIn(from, thru);
    if (c != nullptr) {
        c->meterMap.copyFrom(s->meterMap, from, thru, s->ppq);
    }
    if (cut != 0) {
        s->meterMap.cut(from, thru, closeUp != 0, s->ppq);
    }
    if (found) {
        put<std::uint16_t>(flag, 1);
    }
    return 1;
}

uint16_t SeqMeterPaste(const HSEQ clip, const HSEQ dst, const uint16_t measure, const uint16_t length,
                       const uint16_t reps, const uint16_t slide) {
    const Sequence* c = sequence(clip);
    Sequence* d = sequence(dst);
    if (c == nullptr || d == nullptr) {
        return 0;
    }
    const bool bound = !d->meterMap.grown() && engine().plays(*d); // as SeqTempoPaste
    return d->meterMap.paste(c->meterMap, measure, length, reps, slide != 0, d->ppq,
                             bound ? libseq::MeterMap::kRoom : static_cast<std::size_t>(-1))
               ? 1
               : 0;
}

uint16_t SeqSwapMeterMaps(const HSEQ a, const HSEQ b) {
    Sequence* x = sequence(a);
    Sequence* y = sequence(b);
    if (x != nullptr && y != nullptr) {
        std::swap(x->meterMap, y->meterMap);
    }
    return 0;
}

uint32_t SeqMBT2Tick(const HSEQ seq, const uint16_t measure, const uint16_t beat, const uint16_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->meterMap.toTick(measure, beat, tick, s->ppq);
}

uint32_t SeqTick2MBT(const HSEQ seq, const uint32_t tick, uint16_t* measure, uint16_t* beat, uint16_t* ticks) {
    const Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    const libseq::MBT v = s->meterMap.toMBT(tick, s->ppq);
    putMBT(measure, beat, ticks, v);
    return v.tick;
}

uint16_t SeqTick2Meas(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->meterMap.toMBT(tick, s->ppq).measure;
}

char* SeqTick2MBTStr(const HSEQ seq, const uint32_t tick, char* buffer, const uint16_t flag) {
    const Sequence* s = sequence(seq);
    if (s != nullptr) {
        putString(buffer, libseq::formatMBT(s->meterMap.toMBT(tick, s->ppq), flag != 0));
    }
    return buffer;
}

uint16_t SeqMBTStr2MBT(const HSEQ seq, const char* string, uint16_t* measure, uint16_t* beat, uint16_t* tick) {
    const Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    putMBT(measure, beat, tick, libseq::parseMBT(str(string)));
    return 1;
}

uint32_t SeqTickNextMeas(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->meterMap.nextMeasure(tick, s->ppq);
}

uint32_t SeqTickPrevMeas(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->meterMap.prevMeasure(tick, s->ppq);
}

uint32_t SeqTickNextBeat(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->meterMap.nextBeat(tick, s->ppq);
}

uint32_t SeqTickPrevBeat(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->meterMap.prevBeat(tick, s->ppq);
}

uint16_t SeqSetPlayingSeq(const HSEQ seq) {
    return engine().setPlayingSeq(seq) ? 1 : 0;
}

uint16_t SeqSetStandbySeq(const HSEQ seq) {
    return engine().setStandbySeq(seq) ? 1 : 0;
}

uint16_t SeqSetSrcClock(const uint16_t source) {
    return engine().setSrcClock(source) ? 1 : 0;
}

uint16_t SeqGetSrcClock(void) {
    return engine().srcClock();
}

uint16_t SeqPlayStart(const SEQSTARTPROC proc) {
    return engine().playStart(startProc(proc)) ? 1 : 0;
}

uint16_t SeqPlayStop(void) {
    return engine().playStop() ? 1 : 0;
}

uint16_t SeqRecordStart(const HSTREAM target, const uint32_t in, const uint32_t out, const SEQSTARTPROC proc) {
    return engine().recordStart(target, in, out, startProc(proc)) ? 1 : 0;
}

uint16_t SeqRecordStop(void) {
    return engine().recordStop() ? 1 : 0;
}

uint16_t SeqRecordCleanup(const HSEQ seq, const uint16_t keep, const uint16_t byChannel, HSTREAM* stream) {
    if (stream == nullptr) {
        return 0;
    }
    if (byChannel != 0) {
        // (the pointer is a table of 16 handles, one for each channel)
        return engine().recordCleanupByChannel(seq, keep != 0, std::span<HSTREAM, 16>(stream, 16)) ? 1 : 0;
    }
    return engine().recordCleanup(seq, keep != 0, *stream) ? 1 : 0;
}

uint16_t SeqExpired(void) {
    return engine().expired() ? 1 : 0;
}

uint32_t SeqRewind(const HSEQ seq) {
    return engine().rewind(seq);
}

uint32_t SeqSetNow(const HSEQ seq, const uint32_t tick) {
    return engine().setNow(seq, tick);
}

uint32_t SeqGetNow(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->now;
}

uint32_t SeqGetEnd(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->end();
}

uint32_t SeqSetDur(const HSEQ seq, const uint32_t ticks) {
    Sequence* s = sequence(seq);
    if (s != nullptr) {
        s->dur = ticks;
    }
    return ticks;
}

uint32_t SeqGetDur(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->dur;
}

HSTREAM SeqStepRecSetup(const HSEQ seq, void* hwnd) {
    return engine().stepRecSetup(seq, [hwnd](const libseq::StreamHandle stream, const std::uint32_t count) {
        // the message's first word is the stream that collects the take
        platform().postMessage(hwnd, 0x0464, stream, count);
    });
}

void SeqStepRecParams(const uint32_t position, const uint16_t duration, const uint16_t velocity) {
    engine().stepRecParams(position, duration, velocity);
}

uint16_t SeqRecordEvent(const SEQEVENT* event) {
    return event != nullptr && engine().recordEvent(fromC(*event)) ? 1 : 0;
}

uint32_t SeqRecCount(void) {
    return engine().recCount();
}

uint32_t SeqSetRecCount(const uint32_t count) {
    return engine().setRecCount(count);
}

uint32_t SeqStepRecTerm(void) {
    return engine().stepRecTerm();
}

uint16_t SeqTxMidiMsg(const uint16_t port, const uint16_t channel, const uint16_t status, const uint16_t data1,
                      const uint16_t data2) {
    return engine().txMidiMsg(port, channel, status, data1, data2) ? 1 : 0;
}

HSYSXBANK SeqCreateSysxBank(const HSEQ seq) {
    Sequence* s = sequence(seq);
    return s == nullptr ? 0 : s->createSysxBank();
}

uint16_t SeqDestroySysxBank(const HSYSXBANK bank) {
    Sequence* s = sequence(libseq::seqOf(bank));
    return s != nullptr && s->sysxBanks.erase(libseq::idOf(bank)) == 1 ? 1 : 0;
}

uint16_t SeqEmptySysxBank(const HSYSXBANK bank) {
    libseq::SysxBank* b = findBank(bank);
    if (b == nullptr) {
        return 0;
    }
    b->data.clear();
    return 1;
}

uint16_t SeqEnumSysxBanks(const HSEQ seq, const SEQENUMPROC proc, const uint32_t value) {
    if (proc != nullptr) {
        // as SeqEnumStreams: sequence 0 is every sequence, one that is not there has no banks
        const HSEQ first = seq == 0 ? 1 : seq;
        const HSEQ last = seq == 0 ? libseq::Engine::kMaxSequences : seq;
        for (HSEQ h = first; h <= last && h != 0; ++h) {
            for (unsigned id = 0; id < 256 && sequence(h) != nullptr; ++id) {
                if (sequence(h)->sysxBanks.contains(static_cast<std::uint8_t>(id))) {
                    proc(h, libseq::makeStreamHandle(h, static_cast<std::uint8_t>(id)), value);
                }
            }
        }
        proc(0, 0, value);
    }
    return 1;
}

uint16_t SeqSetSysxBankParam(const HSYSXBANK bank, const uint16_t param, const int32_t value) {
    libseq::SysxBank* b = findBank(bank);
    return b != nullptr && b->setParam(param, value) ? 1 : 0;
}

int32_t SeqGetSysxBankParam(const HSYSXBANK bank, const uint16_t param) {
    const libseq::SysxBank* b = findBank(bank);
    return b == nullptr ? 0 : b->param(param);
}

uint16_t SeqSetSysxBankName(const HSYSXBANK bank, const char* name) {
    libseq::SysxBank* b = findBank(bank);
    if (b == nullptr) {
        return 0;
    }
    b->name = str(name);
    return 1;
}

uint16_t SeqGetSysxBankName(const HSYSXBANK bank, char* buffer, const uint16_t size) {
    const libseq::SysxBank* b = findBank(bank);
    if (b == nullptr) {
        // one of the functions that test the bank: no bank, an empty name (suite nohandle)
        if (buffer != nullptr) {
            *buffer = '\0';
        }
        return 0;
    }
    if (size == 0) {
        return 0;
    }
    // as much of the name as fits; 1 when all of a name did
    putString(buffer, b->name.substr(0, std::min<std::size_t>(b->name.size(), size - 1U)));
    return !b->name.empty() && b->name.size() < size ? 1 : 0;
}

uint32_t SeqGetSysxBankLen(const HSYSXBANK bank) {
    const libseq::SysxBank* b = findBank(bank);
    return b == nullptr ? 0 : static_cast<std::uint32_t>(b->data.size());
}

uint32_t SeqGetSysxAscLen(const HSYSXBANK bank, const uint16_t bytesPerLine) {
    const libseq::SysxBank* b = findBank(bank);
    // with 0 bytes per line TTSSEQ divides by zero
    if (b == nullptr || bytesPerLine == 0) {
        return 0;
    }
    return static_cast<std::uint32_t>(libseq::sysxToText(b->data, bytesPerLine).size() + 1);
}

uint32_t SeqSysxBin2Asc(const HSYSXBANK bank, char* buffer, const uint16_t bytesPerLine) {
    const libseq::SysxBank* b = findBank(bank);
    // an empty bank leaves the buffer as it is
    if (b == nullptr || bytesPerLine == 0 || b->data.empty()) {
        return 0;
    }
    putString(buffer, libseq::sysxToText(b->data, bytesPerLine));
    return static_cast<std::uint32_t>(b->data.size());
}

uint16_t SeqSysxAsc2Bin(const HSYSXBANK bank, const char* text, uint32_t* position) {
    if (bank == 0) {
        return 3; // (the result 1.01 also gives when it has no room to work in)
    }
    libseq::SysxBank* b = findBank(bank);
    if (b == nullptr) {
        return 0;
    }
    libseq::SysxParse r = libseq::sysxFromText(str(text));
    if (r.result == libseq::SysxParse::Ok) {
        b->data = std::move(r.data);
    } else if (r.result == libseq::SysxParse::NotHex) {
        put(position, static_cast<std::uint32_t>(r.position));
    }
    return static_cast<std::uint16_t>(r.result);
}

// The file error of the two bank functions (suite nohandle): 0 when it worked, 3 for a bank the
// engine does not hold, 7 for a file that cannot be opened.
uint16_t SeqSaveSysxBank(const HSYSXBANK bank, const char* file) {
    const libseq::SysxBank* b = findBank(bank);
    if (b == nullptr) {
        engine().setFileError(3);
        return 0;
    }
    std::ofstream f;
    if (file != nullptr) {
        f.open(file, std::ios::binary);
    }
    if (!f.is_open()) {
        engine().setFileError(7);
        return 0;
    }
    const std::string bytes(b->data.begin(), b->data.end());
    f << bytes;
    engine().setFileError(0);
    return f ? 1 : 0;
}

uint16_t SeqLoadSysxBank(const HSYSXBANK bank, const char* file) {
    libseq::SysxBank* b = findBank(bank);
    if (b == nullptr) {
        engine().setFileError(3);
        return 0;
    }
    std::ifstream f;
    if (file != nullptr) {
        f.open(file, std::ios::binary);
    }
    if (!f.is_open()) {
        engine().setFileError(7);
        return 0;
    }
    b->data.assign(std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>());
    engine().setFileError(0);
    return 1;
}

uint16_t SeqSendSysxBank(const HSYSXBANK bank, const SEQSYSXSENDPROC proc) {
    if (proc == nullptr) {
        return engine().sendSysxBank(bank) ? 1 : 0;
    }
    return engine().sendSysxBank(bank, [proc](const std::uint32_t sent) -> std::uint32_t { return proc(sent); }) ? 1
                                                                                                                 : 0;
}

int16_t SeqReceiveSysxBank(const HSYSXBANK bank, const SEQSYSXRECEIVEPROC proc, const uint8_t* /*request*/,
                           uint16_t /*requestLength*/) {
    // (1.01 sends the request to port 0xFFFF, which no machine has: it never goes out)
    if (bank == 0 || proc == nullptr) {
        return -3; // the first thing 1.01 tests, before it looks at the ports
    }
    return engine().receiveSysxBank(bank,
                                    [proc](const std::uint32_t received, const std::uint32_t free) -> std::uint32_t {
                                        return proc != nullptr ? proc(received, free) : 0U;
                                    });
}

HSEQ SeqLoadCakewalkFile(const char* file, const uint16_t memory, const SEQFILEPROC proc, const uint32_t value) {
    if (file != nullptr) {
        return engine().loadCakewalkFile(str(file), fileProc(proc, value));
    }
    // no file name: the "file" is the memory block
    const auto found = blocks().find(memory);
    if (found == blocks().end()) {
        engine().setFileError(7);
        return 0;
    }
    return engine().loadCakewalkMemory(found->second, fileProc(proc, value));
}

uint16_t SeqSaveCakewalkFile(const HSEQ seq, const char* file, uint16_t* memory, const SEQFILEPROC proc,
                             const uint32_t value) {
    if (file != nullptr || seq == 0) {
        return engine().saveCakewalkFile(seq, str(file), fileProc(proc, value)) ? 1 : 0;
    }
    if (memory == nullptr) {
        return 0; // (1.01 writes the handle through the null pointer)
    }
    std::vector<std::uint8_t> out;
    const bool ok = engine().saveCakewalkMemory(seq, out, fileProc(proc, value));
    *memory = ok ? newBlock(std::move(out)) : 0;
    return ok ? 1 : 0;
}

HSEQ SeqLoadMidiFile(const char* file, const uint16_t memory) {
    if (file != nullptr) {
        return engine().loadMidiFile(str(file));
    }
    const auto found = blocks().find(memory);
    if (found == blocks().end()) {
        engine().setFileError(7);
        return 0;
    }
    return engine().loadMidiMemory(found->second);
}

uint16_t SeqSaveMidiFile(const HSEQ seq, const char* file, uint16_t* memory) {
    if (file != nullptr || seq == 0) {
        return engine().saveMidiFile(seq, str(file)) ? 1 : 0;
    }
    if (memory == nullptr) {
        return 0;
    }
    std::vector<std::uint8_t> out;
    const bool ok = engine().saveMidiMemory(seq, out);
    *memory = ok ? newBlock(std::move(out)) : 0;
    return ok ? 1 : 0;
}

uint32_t SeqIOSeek(uint16_t /*file*/, const int32_t offset, const uint16_t origin) {
    return engine().ioSeek(offset, origin);
}

uint16_t SeqIOWrite(uint16_t /*file*/, const void* buffer, const uint16_t count) {
    return buffer == nullptr
               ? 0
               : static_cast<std::uint16_t>(engine().ioWrite(static_cast<const std::uint8_t*>(buffer), count));
}

uint16_t SeqIORead(uint16_t /*file*/, void* buffer, const uint16_t count) {
    return buffer == nullptr ? 0
                             : static_cast<std::uint16_t>(engine().ioRead(static_cast<std::uint8_t*>(buffer), count));
}

uint16_t SeqGetFileError(void) {
    return static_cast<std::uint16_t>(engine().fileError());
}

uint16_t SeqGetPortName(const uint16_t port, char* buffer) {
    putString(buffer, engine().portName(port));
    return 1;
}

uint32_t SeqNumMarkers(const HSEQ seq) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->markers.size());
}

uint32_t SeqMarkerForTime(const HSEQ seq, const uint32_t tick) {
    const Sequence* s = sequence(seq);
    return s == nullptr ? 0 : static_cast<std::uint32_t>(s->markerForTime(tick));
}

uint16_t SeqSetMarkerName(const HSEQ seq, const uint32_t index, const char* name) {
    Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->markers.size()) {
        return 0;
    }
    // an empty name is set and answers 0; one of more than 127 characters becomes empty
    return s->markers[index].setName(str(name)) ? 1 : 0;
}

uint16_t SeqGetMarkerName(const HSEQ seq, const uint32_t index, char* buffer, const uint16_t size) {
    const Sequence* s = sequence(seq);
    if (s == nullptr || size == 0) {
        return 0;
    }
    const std::string name = index < s->markers.size() ? s->markers[index].name : std::string();
    const std::string cut = name.substr(0, std::min<std::size_t>(name.size(), size - 1U));
    putString(buffer, cut);
    return static_cast<std::uint16_t>(cut.size());
}

uint16_t SeqSetMarkerTime(const HSEQ seq, const uint32_t index, const uint32_t time, const uint16_t smpteLock) {
    Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->markers.size()) {
        return 0;
    }
    s->setMarkerTime(s->markers[index], time, smpteLock != 0);
    return 1;
}

uint16_t SeqGetMarkerTime(const HSEQ seq, const uint32_t index, uint32_t* time, uint16_t* smpteLock) {
    const Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->markers.size()) {
        return 0;
    }
    put(time, s->markerTime(s->markers[index]));
    put<std::uint16_t>(smpteLock, s->markers[index].smpteLocked ? 1 : 0);
    return 1;
}

uint16_t SeqInsMarker(const HSEQ seq, const char* name, const uint32_t time, const uint16_t smpteLock) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    libseq::Marker m;
    m.setName(str(name));
    s->setMarkerTime(m, time, smpteLock != 0);
    s->insertMarker(std::move(m));
    return 1;
}

uint16_t SeqDelMarker(const HSEQ seq, const uint32_t index) {
    Sequence* s = sequence(seq);
    if (s == nullptr || index >= s->markers.size()) {
        return 0;
    }
    s->markers.erase(s->markers.begin() + static_cast<std::ptrdiff_t>(index));
    return 1;
}

uint16_t SeqSortMarkers(const HSEQ seq, uint32_t /*reserved*/) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return 0;
    }
    s->sortMarkers();
    return static_cast<std::uint16_t>(s->markers.size());
}

uint32_t SeqHugeMemCpy(void* dst, const void* src, const uint32_t count) {
    if (dst != nullptr && src != nullptr && count > 0) {
        std::memmove(dst, src, count);
    }
    return count;
}

// ---- libseq

void LibSeqSetPlatform(const LIBSEQPLATFORM* p) {
    platform().install(p);
    if (const std::unique_ptr<Instance>& s = slot()) {
        s->engine.setPlatform(platform().installed() ? &platform() : nullptr);
    }
}

void LibSeqTimer(void) {
    engine().timer();
}

void LibSeqReceive(const uint8_t* message, const size_t length) {
    if (message != nullptr && length > 0) {
        engine().receive({message, length});
    }
}

void LibSeqUnload(void) {
    slot().reset();
}

uint16_t LibSeqAllocMemory(const uint8_t* bytes, const size_t size) {
    return newBlock(bytes == nullptr ? std::vector<std::uint8_t>(size)
                                     : std::vector<std::uint8_t>(bytes, bytes + size));
}

uint8_t* LibSeqMemory(const uint16_t memory, size_t* size) {
    const auto found = blocks().find(memory);
    if (found == blocks().end()) {
        return nullptr;
    }
    if (size != nullptr) {
        *size = found->second.size();
    }
    return found->second.data();
}

void LibSeqFreeMemory(const uint16_t memory) {
    blocks().erase(memory);
}

uint8_t* LibSeqProgramVars(const uint16_t word) {
    return word == libseq::fileproc::kProgramVars ? engine().programVars().data() : nullptr;
}

// NOLINTEND(readability-identifier-naming)

} // extern "C"
