// libseq: reading a Standard MIDI File into a new sequence (SeqLoadMidiFile, TTSSEQ 1.01).
//
// 1.01's reader was read (question C11 of docs/reverse-engineering/code-reading.md), and this
// follows it step by step, also where a file the engine did not write comes out oddly. Two
// things it got wrong for valid files are corrected since 1.1.1 (CHANGELOG.md), and marked
// "1.1.1" below:
//  - A sequence is made first, as SeqCreateSeq makes it. The header chunk must be "MThd" with a
//    length of 6 (file error 5), the format 0 or 1 (6). Everything that cannot be read is error
//    2, and then there is no sequence.
//  - The division becomes the ppq when SeqSetPPQ takes it (a multiple of 24, at most 480, as a
//    signed number). Otherwise the ppq stays 120 and every time is multiplied by the ppq and
//    divided by the division.
//  - The reader reads a chunk for each track the header counts; one that is not "MTrk" is
//    passed over by its length and not counted. A track is read to its End of Track, whatever
//    its length says, and the next chunk is expected there.
//    The first track goes into stream 0, and so does the second, unless the first left events
//    there: then the second gets stream 1. 1.1.1: every track the header counts is read. (1.01
//    reads one fewer when the first left events.)
//  - 1.1.1: a meta event's length is a variable-length number, and the event ends where its
//    length says. The reader knows these: 00 (passed over), 01 to 07 (text), 21 (port: its
//    first byte), 2F (end), 51 (tempo: its first three bytes), 58 (meter: its first two), 59
//    (key: its first). One that is too short for that is passed over. (1.01 reads one byte as
//    the length, none for 00, and then the sizes the standard gives, whatever the length says.)
//  - In the first track every text is a marker (07 a locked one, at the frame of its tick), and
//    tempo, meter and key go into the maps. In a later track 03 names the stream, and so does
//    01 at tick 0 while the stream has no name; tempo and meter are passed over.
//  - Any other meta event, and a sysex message, is offered to the procedures of the registered
//    event kinds (message 6, length 0). The first that answers is called again to read it
//    (length 7), and a meta event then stays in the stream as a string event of that kind.
//    Without an answer the event is passed over by its length.
//  - A track's first program change and first volume and pan controllers become the stream's
//    patch, volume and pan, while the stream has none, and leave the stream.
//  - A note on gets the duration 65535 until a note off (or note on with velocity 0) of its key
//    and channel ends it: the last such note that began before this tick, or else one of this
//    tick, which gets the duration 0.
//  - Every message is read into the event the writer uses too (Engine::midiScratch_), which
//    nothing clears: a program change or channel pressure keeps the second data byte and the
//    duration of the message before it. A byte that is no status, with no status before it,
//    makes an event with status 0.
//  - At the End of Track the stream is unmuted, and when all the track's messages were on one
//    channel that becomes the stream's channel.
#include "bytes.hpp"

#include "libseq/engine.hpp"

#include <algorithm>
#include <cstring>

namespace libseq {

namespace {

constexpr std::uint16_t kMidiRead = 6; // the message an event procedure gets for a MIDI file that is read

} // namespace

/// The reader's state for one file: the bytes are the engine's open file (Engine::io_), so an
/// event procedure reads on where the reader stands.
struct Engine::MidiLoad {
    Sequence* seq = nullptr;
    std::uint16_t division = 0;
    std::uint16_t ppq = 0;
};

// One byte; past the end the file error is 2 and the byte is the last one read.
std::uint8_t Engine::midiByte() {
    if (io_.pos < io_.data.size()) {
        midiLast_ = io_.data[io_.pos++];
    } else {
        fileError_ = 2;
    }
    return midiLast_;
}

// A variable-length number, in 32 bits.
std::uint32_t Engine::midiNumber() {
    std::uint8_t b = midiByte();
    std::uint32_t v = b;
    if ((b & 0x80U) != 0) {
        v &= 0x7fU;
        do {
            b = midiByte();
            v = (v << 7U) + (b & 0x7fU);
        } while ((b & 0x80U) != 0 && fileError_ == 0);
    }
    return v;
}

// Up to `count` bytes, as a text that ends at its first zero byte.
std::string Engine::midiText(const std::size_t count) {
    const std::size_t n = std::min(count, io_.data.size() - std::min(io_.pos, io_.data.size()));
    std::string text(io_.data.begin() + static_cast<std::ptrdiff_t>(io_.pos),
                     io_.data.begin() + static_cast<std::ptrdiff_t>(io_.pos + n));
    io_.pos += n;
    if (const std::size_t end = text.find('\0'); end != std::string::npos) {
        text.resize(end);
    }
    return text;
}

// A time of the file in the sequence's ticks.
Tick Engine::midiTime(const MidiLoad& load, const std::uint32_t time) {
    if (load.division == load.ppq) {
        return time;
    }
    return static_cast<std::uint32_t>(time * std::uint32_t{load.ppq}) / load.division;
}

// The stream with this number (stream parameter 11), made when there is none.
Stream* Engine::midiStream(Sequence& s, const int number) {
    for (Stream* st : s.streams()) {
        if (st->param(sp::kPosition) == number) {
            return st;
        }
    }
    if (s.streams().size() >= 256) {
        return nullptr; // every place for a stream is taken
    }
    Stream& st = s.createStream();
    setStreamParam(st.handle(), sp::kPosition, number);
    return &st;
}

// Offers a meta event or a sysex message to the event kinds' procedures. True when one took
// and read it; the scratch event is then a string event of its kind.
bool Engine::midiOffer(const std::uint8_t status, const Tick time) {
    midiScratch_.status = status;
    for (auto& [number, kind] : kinds_) {
        if (!kind.proc) {
            continue;
        }
        if (kind.proc(kMidiRead, midiScratch_, 0) == 0) {
            continue;
        }
        midiScratch_.time = time & 0xffffffU;
        midiScratch_.status = number;
        midiScratch_.data1 = 0;
        midiScratch_.data2 = 0;
        midiScratch_.duration = 0;
        if (kind.proc(kMidiRead, midiScratch_, fileproc::kFile) == 0) {
            fileError_ = 1;
            return false;
        }
        return true;
    }
    return false;
}

// One track, to its End of Track. False when the file gave out or something could not be kept.
bool Engine::midiTrack(const MidiLoad& load, const int index) {
    Sequence& s = *load.seq;
    Stream* st = midiStream(s, std::max(index, 0));
    if (st == nullptr) {
        fileError_ = 1;
        return false;
    }
    const bool first = index == -1;
    int channel = 16; // 16: no message yet; 17: on more than one channel
    std::uint8_t running = 0;
    std::uint32_t time = 0;
    // (1.1.1) a meta event's length, and the place where the event ends
    std::size_t end = 0;
    const auto length = [this, &end] {
        const std::uint32_t n = midiNumber();
        end = io_.pos + n;
        return n;
    };
    const auto append = [this, st] {
        st->cursor = st->events().size();
        st->insert(midiScratch_);
    };
    const auto insertMeter = [&s](const Tick at, const std::int8_t key, const std::uint16_t meter) {
        s.meterMap.insert(s.meterMap.toMBT(at, s.ppq).measure, key, meter, s.ppq);
    };
    for (;;) {
        if (fileError_ != 0) {
            return false;
        }
        time += midiNumber();
        const std::uint8_t b = midiByte();
        std::uint8_t d1 = b;
        if (b >= 0x80 && b <= 0xef) {
            running = b;
            if (channel == 16) {
                channel = b & 0x0f;
            } else if (channel != 17 && channel != (b & 0x0f)) {
                channel = 17;
            }
            d1 = midiByte();
        } else if (b == 0xf0 || b == 0xf7) {
            if (!midiOffer(b, midiTime(load, time))) {
                io_.pos += midiNumber();
            }
            continue;
        } else if (b == 0xff) {
            const std::uint8_t type = midiByte();
            const bool text = type >= 1 && type <= 7;
            if (text && first) {
                // (the marker's time is the file's, not rescaled)
                const std::string name = midiText(length());
                Marker m;
                m.setName(name);
                s.setMarkerTime(m, time, type == 7);
                s.insertMarker(std::move(m));
            } else if (text && (type == 3 || (type == 1 && time == 0 && !st->named()))) {
                const std::string name = midiText(length());
                if (name.empty()) {
                    st->clearName();
                } else {
                    st->setName(name);
                }
            } else if (type == 0x21) {
                if (length() >= 1) {
                    const std::uint8_t port = midiByte();
                    if (time == 0) {
                        st->setParam(sp::kPort, port);
                    }
                }
            } else if (type == 0x2f) {
                length();
                io_.pos = end;
                setStreamParam(st->handle(), sp::kMuted, 0);
                if (channel >= 0 && channel <= 15) {
                    setStreamParam(st->handle(), sp::kChannel, channel);
                }
                return true;
            } else if (type == 0x51 && first) {
                if (length() >= 3) {
                    std::uint32_t us = std::uint32_t{midiByte()} << 16U;
                    us |= std::uint32_t{midiByte()} << 8U;
                    us |= midiByte();
                    if (us != 0) { // (1.01 divides by it)
                        // whole beats per minute: 603015 us gives 99.00
                        const auto bpm = static_cast<std::uint16_t>(60'000'000U / us);
                        s.tempoMap.insert(midiTime(load, time), static_cast<std::uint16_t>(bpm * 100U));
                    }
                }
            } else if (type == 0x58 && first) {
                if (length() >= 2) {
                    const std::uint8_t numerator = midiByte();
                    const std::uint8_t power = midiByte();
                    const Tick at = midiTime(load, time);
                    const MeterEntry& e = s.meterMap.entries()[s.meterMap.indexAtTick(at)];
                    insertMeter(at, e.key, static_cast<std::uint16_t>((power << 8U) | numerator));
                }
            } else if (type == 0x59 && first) {
                if (length() >= 1) {
                    const auto key = static_cast<std::int8_t>(midiByte());
                    const Tick at = midiTime(load, time);
                    const MeterEntry& e = s.meterMap.entries()[s.meterMap.indexAtTick(at)];
                    insertMeter(at, key, e.meter());
                }
            } else if (const bool unasked =
                           type == 0x00 || type == 0x51 || type == 0x54 || type == 0x58 || type == 0x7f;
                       !unasked && midiOffer(type, midiTime(load, time))) {
                // (the procedure read the event, its length too)
                append();
                continue;
            } else {
                length();
            }
            io_.pos = end;
            continue;
        }
        // a channel message, or a byte taken for the first data byte of one
        const Tick at = midiTime(load, time);
        midiScratch_.time = at & 0xffffffU;
        midiScratch_.status = running;
        midiScratch_.data1 = d1;
        const unsigned kind = running & 0xf0U;
        const auto takes = [this, st](const int param, const std::uint8_t value) {
            if (st->param(param) != -1) {
                return false;
            }
            setStreamParam(st->handle(), param, value);
            return true;
        };
        if (kind == 0x80U || kind == 0x90U) {
            midiScratch_.data2 = midiByte();
            midiScratch_.duration = 1;
            if (kind == 0x90U && midiScratch_.data2 != 0) {
                midiScratch_.duration = 0xffff;
                append();
                continue;
            }
            // a note off: the last note of this key and channel that has no end yet and began
            // before this tick; else one that began at this tick, which gets no length
            std::vector<Event>& events = st->events();
            Event* same = nullptr;
            for (std::size_t i = events.size(); i-- > 0;) {
                Event& e = events[i];
                if (((e.status ^ running) & 0x0fU) != 0 || e.data1 != d1 || e.duration != 0xffff) {
                    continue;
                }
                if (e.time == at) {
                    same = &e;
                    continue;
                }
                e.duration = static_cast<std::uint16_t>(at - e.time);
                same = nullptr;
                break;
            }
            if (same != nullptr) {
                same->duration = 0;
            }
            continue;
        }
        if (kind == 0xa0U || kind == 0xe0U) {
            midiScratch_.data2 = midiByte();
            midiScratch_.duration = 0;
        } else if (kind == 0xb0U) {
            midiScratch_.data2 = midiByte();
            midiScratch_.duration = 0;
            if ((d1 == 7 && takes(sp::kVolume, midiScratch_.data2)) ||
                (d1 == 10 && takes(sp::kPan, midiScratch_.data2))) {
                continue;
            }
        } else if (kind == 0xc0U) {
            if (takes(sp::kPatch, d1)) {
                continue;
            }
        }
        // (channel pressure, and a byte with no status before it, read nothing more)
        append();
    }
}

SeqHandle Engine::loadMidiFile(const std::filesystem::path& path) {
    const SeqHandle h = createSequence();
    if (h == 0) {
        fileError_ = 1; // no place left for a sequence (1.01 says so in a message box first)
        return 0;
    }
    std::vector<std::uint8_t> data;
    try {
        data = bytes::readFileBytes(path.string());
    } catch (const Error&) {
        destroySequence(h);
        fileError_ = 7; // what 1.01 reports for a file that is not there
        return 0;
    }
    return loadMidi(h, std::move(data));
}

SeqHandle Engine::loadMidiMemory(const std::span<const std::uint8_t> bytes) {
    const SeqHandle h = createSequence();
    if (h == 0) {
        fileError_ = 1;
        return 0;
    }
    return loadMidi(h, {bytes.begin(), bytes.end()});
}

SeqHandle Engine::loadMidi(const SeqHandle h, std::vector<std::uint8_t> data) {
    io_ = OpenFile{std::move(data), 0, true};
    fileError_ = 0;
    const auto chunk = [this](std::array<char, 4>& tag, std::uint32_t& length) {
        if (io_.data.size() - std::min(io_.pos, io_.data.size()) < 8) {
            io_.pos = io_.data.size();
            return false;
        }
        std::memcpy(tag.data(), &io_.data[io_.pos], 4);
        const std::uint8_t* p = &io_.data[io_.pos + 4];
        length = (std::uint32_t{p[0]} << 24U) | (std::uint32_t{p[1]} << 16U) | (std::uint32_t{p[2]} << 8U) | p[3];
        io_.pos += 8;
        return true;
    };
    const auto is = [](const std::array<char, 4>& tag, const char* name) {
        return std::memcmp(tag.data(), name, 4) == 0;
    };
    const auto word = [this] {
        const auto v = static_cast<std::uint16_t>((io_.data[io_.pos] << 8U) | io_.data[io_.pos + 1]);
        io_.pos += 2;
        return v;
    };
    [&] {
        std::array<char, 4> tag{};
        std::uint32_t length = 0;
        if (!chunk(tag, length)) {
            fileError_ = 2;
            return;
        }
        if (!is(tag, "MThd") || length != 6) {
            fileError_ = 5;
            return;
        }
        if (io_.data.size() - io_.pos < 6) {
            fileError_ = 2;
            return;
        }
        const std::uint16_t format = word();
        const auto tracks = static_cast<std::int16_t>(word());
        MidiLoad load;
        load.seq = sequence(h);
        load.division = word();
        if (format > 1) {
            fileError_ = 6;
            return;
        }
        if (load.division == 0) {
            fileError_ = 2; // (1.01 takes 0 as the ppq and then divides by it)
            return;
        }
        // the division as SeqSetPPQ takes it: a signed multiple of 24 that is not above 480
        if (const auto d = static_cast<std::int16_t>(load.division); d <= kMaxPpq && d % 24 == 0) {
            load.seq->ppq = load.division;
        }
        load.ppq = load.seq->ppq;
        // (1.1.1: the tracks are counted as they are read. 1.01 compares the header's number
        // with the stream's, which is one ahead when the first track left events.)
        int index = -1;
        for (int read = 0; read < tracks;) {
            if (!chunk(tag, length)) {
                fileError_ = 2;
                return;
            }
            if (!is(tag, "MTrk")) {
                io_.pos += length;
                continue;
            }
            if (!midiTrack(load, index)) {
                fileError_ = 2;
                return;
            }
            if (index == -1) {
                const Stream* st = midiStream(*load.seq, 0);
                if (st != nullptr && !st->events().empty()) {
                    ++index;
                }
            }
            ++index;
            ++read;
        }
    }();
    io_ = OpenFile{};
    if (fileError_ != 0) {
        destroySequence(h);
        return 0;
    }
    return h;
}

} // namespace libseq
