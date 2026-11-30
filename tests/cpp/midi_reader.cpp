// The MIDI reader's corrections of libseq 1.1.1 (CHANGELOG.md): what TTSSEQ 1.01 gets wrong for
// valid files. Each is checked here on its own, against a file that says the same without the
// thing 1.01 stumbles over. (What 1.01 gives for these files is recorded in the suites midisizes,
// midiother and midikinds; tests/data/departures lists where libseq now differs.)
#include "libseq/engine.hpp"

#include <cstdint>
#include <cstdio>
#include <initializer_list>
#include <string>
#include <vector>

namespace {

using Bytes = std::vector<std::uint8_t>;

int failures = 0;

void check(const bool ok, const std::string& what) {
    if (!ok) {
        std::printf("failed: %s\n", what.c_str());
        ++failures;
    }
}

Bytes join(std::initializer_list<Bytes> parts) {
    Bytes out;
    for (const Bytes& p : parts) {
        out.insert(out.end(), p.begin(), p.end());
    }
    return out;
}

void put(Bytes& out, const std::uint32_t value, const int bytes) {
    for (int i = bytes - 1; i >= 0; --i) {
        out.push_back(static_cast<std::uint8_t>(value >> (8U * static_cast<unsigned>(i))));
    }
}

/// A track chunk of these events (each with its delta time), with an End of Track.
Bytes track(const Bytes& events) {
    Bytes out{'M', 'T', 'r', 'k'};
    put(out, static_cast<std::uint32_t>(events.size() + 4), 4);
    out.insert(out.end(), events.begin(), events.end());
    out.insert(out.end(), {0x00, 0xff, 0x2f, 0x00});
    return out;
}

/// A format 1 file of these tracks, 120 ticks to the quarter note.
Bytes file(std::initializer_list<Bytes> tracks) {
    Bytes out{'M', 'T', 'h', 'd'};
    put(out, 6, 4);
    put(out, 1, 2);
    put(out, static_cast<std::uint32_t>(tracks.size()), 2);
    put(out, 120, 2);
    for (const Bytes& t : tracks) {
        out.insert(out.end(), t.begin(), t.end());
    }
    return out;
}

const Bytes kMeter{0x00, 0xff, 0x58, 0x04, 0x03, 0x02, 0x18, 0x08}; // 3/4
const Bytes kKey{0x00, 0xff, 0x59, 0x02, 0x02, 0x00};               // two sharps
const Bytes kTempo{0x00, 0xff, 0x51, 0x03, 0x09, 0x27, 0xc0};       // 100 beats per minute
// a track "T1" on port 1: a note, a controller, a pitch wheel
const Bytes kPort{0x00, 0xff, 0x21, 0x01, 0x01};
const Bytes kNotes{0x00, 0xff, 0x03, 0x02, 'T',  '1',  0x00, 0x90, 0x3c, 0x64, 0x3c,
                   0x80, 0x3c, 0x40, 0x00, 0xb0, 0x40, 0x7f, 0x78, 0xe0, 0x00, 0x50};

/// What the engine makes of a file: the sequence as a .WRK file, or nothing when the load fails.
Bytes loaded(const Bytes& midi) {
    libseq::Engine engine;
    const libseq::SeqHandle h = engine.loadMidiMemory(midi);
    Bytes out;
    if (h != 0) {
        engine.saveCakewalkMemory(h, out);
    }
    return out;
}

} // namespace

int main() {
    const Bytes plain = file({track(join({kMeter, kKey, kTempo})), track(join({kPort, kNotes}))});
    const Bytes want = loaded(plain);
    check(!want.empty(), "the plain file loads");
    const auto same = [&](const Bytes& first, const Bytes& second, const std::string& what) {
        check(loaded(file({track(first), track(second)})) == want, what);
    };
    const Bytes later = join({kPort, kNotes});

    // 1. A meta event ends where its length says.
    // A sequence number, in both forms of the standard, anywhere. (1.01 reads two bytes after
    // the type and no length.)
    const Bytes number{0x00, 0xff, 0x00, 0x02, 0x00, 0x01};
    const Bytes none{0x00, 0xff, 0x00, 0x00};
    same(join({number, kMeter, kKey, kTempo}), later, "a sequence number at the head of the first track");
    same(join({kMeter, kKey, number, kTempo}), later, "a sequence number within the first track");
    same(join({kMeter, none, kKey, kTempo}), later, "a sequence number without a number");
    same(join({kMeter, kKey, kTempo}), join({number, kPort, kNotes}), "a sequence number in a later track");
    // The events the reader knows, longer than the standard has them: the bytes it knows are
    // taken and the rest is passed over. (1.01 reads the standard's size whatever the length.)
    same(join({kMeter, kKey, {0x00, 0xff, 0x51, 0x04, 0x09, 0x27, 0xc0, 0x55}}), later, "a tempo of four bytes");
    same(join({{0x00, 0xff, 0x58, 0x05, 0x03, 0x02, 0x18, 0x08, 0x55}, kKey, kTempo}), later, "a meter of five bytes");
    same(join({kMeter, {0x00, 0xff, 0x59, 0x03, 0x02, 0x00, 0x55}, kTempo}), later, "a key of three bytes");
    same(join({kMeter, kKey, kTempo}), join({{0x00, 0xff, 0x21, 0x02, 0x01, 0x55}, kNotes}), "a port of two bytes");
    // ... and shorter, as far as they say what the reader takes
    same(join({{0x00, 0xff, 0x58, 0x02, 0x03, 0x02}, kKey, kTempo}), later, "a meter of two bytes");
    same(join({kMeter, {0x00, 0xff, 0x59, 0x01, 0x02}, kTempo}), later, "a key of one byte");
    // One that is too short to say it is passed over, and the file is read on in step.
    same(join({kMeter, kKey, {0x00, 0xff, 0x51, 0x02, 0x01, 0x02}, kTempo}), later, "a tempo of two bytes");
    same(join({{0x00, 0xff, 0x58, 0x01, 0x07}, kMeter, kKey, kTempo}), later, "a meter of one byte");
    same(join({kMeter, {0x00, 0xff, 0x59, 0x00}, kKey, kTempo}), later, "a key of no bytes");
    same(join({kMeter, kKey, kTempo}), join({{0x00, 0xff, 0x21, 0x00}, kPort, kNotes}), "a port of no bytes");
    // A length of more than one byte: a text of 200 bytes in a later track, where a text after
    // tick 0 is passed over, and a meta event the reader does not know. (1.01 takes the first
    // byte of the length for the length.)
    Bytes text{0x0a, 0xff, 0x01, 0x81, 0x48};
    text.insert(text.end(), 200, 'x');
    Bytes other{0x00, 0xff, 0x7f, 0x81, 0x48};
    other.insert(other.end(), 200, 0x80);
    {
        // (the text takes ten ticks: the same file with a short text there)
        const Bytes brief{0x0a, 0xff, 0x01, 0x01, 'x'};
        const Bytes wantText = loaded(file({track(join({kMeter, kKey, kTempo})), track(join({kPort, kNotes, brief}))}));
        check(loaded(file({track(join({kMeter, kKey, kTempo})), track(join({kPort, kNotes, text}))})) == wantText,
              "a text of 200 bytes in a later track");
    }
    same(join({kMeter, other, kKey, kTempo}), later, "an unknown meta event of 200 bytes");
    {
        // In the first track a text is a marker. One of 100 bytes keeps its name; one of 200 is
        // read in step too, and its marker has no name, as every marker name of more than 127
        // characters (SeqSetMarkerName).
        libseq::Engine engine;
        Bytes mark{0x00, 0xff, 0x06, 0x64};
        mark.insert(mark.end(), 100, 'm');
        Bytes big{0x00, 0xff, 0x06, 0x81, 0x48};
        big.insert(big.end(), 200, 'm');
        const libseq::SeqHandle h =
            engine.loadMidiMemory(file({track(join({kMeter, mark, big, kKey, kTempo})), track(later)}));
        const libseq::Sequence* s = engine.sequence(h);
        check(s != nullptr && s->markers.size() == 2, "two long texts in the first track: two markers");
        if (s != nullptr && s->markers.size() == 2) {
            check(s->markers[0].name == std::string(100, 'm'), "a marker name of 100 characters");
            check(s->markers[1].name.empty(), "a marker name of 200 characters is empty");
            check(s->streams().size() == 1 && s->streams()[0]->events().size() == 3, "the track after them is read");
        }
    }
    {
        // An End of Track with a length: the next chunk begins after its bytes.
        Bytes first = track(join({kMeter, kKey, kTempo}));
        first[7] = static_cast<std::uint8_t>(first[7] + 1);
        first.back() = 0x01;
        first.push_back(0x55);
        check(loaded(file({first, track(later)})) == want, "an End of Track of one byte");
    }

    // 2. Every track the header counts is read.
    // (1.01 reads one fewer when the first track left events in its stream.)
    {
        libseq::Engine engine;
        const Bytes note{0x00, 0x92, 0x30, 0x64, 0x3c, 0x82, 0x30, 0x40};
        const Bytes second{0x00, 0xff, 0x03, 0x02, 'T', '2', 0x00, 0x91, 0x40, 0x64, 0x78, 0x81, 0x40, 0x40};
        const libseq::SeqHandle h =
            engine.loadMidiMemory(file({track(join({kMeter, kKey, kTempo, note})), track(later), track(second)}));
        const libseq::Sequence* s = engine.sequence(h);
        check(s != nullptr && s->streams().size() == 3, "a note in the first track of three: three streams");
        if (s != nullptr && s->streams().size() == 3) {
            const std::vector<libseq::Stream*> st = s->streams();
            check(st[0]->events().size() == 1 && !st[0]->named(), "the first track's note is the first stream");
            check(st[1]->name() == "T1" && st[1]->events().size() == 3, "the second track is the second stream");
            check(st[2]->name() == "T2" && st[2]->events().size() == 1, "the third track is the third stream");
            check(st[1]->param(libseq::sp::kPort) == 1, "the second stream has its track's port");
        }
        // format 0 with a count of two: both are read
        Bytes zero = file({track(join({kMeter, kKey, kTempo, note})), track(later)});
        zero[9] = 0;
        const libseq::Sequence* z = engine.sequence(engine.loadMidiMemory(zero));
        check(z != nullptr && z->streams().size() == 2, "format 0 with two tracks: two streams");
    }
    // Without events in the first track nothing changes: the second track is the first stream.
    {
        libseq::Engine engine;
        const libseq::Sequence* s = engine.sequence(engine.loadMidiMemory(plain));
        check(s != nullptr && s->streams().size() == 1 && s->streams()[0]->name() == "T1",
              "no events in the first track: one stream");
    }

    if (failures == 0) {
        std::printf("midi_reader: ok\n");
    }
    return failures == 0 ? 0 : 1;
}
