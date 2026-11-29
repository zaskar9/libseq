// libseq: playback as TTSSEQ 1.01 does it.
//
// The rules come from the 86Box captures of the original engine (tests/data/cakewalk/engine/) and
// from playing the engine test songs through the probe (the play_* suites): the order of what goes
// out at a tick, the note-off queue, the start and stop output, loops and the metronome.
//  - Start: the Song Position Pointer (parameter 4), then the patch, volume and pan of every
//    audible stream with events, in the order of the streams' handles; then, with search-back
//    (parameter 1), for every audible stream that still has events at or after the start, the
//    last patch, pitch wheel, modulation (1), sustain (64) and volume (7) before it, in that order.
//  - The streams are read as the playback goes. The start lists them, in the order of their
//    handles, and each has the index of its next event; the events and the streams' parameters
//    are read when their time comes, so what a program changes during a playback counts (suite
//    playedit). The playback goes in steps: where something plays, and else every MIDI clock.
//  - At one step: the note-offs due first, then the streams in turn, each all that is due, in
//    stored order. Sysex banks and string events wait for SeqIdle.
//  - A note-on for a key that is sounding on the same port and channel first ends it; a note-off
//    for a key that is not sounding is dropped, so the first end due for a key ends it.
//  - Stop and the end: for each channel the sounding notes' ends in key order and All Notes Off
//    (123); then, with parameter 2, pitch wheel centre, modulation 0, sustain 0 and controller 121.
//  - Key+ outside 0 to 127 folds by octaves into range; Vel+ keeps 1 to 127; an event that Time+
//    moves before tick 0 does not play.
//  - Timing (found in virtual time; clock.hpp has the clock, docs/ttsseq-api.md "Timing" the
//    experiments behind each rule): the engine's timer runs every TimerPeriod milliseconds. At a
//    run the clock counts the ticks since the last run one by one, and each tick does its work
//    (the MIDI Clock and with it the metronome, the playback's steps); then the sync input of the run is
//    taken (MIDI clock, time code), then the count-in and what follows the sync input, and then
//    the run's channel input (thru and the take).
//  - Now is the tick of the last thing played; while nothing plays it moves on in whole MIDI
//    clocks, also past the end until SeqIdle sees the end.
//  - A count-in is the metronome, set to Now at the start call: it clicks from the sync
//    counter's next MIDI Clock. Its beats left count down from that clock, and at its end the
//    clock starts again at -1: the take's position is the clock plus the start.
#include "playback.hpp"

#include <algorithm>
#include <cmath>
#include <limits>
#include <map>

namespace libseq {

namespace {

constexpr Tick kNever = std::numeric_limits<Tick>::max();
constexpr int kLoopForever = 9999;

std::uint8_t foldKey(int key) noexcept {
    while (key > 127) {
        key -= 12;
    }
    while (key < 0) {
        key += 12;
    }
    return static_cast<std::uint8_t>(key);
}

std::uint8_t byte(const int v) noexcept {
    return static_cast<std::uint8_t>(v & 0x7f);
}

Tick measureStart(const MeterMap& m, const std::uint16_t measure, const std::uint16_t ppq) {
    return m.toTick(measure, 1, 0, ppq);
}

/// Where in a beat of `beat` MIDI clocks a click of duration `d` ends: `beat` itself when the
/// next click ends it.
std::int64_t clickEnds(const int d, const std::int64_t beat) noexcept {
    if (d == 1) {
        return beat - 1;
    }
    return d - 2 >= beat - 1 ? beat : std::max<std::int64_t>(d - 2, 0);
}

/// The start of the measure after the one a tick is in.
Tick nextMeasureStart(const MeterMap& meters, const Tick tick, const std::uint16_t ppq) {
    return measureStart(meters, static_cast<std::uint16_t>(meters.toMBT(tick, ppq).measure + 1), ppq);
}

} // namespace

// ---- the note-off queue

void Player::OffHeap::push(const Off& off) {
    heap_.push_back(off);
    std::size_t i = heap_.size() - 1;
    while (i > 0) {
        const std::size_t parent = (i - 1) / 2;
        if (heap_[parent].tick < heap_[i].tick) {
            break;
        }
        std::swap(heap_[parent], heap_[i]);
        i = parent;
    }
}

Player::Off Player::OffHeap::pop() {
    const Off out = heap_.front();
    heap_.front() = heap_.back();
    heap_.pop_back();
    std::size_t i = 0;
    for (;;) {
        const std::size_t left = 2 * i + 1;
        if (left >= heap_.size()) {
            break;
        }
        std::size_t child = left;
        if (left + 1 < heap_.size() && heap_[left + 1].tick < heap_[left].tick) {
            child = left + 1;
        }
        if (!(heap_[child].tick < heap_[i].tick)) {
            break;
        }
        std::swap(heap_[child], heap_[i]);
        i = child;
    }
    return out;
}

// ---- what plays

bool Player::audible(const Stream& stream) {
    return stream.param(sp::kMuted) == 0 && stream.param(sp::kArchived) == 0;
}

void Player::prepare() {
    // The streams the playback takes, in their order, each with the index of its next event. The
    // list is made at the start and stays: a stream created later does not play. The events and
    // the stream's parameters are read when their time comes, so edits during the playback count
    // (suite playedit).
    voices_.clear();
    end_ = 0;
    std::vector<const Stream*> streams;
    for (const Stream* st : seq_->streams()) {
        streams.push_back(st);
    }
    // the end of the streams that do not loop: where endless loops stop
    Tick plainEnd = 0;
    for (const Stream* st : streams) {
        if (st->param(sp::kLoopCount) <= 1) {
            const std::int64_t e = static_cast<std::int64_t>(st->duration()) + st->param(sp::kTimePlus);
            plainEnd = std::max(plainEnd, static_cast<Tick>(std::max<std::int64_t>(e, 0)));
        }
    }
    const std::uint16_t ppq = seq_->ppq;
    for (const Stream* stream : streams) {
        const Stream& st = *stream;
        Voice v;
        v.stream = st.handle();
        v.reps = std::max(1, static_cast<int>(st.param(sp::kLoopCount)));
        const std::int64_t offset = st.param(sp::kTimePlus);
        // a loop repeats the stream rounded up to whole measures
        const Tick length = st.duration();
        v.period = v.reps > 1 && length > 0 ? nextMeasureStart(seq_->meterMap, length - 1, ppq) : 0;
        if (v.reps == kLoopForever) {
            v.reps = 1;
            if (v.period > 0 && static_cast<std::int64_t>(plainEnd) > offset) {
                v.clip = plainEnd;
                v.reps = static_cast<int>((static_cast<std::int64_t>(plainEnd) - offset + v.period - 1) / v.period);
            }
        }
        // the last tick anything happens, as the stream is now
        for (int rep = 0; rep < v.reps; ++rep) {
            const std::int64_t shift = offset + static_cast<std::int64_t>(rep) * v.period;
            for (const Event& e : st.events()) {
                const std::int64_t at = static_cast<std::int64_t>(e.time) + shift;
                if (at < 0 || static_cast<Tick>(at) >= v.clip || e.status >= 0xf1) {
                    continue;
                }
                const auto tick = static_cast<Tick>(at);
                const bool note = e.status >= 0x90 && e.status < 0xa0;
                end_ = std::max(end_, note ? std::min(tick + std::max<Tick>(1, e.duration), v.clip) : tick);
            }
        }
        voices_.push_back(v);
    }
}

Tick Player::due(const Voice& v) const {
    const Stream* st = seq_->stream(v.stream);
    if (st == nullptr || v.index >= st->events().size()) {
        return kNever;
    }
    const std::int64_t at = static_cast<std::int64_t>(st->events()[v.index].time) + st->param(sp::kTimePlus) + v.shift;
    if (at >= static_cast<std::int64_t>(v.clip)) {
        return kNever;
    }
    return static_cast<Tick>(std::max<std::int64_t>(at, 0));
}

Tick Player::nextDue() const {
    Tick next = offs_.empty() ? kNever : offs_.top().tick;
    for (const Voice& v : voices_) {
        next = std::min(next, due(v));
    }
    return next;
}

void Player::seek(const Tick tick) {
    // Where each stream goes on from a tick: after its last event before the tick, by index (so
    // in a stream that is not sorted, earlier events behind that one are left out, and later
    // ones before it play late). A loop begins in the pass the tick falls in.
    for (Voice& v : voices_) {
        const Stream* st = seq_->stream(v.stream);
        v.index = 0;
        v.shift = 0;
        v.repsLeft = v.reps - 1;
        if (st == nullptr) {
            continue;
        }
        const std::int64_t offset = st->param(sp::kTimePlus);
        if (v.period > 0 && static_cast<std::int64_t>(tick) > offset) {
            const auto pass = std::min<std::int64_t>((static_cast<std::int64_t>(tick) - offset) / v.period, v.reps - 1);
            v.shift = pass * static_cast<std::int64_t>(v.period);
            v.repsLeft = v.reps - 1 - static_cast<int>(pass);
        }
        const auto& events = st->events();
        for (std::size_t i = events.size(); i > 0; --i) {
            if (static_cast<std::int64_t>(events[i - 1].time) + offset + v.shift < static_cast<std::int64_t>(tick)) {
                v.index = i;
                break;
            }
        }
        if (v.index == events.size() && v.repsLeft > 0) {
            v.index = 0;
            v.shift += v.period;
            --v.repsLeft;
        }
    }
}

void Player::play(Voice& v, const Tick now) {
    const Stream& st = *seq_->stream(v.stream);
    const Event e = st.events()[v.index];
    // on to the next event; past the last one a loop starts its next pass at once
    ++v.index;
    if (v.index == st.events().size() && v.repsLeft > 0) {
        v.index = 0;
        v.shift += v.period;
        --v.repsLeft;
    }
    if (!audible(st)) {
        return;
    }
    // the stream's parameters as they are now; a port past the last one comes round again (two
    // ports: 2 is the first, 255 the second), where the stream's patch, volume and pan go nowhere
    const int forced = st.param(sp::kChannel);
    const int ports = engine_->platform() != nullptr ? engine_->platform()->outputPorts() : 0;
    const int port = ports > 0 ? st.param(sp::kPort) % ports : -1;
    const int keyPlus = st.param(sp::kKeyPlus);
    const int velPlus = st.param(sp::kVelPlus);
    const unsigned kind = e.status & 0xf0U;
    const auto status = static_cast<std::uint8_t>(
        forced >= 0 && e.status >= 0x80 && e.status < 0xf0 ? kind | (static_cast<unsigned>(forced) & 0xfU) : e.status);
    if (e.status < 0x80) {
        // a string event: only one whose kind plays takes a place in the ring
        if (engine_->playsStringEvent(e)) {
            defer({false, -1, e});
        }
    } else if (e.status == 0xf0) {
        defer({true, e.data1, {}});
    } else if (kind == 0x90) {
        // a note ends its duration after the tick it plays at, also when it plays late
        const Tick off = std::min(now + std::max<Tick>(1, e.duration), v.clip);
        noteOn(port, status, foldKey(e.data1 + keyPlus),
               static_cast<std::uint8_t>(std::clamp(e.data2 + velPlus, 1, 127)), off);
    } else if (kind == 0xa0) {
        send(port, {status, foldKey(e.data1 + keyPlus), byte(e.data2)});
    } else if (kind == 0xc0 || kind == 0xd0) {
        send(port, {status, byte(e.data1)});
    } else if (kind >= 0x80 && kind < 0xf0) {
        send(port, {status, byte(e.data1), byte(e.data2)});
    }
}

// ---- time

const Sequence* Player::followed() const {
    // the sequence the clock follows: the one playing, else the playing sequence
    return seq_ != nullptr && playing_ ? seq_ : engine_->sequence(engine_->playingSeq());
}

std::int64_t Player::perMs() const {
    // the clock's own ppq and tempo ratio, not those of a sequence (setClockPpq, setRatio)
    return 1000LL * clockPpq_ * (ratio_ > 0 ? ratio_ : 64);
}

std::int64_t Player::tickSize() const {
    // a tick: the microseconds of a quarter note at the running tempo, rounded as the tempo map
    // does (so 70 bpm runs a little slow).
    // The running tempo is the engine's, not a sequence's: 100 bpm after SeqOpen and SeqClose; the
    // tempo at the start position after a start; the tempo of each tempo change a playback comes
    // to; the tempo of SeqSetTempo and SeqClearTempoMap on the playing sequence, at once and
    // whatever the tick. The clock runs at it stopped or playing (suites openclose, syncout,
    // runtempo).
    return TempoMap::usPerQuarter(runningTempo_) * 64;
}

void Player::setRunningTempo(const std::uint16_t tempo) {
    runningTempo_ = tempo;
}

void Player::tempoSeek(const Tick tick) {
    const TempoMap& m = seq_->tempoMap;
    tempoIx_ = m.indexAt(tick);
    runningTempo_ = m.entries()[tempoIx_].tempo;
    tempoKnown_ = tempoIx_ + 1 < m.size() ? m.entries()[tempoIx_ + 1].tick : kNever;
}

void Player::tempoStep(const Tick now) {
    // The playback keeps the index of the tempo in force. At each step (something played, or a
    // MIDI clock of nothing) it goes on through the entries up to the step's tick and takes the
    // tempo of the last; then it notes the tick of the entry after, so as to step there. It does
    // not look the position up in the map: an entry inserted behind counts from the next step,
    // one deleted behind shifts the index on (the DLL's tempo register, watched run by run with
    // the map edited during playbacks; suite playtempo).
    const TempoMap& m = seq_->tempoMap;
    while (tempoIx_ + 1 < m.size() && m.entries()[tempoIx_ + 1].tick <= now) {
        ++tempoIx_;
        runningTempo_ = m.entries()[tempoIx_].tempo;
    }
    tempoKnown_ = tempoIx_ + 1 < m.size() ? m.entries()[tempoIx_ + 1].tick : kNever;
}

bool Player::syncOut() const {
    const Sequence* s = followed();
    return s != nullptr && s->param(qp::kSendSync) != 0;
}

void Player::tickBefore(const std::uint32_t at) {
    if (arm_) {
        // A start that no run has followed has its tick in place still to come, and that is the
        // tick the next run counts at once: a timer start does not add a second one (watched: a
        // start, a stop and SeqSetPlayingSeq within one millisecond; suite countcalls).
        clock_.from(at);
        return;
    }
    clock_.tickBefore(at);
}

void Player::timerStarted(const std::uint32_t now) {
    tickBefore(now);
    lastRunMs_ = now;
}

std::int64_t Player::clockTicks() const {
    return std::max<std::int64_t>(clockPpq_ / 24, 1);
}

void Player::send(const int port, const std::initializer_list<std::uint8_t> bytes) {
    const Platform* p = engine_->platform();
    if (p == nullptr || port < 0 || port >= p->outputPorts()) {
        return; // 1.01 sends nothing to a port that is not there
    }
    engine_->send(port, std::span<const std::uint8_t>(bytes.begin(), bytes.size()));
}

void Player::noteOn(const int port, const std::uint8_t status, const std::uint8_t key, const std::uint8_t velocity,
                    const Tick off) {
    if (!engine_->notes_.insert(Engine::NoteKey{port, status & 0x0f, key}).second) {
        send(port, {status, key, 0}); // the key is sounding: it ends first
    }
    send(port, {status, key, velocity});
    offs_.push({off, port, status, key});
}

void Player::noteOff(const Off& off) {
    if (engine_->notes_.erase({off.port, off.status & 0x0f, off.key}) > 0) {
        send(off.port, {off.status, off.key, 0});
    }
}

void Player::defer(const Deferred& d) {
    // Two rings of 64, one for the numbers of sysex banks and one for copies of string events
    // (the engine's SeqIdle, read for question C2; suite idlerings). Neither knows when it is
    // full: the 64th waiting entry leaves it empty again.
    if (d.sysex) {
        sysxRing_.at(sysxIn_) = d.bank;
        sysxIn_ = (sysxIn_ + 1) % sysxRing_.size();
    } else {
        ring_.at(ringIn_) = d.event;
        ringIn_ = (ringIn_ + 1) % ring_.size();
    }
}

void Player::deliver() {
    // the sysex banks first, then the string events
    while (sysxOut_ != sysxIn_) {
        const int number = sysxRing_.at(sysxOut_);
        sysxOut_ = (sysxOut_ + 1) % sysxRing_.size();
        // the bank of that number in the sequence that plays now, to the bank's own port
        const Platform* p = engine_->platform();
        for (const auto& [id, bank] : seq_ != nullptr ? seq_->sysxBanks : decltype(seq_->sysxBanks){}) {
            if (bank.number == number) {
                if (p != nullptr && bank.port >= 0 && bank.port < p->outputPorts() && !bank.data.empty()) {
                    engine_->send(bank.port, bank.data);
                }
                break;
            }
        }
    }
    while (ringOut_ != ringIn_) {
        const Event e = ring_.at(ringOut_);
        ringOut_ = (ringOut_ + 1) % ring_.size();
        engine_->playStringEvent(e);
    }
}

void Player::searchBack(const Tick start) {
    for (const Voice& v : voices_) {
        const Stream* st = seq_->stream(v.stream);
        if (st == nullptr || !audible(*st) || due(v) == kNever) {
            continue; // only an audible stream that still has events at or after the start
        }
        // the patch, wheel, controllers 1, 64 and 7: the latest of each before the start, per channel
        struct Found {
            std::int64_t at = -1;
            std::uint8_t size = 0;
            std::array<std::uint8_t, 3> data{};
        };
        const int forced = st->param(sp::kChannel);
        const int port = st->param(sp::kPort);
        const std::int64_t offset = st->param(sp::kTimePlus);
        std::map<std::pair<int, std::uint8_t>, std::array<Found, 5>> latest;
        for (int rep = 0; rep < v.reps; ++rep) {
            const std::int64_t shift = offset + static_cast<std::int64_t>(rep) * v.period;
            for (const Event& e : st->events()) {
                const std::int64_t at = static_cast<std::int64_t>(e.time) + shift;
                if (at < 0 || at >= static_cast<std::int64_t>(start) || at >= static_cast<std::int64_t>(v.clip)) {
                    continue;
                }
                const unsigned kind = e.status & 0xf0U;
                int slot = -1;
                if (kind == 0xc0) {
                    slot = 0;
                } else if (kind == 0xe0) {
                    slot = 1;
                } else if (kind == 0xb0 && byte(e.data1) == 1) {
                    slot = 2;
                } else if (kind == 0xb0 && byte(e.data1) == 64) {
                    slot = 3;
                } else if (kind == 0xb0 && byte(e.data1) == 7) {
                    slot = 4;
                }
                if (slot < 0) {
                    continue;
                }
                const auto status =
                    static_cast<std::uint8_t>(forced >= 0 ? kind | (static_cast<unsigned>(forced) & 0xfU) : e.status);
                Found& f = latest[{port, static_cast<std::uint8_t>(status & 0x0fU)}].at(static_cast<std::size_t>(slot));
                if (at >= f.at) {
                    f.at = at;
                    f.size = kind == 0xc0 ? 2 : 3;
                    f.data = {status, byte(e.data1), kind == 0xc0 ? std::uint8_t{0} : byte(e.data2)};
                }
            }
        }
        for (const auto& [key, slots] : latest) {
            for (const Found& f : slots) {
                if (f.at < 0) {
                    continue;
                }
                if (f.size == 2) {
                    send(port, {f.data[0], f.data[1]});
                } else {
                    send(port, {f.data[0], f.data[1], f.data[2]});
                }
            }
        }
    }
}

void Player::stopOutput(const bool zeroControllers) {
    if (syncOut() && drive_ != Drive::Clock) {
        send(engine_->syncPort(), {0xfc}); // MIDI Stop, before the notes end (none on MIDI clock)
    }
    // every output port, whichever the streams use (two ports, a stream on either: suite ports)
    std::set<int> ports;
    const int outputs = engine_->platform() != nullptr ? engine_->platform()->outputPorts() : 0;
    for (int port = 0; port < outputs; ++port) {
        ports.insert(port);
    }
    if (clickOn_) {
        clickOff(); // the click sounding ends first
    }
    std::map<int, std::array<std::set<std::uint8_t>, 16>> byChannel;
    for (const auto& [port, channel, key] : engine_->notes_) {
        byChannel[port].at(static_cast<std::size_t>(channel)).insert(static_cast<std::uint8_t>(key));
        ports.insert(port);
    }
    for (const int port : ports) {
        for (unsigned ch = 0; ch < 16; ++ch) {
            if (const auto found = byChannel.find(port); found != byChannel.end()) {
                for (const std::uint8_t key : found->second.at(ch)) {
                    send(port, {static_cast<std::uint8_t>(0x90U | ch), key, 0});
                }
            }
            send(port, {static_cast<std::uint8_t>(0xb0U | ch), 123, 0});
        }
    }
    if (zeroControllers) {
        zeroOutput(ports);
    }
    engine_->notes_.clear();
    offs_.clear();
}

void Player::zeroOutput(const std::set<int>& ports) {
    // "Zero continuous controllers": the wheel to its centre, modulation and the pedal to 0, and
    // Reset All Controllers, on every channel
    for (const int port : ports) {
        for (unsigned ch = 0; ch < 16; ++ch) {
            const auto cc = static_cast<std::uint8_t>(0xb0U | ch);
            send(port, {static_cast<std::uint8_t>(0xe0U | ch), 0, 64});
            send(port, {cc, 1, 0});
            send(port, {cc, 64, 0});
            send(port, {cc, 121, 0});
        }
    }
}

void Player::silence() {
    // The auto-shuttle's wrap: the notes the playback has sounding end, in the order of a stop.
    // Notes held on the input and echoed (thru) and the metronome's click are not the playback's
    // and stay on.
    std::map<int, std::array<std::set<std::uint8_t>, 16>> byChannel;
    for (const Off& off : offs_.entries()) {
        if (engine_->notes_.erase({off.port, off.status & 0x0f, off.key}) > 0) {
            byChannel[off.port].at(static_cast<std::size_t>(off.status & 0x0fU)).insert(off.key);
        }
    }
    for (const auto& [port, channels] : byChannel) {
        for (unsigned ch = 0; ch < 16; ++ch) {
            for (const std::uint8_t key : channels.at(ch)) {
                send(port, {static_cast<std::uint8_t>(0x90U | ch), key, 0});
            }
        }
    }
    offs_.clear();
}

// ---- the metronome

// The metronome is a machine of its own that counts MIDI clocks (the DLL's words at 02B6 to
// 02BE, watched clock by clock: on or off, the clocks of a beat, the beats of the measure, the
// clocks into the measure; docs/reverse-engineering/state/clock-101.md).
//  - A start turns it on when its parameter is set (13 for a playback, 14 for a recording) and
//    sets it to the start position: the measure, and the whole MIDI clocks into it. A start
//    without the parameter leaves it as it is.
//  - Every MIDI Clock of the engine's clock (the sync output's counter) is a clock of the
//    metronome, playing or stopped. When the clocks into the measure are a whole number of beats
//    it clicks; then it counts one more, and at the end of the measure takes the meter of the
//    next one.
//  - A stop turns it off when its parameter is set then (13 for SeqPlayStop and SeqIdle, 14 for
//    SeqRecordStop). When it is not, the metronome goes on clicking after the stop, through the
//    next playbacks, until a stop finds the parameter set (suite metrorun).
//  - How long a click lasts is a place in the beat, read at every clock: duration 1 ends it one
//    clock before the next beat; otherwise it ends duration - 2 clocks into the beat (duration 2:
//    at once), and from one clock less than the beat on the next click ends it. The last clock of
//    a measure ends any click (suite metronome). Only that one clock ends it: a click that
//    sounds when a start sets the metronome past the place goes on to the next click.

void Player::metroMeter() {
    const MeterMap& meters = seq_->meterMap;
    const MeterEntry& e = meters.entries()[meters.indexAtMeasure(metroMeasure_)];
    // a beat in MIDI clocks: 24 to the quarter note, whatever the ppq
    metroBeat_ = std::max<std::int64_t>(static_cast<std::int64_t>(MeterMap::beatTicks(e, clockPpq_)) / clockTicks(), 1);
    metroBeats_ = std::max<std::int64_t>(e.numerator, 1);
}

void Player::metroInit(const Tick tick) {
    const std::uint16_t ppq = seq_->ppq;
    const MBT mbt = seq_->meterMap.toMBT(tick, ppq);
    metroMeasure_ = static_cast<int>(mbt.measure) - 1;
    metroMeter();
    const Tick start = measureStart(seq_->meterMap, mbt.measure, ppq);
    // the whole MIDI clocks from the measure's start: a start between two clocks counts from the
    // clock before (from tick 202 at 120 ppq the click of tick 240 comes at 242)
    metroCount_ = static_cast<std::int64_t>((tick - start) / std::max<Tick>(ppq / 24U, 1));
    metronome_ = true;
}

void Player::metroStop(const bool take) {
    if (seq_ != nullptr && seq_->param(take ? qp::kMetroRecord : qp::kMetroPlay) != 0) {
        metronome_ = false;
    }
}

void Player::metroClock() {
    const std::int64_t length = metroBeat_ * metroBeats_;
    const std::int64_t place = metroCount_ % metroBeat_;
    const int d = seq_->param(qp::kMetroDuration);
    // where in the beat a click ends, by the duration as it is now
    const std::int64_t ends = clickEnds(d, metroBeat_);
    if (clickOn_ && (place == ends || metroCount_ == length - 1)) {
        clickOff();
    }
    if (place == 0 && seq_->param(qp::kMetroVelocity) > 0 && d > 0) {
        if (clickOn_) {
            clickOff();
        }
        click();
        if (ends == 0) {
            clickOff();
        }
    }
    if (++metroCount_ >= length) {
        metroCount_ = 0;
        ++metroMeasure_;
        metroMeter();
    }
}

void Player::click() {
    // the click is a note like any other in the engine's table of notes on
    const int port = seq_->param(qp::kMetroPort);
    const Platform* p = engine_->platform();
    if (p == nullptr || port < 0 || port >= p->outputPorts()) {
        return;
    }
    const auto channel = static_cast<unsigned>(seq_->param(qp::kMetroChannel)) & 0xfU;
    const auto status = static_cast<std::uint8_t>(0x90U | channel);
    const std::uint8_t key = byte(seq_->param(qp::kMetroKey));
    if (!engine_->notes_.insert(Engine::NoteKey{port, static_cast<int>(channel), key}).second) {
        send(port, {status, key, 0});
    }
    send(port, {status, key, byte(seq_->param(qp::kMetroVelocity))});
    clickOn_ = true;
}

void Player::clickOff() {
    // the end of the click is the end of the metronome's note as it is set now: when the note was
    // changed while a click sounded, that click stays on until the stop
    clickOn_ = false;
    const int port = seq_->param(qp::kMetroPort);
    const auto channel = static_cast<unsigned>(seq_->param(qp::kMetroChannel)) & 0xfU;
    const std::uint8_t key = byte(seq_->param(qp::kMetroKey));
    if (engine_->notes_.erase({port, static_cast<int>(channel), key}) > 0) {
        send(port, {static_cast<std::uint8_t>(0x90U | channel), key, 0});
    }
}

/// A timer run during the count-in. The start call has set the metronome to Now, with the meter
/// there, and turned it on: the count-in's clicks are the metronome's, from the next MIDI Clock
/// of the sync counter on (clockTick). The beats left count from that clock. The count-in ends
/// at the first run where the position counter reaches the target the start set; the take
/// begins there, with the clock one tick before the start position.
std::uint16_t Player::countInLeft() const {
    // The DLL keeps a countdown of the count-in's ticks and reports its whole beats (watched,
    // millisecond by millisecond). The countdown starts at the count-in's length. The step that
    // was pending at the call takes its whole length off when it comes; from there the countdown
    // is the ticks left to the end.
    if (countInBeatTicks_ == 0) {
        return 0;
    }
    const std::int64_t p = clock_.value() + pOffset_;
    std::int64_t down = countInTarget_ - p;
    if (p < countInFirst_ || down > countInLength_) {
        down = countInLength_;
    }
    const std::int64_t left =
        std::clamp<std::int64_t>(down / static_cast<std::int64_t>(countInBeatTicks_), 0, countInBeats_);
    return static_cast<std::uint16_t>(left);
}

void Player::countInRun() {
    if (countInWaits_) {
        return;
    }
    if (clock_.value() + pOffset_ < countInTarget_) {
        return;
    }
    countIn_ = false;
    // (the auto-stop and the auto-shuttle are read as the take plays, so what the program set
    // during the count-in counts; suite countcalls)
    if (silent_) {
        // stopped during the count-in: the position runs on, nothing plays, and the auto-stop
        // time does not end it (the auto-shuttle still takes the position back)
        voices_.clear();
    }
    // the clock starts again at -1, whatever the start: the take's position is the clock plus
    // the start (Now 0 to 1000, with and without Song Position)
    base_ = static_cast<std::int64_t>(recordTick_);
    clock_.setValue(-1);
    tickBefore(lastRunMs_);
    pOffset_ = 0;
    // The take begins as a playback does: the MIDI Clock counter starts again, so the take's
    // first tick is a MIDI clock, and MIDI Start or Continue goes out now, not at the call. The
    // metronome is not set again: with parameter 14 it counts on from where the count-in left
    // it, and the clock that comes early moves its beats (a count-in begun just after the timer
    // started: its last click comes before the take, or a clock after its begin).
    syncDown_ = 1;
    takeDown_ = 241;
    takeLast_ = recordTick_;
    if (syncOut()) {
        send(engine_->syncPort(), {static_cast<std::uint8_t>(recordTick_ == 0 ? 0xfa : 0xfb)});
    }
    if (seq_->param(qp::kMetroRecord) == 0) {
        metronome_ = false;
    }
}

// ---- the transport

void Player::readEnds() {
    // The DLL reads parameters 23 to 27 at every step of a playback, not at the start: a stop
    // time, a rewind time or a flag that changes while it plays counts from the next step
    // (suite shuttlelive). With auto-stop the playback goes no further than the stop time. With
    // auto-rewind and auto-restart as well it wraps there; without auto-stop it never does, not
    // at the end of the song either.
    const bool autoStop = seq_->param(qp::kAutoStop) != 0 && drive_ == Drive::Timer;
    const bool shuttle = seq_->param(qp::kAutoRewind) != 0 && seq_->param(qp::kAutoRestart) != 0;
    const Tick stopTime = static_cast<Tick>(seq_->param(qp::kStopTime));
    loop_ = autoStop && shuttle;
    loopThru_ = stopTime;
    // (stopped during a count-in: the position runs on, and the stop time does not end it)
    stopAt_ = autoStop && !shuttle && !silent_;
    stopTick_ = stopTime;
    // A playback that had come to its stop time plays again when the stop time is no longer
    // behind it: moved on, or auto-stop turned off.
    if (ended_ && atEnd_ && atStop_ && (!stopAt_ || position() < static_cast<std::int64_t>(stopTick_))) {
        ended_ = false;
        atEnd_ = false;
        atStop_ = false;
        // (past the stop time Now went on in MIDI clocks: the next step is the next of those)
        stepNext_ = seq_->now + std::max<Tick>(seq_->ppq / 24U, 1);
    }
}

void Player::songPositionOnly(Sequence& sequence) {
    // a start that goes no further (SeqRecordStart without a stream left for the take): its
    // Song Position still goes out
    const std::uint16_t ppq = sequence.ppq;
    if (sequence.param(qp::kSendSpp) != 0 && ppq >= 4) {
        Tick tick = sequence.now;
        tick -= tick % (ppq / 4U);
        sequence.now = tick;
        const Tick beats = tick / (ppq / 4U);
        send(engine_->syncPort(),
             {0xf2, byte(static_cast<int>(beats & 0x7fU)), byte(static_cast<int>((beats >> 7) & 0x7fU))});
    }
}

bool Player::start(Sequence& sequence, const bool recording, const Drive drive, const bool resume) {
    if ((playing_ && !silent_) || waiting_) {
        return false;
    }
    // (a playback that SeqPlayStop stopped during its count-in starts like one that is stopped)
    playing_ = false;
    silent_ = false;
    seq_ = &sequence;
    recording_ = recording;
    drive_ = drive;
    firstStart_ = !everStarted_;
    everStarted_ = true;
    const std::uint16_t ppq = seq_->ppq;
    Tick tick = seq_->now;
    const bool spp = drive == Drive::Timer && seq_->param(qp::kSendSpp) != 0;
    if (spp && ppq >= 4) {
        tick -= tick % (ppq / 4U); // a start with Song Position begins on a MIDI beat
    }
    if (spp && ppq >= 4) {
        // (the rounding is a SeqSetNow, also when Now is on a MIDI beat already; a start without
        // it leaves the flag alone)
        seq_->setParam(qp::kNowJumped, 1);
    }
    seq_->now = tick;
    prepare();
    atStop_ = false;
    readEnds();
    // a recording's count-in: measures of the meter at the start; it ends one MIDI clock short of
    // them, counted on the position counter from the MIDI clock after it (rounded toward zero)
    countInBeats_ = 0;
    const MeterEntry& meter = seq_->meterMap.entries()[seq_->meterMap.indexAtTick(tick)];
    countInNumerator_ = std::max<std::uint8_t>(meter.numerator, 1);
    countInBeatTicks_ = MeterMap::beatTicks(meter, ppq);
    const auto clk = static_cast<std::int64_t>(std::max<std::uint16_t>(ppq / 24, 1));
    // (a take on MIDI clock or time code has no count-in)
    if (recording && !resume && drive == Drive::Timer && seq_->param(qp::kCountIn) > 0 && countInBeatTicks_ > 0) {
        const std::int64_t length = static_cast<std::int64_t>(seq_->param(qp::kCountIn)) * countInNumerator_ *
                                    static_cast<std::int64_t>(countInBeatTicks_);
        const std::int64_t position = clock_.value() + pOffset_;
        countInTarget_ = (position / clk + 1) * clk + length - clk;
        countInLength_ = length;
        // (after a start or a count-in's end that no tick has followed, the pending step is the
        // tick in place, which takes nothing off)
        countInFirst_ = position < 0 || arm_ ? std::numeric_limits<std::int64_t>::min() : countInTarget_ - length + clk;
        countInBeats_ = static_cast<std::uint16_t>(seq_->param(qp::kCountIn) * countInNumerator_);
        countInWaits_ = true;
        countIn_ = true;
    } else {
        countIn_ = false;
    }
    recordTick_ = tick;
    stopKept_ = false;
    takeFresh_ = recording && !resume;
    if (takeFresh_) {
        takeLast_ = tick; // (a take that goes on keeps its time: the last message's)
    }
    seek(tick);
    stepNext_ = tick;
    // the metronome: a start with its parameter set turns it on and sets it to the start; one
    // without leaves it as it is, clicking or not (a playback on MIDI clock does not touch it;
    // one on time code sets it when the code locks)
    const bool asTake = recording && !resume;
    if (drive == Drive::Timer && (countIn_ || seq_->param(asTake ? qp::kMetroRecord : qp::kMetroPlay) != 0)) {
        metroInit(tick); // (a count-in is the metronome, set at the call whatever parameter 14 says)
    }
    ended_ = false;
    offs_.clear();
    if (spp && ppq >= 4) {
        const Tick beats = tick / (ppq / 4U);
        send(engine_->syncPort(),
             {0xf2, byte(static_cast<int>(beats & 0x7fU)), byte(static_cast<int>((beats >> 7) & 0x7fU))});
    }
    // the start's position becomes the playback's. A start that waits for MIDI sync or time
    // code takes tick 0 for now: its position comes with the sync
    arrive(drive == Drive::Timer ? tick : 0);
    if (syncOut() && !countIn_ && drive == Drive::Timer) {
        // MIDI Start from tick 0, Continue from anywhere else (parameter 5 does not change it),
        // after the Song Position and what the streams send at a start; a take with a count-in
        // sends it when the count-in is over, a playback on time code when the code has locked,
        // and one on MIDI clock sends none
        send(engine_->syncPort(), {static_cast<std::uint8_t>(tick == 0 ? 0xfa : 0xfb)});
    }
    ranSince_ = false;
    atEnd_ = false;
    stopSent_ = false;
    base_ = 0;
    if (drive != Drive::Timer) {
        syncDown_ = 1;   // (any start sets the MIDI Clock counter; with these sources it then stands)
        waiting_ = true; // until the sync comes
        return true;
    }
    if (!countIn_) {
        // the clock is the playback position, counted from the timer's last run
        clock_.setValue(static_cast<std::int64_t>(tick));
        clock_.from(lastRunMs_);
        // the position counter starts at the start's MIDI clock, wherever in the clock the start
        // is: the end of a later count-in does not depend on it (starts from ticks 0 to 12)
        pOffset_ = -static_cast<std::int64_t>(tick % static_cast<Tick>(clockTicks()));
        // the first run after the start begins with a tick that does not move the position: it
        // brings the MIDI Clock counter from 1 to 0, and plays what is at the start
        syncDown_ = 1;
        takeDown_ = 241; // (the take's counter: one tick before, as the clock)
        arm_ = true;
    }
    tempoSeek(tick);
    playing_ = true; // the timer plays the events from the start on
    if (!recording && !loop_ && nextDue() == kNever) {
        // nothing at or after the start (an empty sequence, a start past the end): the playback
        // has ended already. It still runs until SeqIdle takes note and sends the stop output
        // (suite ports2, with SeqIdle in the same millisecond; state matrix, "ended", without)
        ended_ = true;
        atEnd_ = true;
    }
    return true;
}

// ---- external sync

void Player::go(const Tick from, const Tick streams, const std::int64_t code) {
    waiting_ = false;
    if (takeFresh_) {
        takeLast_ = from; // the take begins where the sync starts the playback
    }
    seq_->now = from;
    seek(streams);
    stepNext_ = from;
    if (drive_ == Drive::Code) {
        // time code has locked: the MIDI Clock counter starts again as at any start, and the
        // metronome is set to the position (the DLL's counters, watched)
        syncDown_ = 1;
        takeDown_ = 240; // (a take on time code: its first tick counts, no tick before)
        if (syncOut()) {
            send(engine_->syncPort(), {static_cast<std::uint8_t>(from == 0 ? 0xfa : 0xfb)});
        }
        if (seq_->param(takeFresh_ ? qp::kMetroRecord : qp::kMetroPlay) != 0) {
            metroInit(from);
        }
    }
    spanTick_ = from;
    clocks_ = 0;
    firstClock_ = true;
    clock_.setValue(static_cast<std::int64_t>(from));
    if (drive_ == Drive::Code) {
        // The clock on time code (the DLL's two accumulators, watched): the time that has run is
        // the code's time since the SMPTE offset; the time of the next tick is the start's, by
        // the tempo map. The start lies ahead of the code, so no tick is counted until the code
        // has come to it. The first tick is then the start's own.
        clock_.from(lastRunMs_, code - seq_->tempoMap.elapsedAt(from) * 64);
        clock_.inPlace();
    } else {
        clock_.from(lastRunMs_);
    }
    pOffset_ = 0;
    ended_ = false;
    tempoSeek(from);
    playing_ = true;
}

void Player::cancel() {
    if (waiting_) {
        waiting_ = false;
        if (seq_ != nullptr) {
            stopOutput(seq_->param(qp::kZeroControllers) != 0);
        }
    }
}

void Player::lockOutput(const Tick at) {
    soughtTo(at);
    if (seq_->param(qp::kSendSpp) != 0 && seq_->ppq >= 4) {
        const Tick beats = at / (seq_->ppq / 4U);
        send(engine_->syncPort(),
             {0xf2, byte(static_cast<int>(beats & 0x7fU)), byte(static_cast<int>((beats >> 7) & 0x7fU))});
    }
}

void Player::soughtTo(const Tick at) {
    if (seq_ == nullptr) {
        return;
    }
    seq_->now = at; // (the engine calls its own SeqSetNow here, which sets the flag)
    seq_->setParam(qp::kNowJumped, 1);
    seek(at);
    arrive(at);
}

void Player::arrive(const Tick at) {
    if (seq_ == nullptr) {
        return;
    }
    std::vector<const Stream*> streams;
    for (const Stream* st : seq_->streams()) {
        streams.push_back(st);
    }
    for (const Stream* st : streams) {
        if (!st->events().empty() && audible(*st)) {
            for (const int p : {sp::kPatch, sp::kVolume, sp::kPan}) {
                engine_->sendStreamParam(*st, p, true);
            }
        }
    }
    if (seq_->param(qp::kSearchBack) != 0) {
        if (at != 0 && seq_->param(qp::kNowJumped) != 0) {
            searchBack(at);
        }
        seq_->setParam(qp::kNowJumped, 0);
    }
}

void Player::clocks(const unsigned count, const bool held) {
    if (!playing_ || ended_ || drive_ != Drive::Clock || count == 0) {
        return;
    }
    clocks_ += count;
    if (!held) {
        scheduleClock();
    }
}

void Player::externalStop() {
    if (playing_) {
        ended_ = true;
    }
}

void Player::code(const std::int64_t moved) {
    if (!playing_ || drive_ != Drive::Code) {
        return;
    }
    // The clock's time is set to the code's. Only the time moves. The position is the ticks
    // counted, so SeqSetNow, a new tempo or SeqSetPPQ during the playback go on from where they
    // put it (state matrix, states codeplay and coderec; suite codemove).
    clock_.shift(moved);
}

/// MIDI clock: each clock plays the ticks of its span, ppq / 24 of them, in the playback's steps;
/// Now is then the tick of the last thing it played (a note's end too), or else ppq / 24 more than
/// before, but the first clock after Start or Continue does not move it (suite sync).
void Player::scheduleClock() {
    // (a clock's ticks are those of the engine's clock: SeqSetPPQ during the playback leaves them)
    const auto span = static_cast<Tick>(clockTicks());
    for (; clocks_ > 0 && !ended_; --clocks_) {
        // The take's counter on MIDI clock: the first clock after Start or Continue is the start
        // itself (the counter is 240 after it, and a take records from here on); every clock
        // after it brings the ticks of its span (the DLL's counter, watched clock by clock).
        if (firstClock_) {
            firstClock_ = false;
            takeDown_ = 240;
        } else {
            for (Tick i = 0; i < span; ++i) {
                takeTick();
            }
        }
        const Tick end = spanTick_ + span;
        while (stepNext_ < end) {
            step(stepNext_);
        }
        spanTick_ = end;
    }
}

/// A step of the playback, at tick `now`. The playback does nothing between its steps. At a step
/// Now is the step's tick; the notes whose end has come end; the tempo map is followed; then every
/// stream in turn plays the events that are due, by its index. Then the next step is set: one MIDI
/// clock of the sequence on, or sooner when something is known to come sooner. What changes
/// after that (an event inserted, a Time+ set, Now set) is found at that step, not before (the
/// DLL's step counter, watched; suites playtempo, playedit).
void Player::step(const Tick now) {
    seq_->now = now;
    while (!offs_.empty() && offs_.top().tick <= now) {
        noteOff(offs_.pop());
    }
    tempoStep(now);
    for (Voice& v : voices_) {
        while (due(v) <= now) {
            play(v, now);
        }
    }
    const Tick clk = std::max<Tick>(seq_->ppq / 24U, 1);
    const Tick next = std::min(nextDue(), tempoKnown_);
    stepNext_ = next > now && next - now < clk ? next : now + clk;
}

/// The playback up to the clock: its steps, in time order with the metronome, and where it goes no
/// further (the auto-shuttle's wrap, the auto-stop time, the end).
void Player::schedule() {
    const auto at = [this]() { return static_cast<Tick>(std::max<std::int64_t>(position(), 0)); };
    readEnds();
    for (;;) {
        if (ended_ && (!atEnd_ || stopAt_)) {
            break;
        }
        if (position() < 0) {
            break;
        }
        const Tick e = at();
        const Tick content = nextDue();
        if (loop_ && content >= loopThru_) {
            // the auto-shuttle: at its stop, on at its rewind time without a stop
            if (content == kNever && !silent_) {
                // (nothing is left to play before the stop time: SeqIdle ends the playback, as
                // without the shuttle; until then it steps on, and wraps at the stop time)
                ended_ = true;
                atEnd_ = true;
            }
            if (stepNext_ > e) {
                break;
            }
            if (stepNext_ < loopThru_) {
                step(stepNext_);
                continue;
            }
            // The wrap comes at the first step at or past the stop time (a stop time between two
            // steps wraps at the later one; a start past the stop time wraps at its first step).
            // The engine rewinds with its own SeqRewind: to the rewind time, or to 0 when Now,
            // which is the step's tick by then, is the rewind time already. So a rewind time
            // past the stop time wraps twice, to 0. The clock goes back to one tick before the
            // new position, keeping what it ran past the step (so passes come 0 or one run
            // late, by turns, at 120 bpm).
            const Tick from = stepNext_;
            const Tick home = static_cast<Tick>(seq_->param(qp::kRewindTime));
            const Tick to = from != home ? home : 0;
            const std::int64_t back = static_cast<std::int64_t>(from) - static_cast<std::int64_t>(to) + 1;
            if (silent_) {
                // stopped during the count-in: the position goes back as at any wrap, and
                // nothing goes out
                clock_.setValue(clock_.value() - back);
                seq_->now = to;
                tempoSeek(to);
                stepNext_ = to;
                continue;
            }
            silence();
            if (seq_->param(qp::kZeroControllers) != 0 && seq_->param(qp::kSearchBack) == 0) {
                // (with the search-back on the controllers are not zeroed: it sets them)
                std::set<int> ports;
                const int outputs = engine_->platform() != nullptr ? engine_->platform()->outputPorts() : 0;
                for (int port = 0; port < outputs; ++port) {
                    ports.insert(port);
                }
                zeroOutput(ports);
            }
            clock_.setValue(clock_.value() - back);
            ended_ = false;
            atEnd_ = false;
            // SeqRewind sets the flag, and the new position becomes the playback's: the streams'
            // parameters and the search-back go out
            seq_->setParam(qp::kNowJumped, 1);
            seq_->now = to;
            tempoSeek(to);
            seek(to);
            stepNext_ = to;
            arrive(to);
            continue;
        }
        const Tick stop = stopAt_ ? stopTick_ : kNever;
        const bool playsOn = (recording_ || drive_ == Drive::Code) && !stopAt_;
        if ((!playsOn || content != kNever) && (content >= stop || content == kNever)) {
            // the end, or the auto-stop time, whose events do not play
            if (content == kNever && !stopAt_) {
                // nothing is left to play: the playback has ended, wherever its clock is (a start
                // past the end ends at the first run). It steps on until SeqIdle sees it, and
                // plays again when something comes to be there to play.
                ended_ = true;
                atEnd_ = true;
            } else {
                if (content == kNever) {
                    if (lastTick() <= e) {
                        ended_ = true;
                        atEnd_ = true;
                        seq_->now = lastTick();
                    }
                    return;
                }
                // The auto-stop time: what lies at or after it does not play. The playback goes
                // on in its steps, with nothing to play, and has ended once it is there; Now is
                // not set to the stop time (a start at tick 99 with the stop at 100 steps on
                // 104, 109; suite autostop).
                if (stopTick_ <= e) {
                    ended_ = true;
                    atEnd_ = true;
                    atStop_ = true;
                    return;
                }
            }
        } else if (ended_) {
            ended_ = false; // (it had ended, and something is there to play again)
            atEnd_ = false;
        }
        if (stepNext_ > e) {
            break;
        }
        step(stepNext_);
    }
    if (ended_ && (!atEnd_ || stopAt_)) {
        return;
    }
}

void Player::opened(const std::uint32_t now) {
    // the clock and the position counter start at the first SeqOpen and carry over a SeqClose
    // and the next SeqOpen (a hundred close and open cycles, at every 1 ms phase); the timer's
    // start counts from one tick before
    if (!everOpened_) {
        everOpened_ = true;
        clock_.setValue(0);
        pStarted_ = false;
        pOffset_ = 0;
    }
    // the running tempo is 100 bpm again; a playback that runs (started while the ports were
    // closed) follows it until the tempo map changes it (suite openclose)
    setRunningTempo(kDefaultTempo);
    if (engine_->srcClock() == 0) {
        ratio_ = kDefaultRatio; // (with MIDI sync or time code selected the clock keeps its ratio)
    }
    clockPpq_ = kDefaultPpq;
    tickBefore(now);
    lastRunMs_ = now;
}

void Player::created() noexcept {
    if (!pStarted_) {
        pStarted_ = true;
        pOffset_ = -1 - clock_.value();
    }
}

void Player::advance(const std::uint32_t now) {
    // The clock counts its ticks one by one, at the running tempo, stopped or playing, and each
    // tick does its work at once: within a run the MIDI Clocks and what a playback plays go out
    // in tick order.
    if (arm_) {
        arm_ = false;
        tick();
    }
    // (on time code the timer moves the clock between quarter frames, and on when the code
    // stops; the tempo ratio does not count there)
    const bool onCode = playing_ && drive_ == Drive::Code;
    if (onCode) {
        clock_.runBy(
            now, static_cast<std::int64_t>(now - lastRunMs_) * codePart_ / codePeriod_, [this]() { return tickSize(); },
            [this]() { tick(); });
    } else {
        clock_.run(now, perMs(), [this]() { return tickSize(); }, [this]() { tick(); });
    }
    lastRunMs_ = now;
    ranSince_ = true;
}

void Player::tick() {
    // The MIDI Clock counter and the metronome take the timer's ticks only while the clock source
    // is the internal timer. With MIDI sync or time code as the source they stand still, stopped
    // or playing, except in a playback on time code: its ticks are the clock's, counted as the
    // code's time moves on.
    if (playing_ && drive_ == Drive::Code) {
        engine_->codeTick(); // (the engine's count of quarter frames runs with these ticks)
    }
    const bool onCode = playing_ && !ended_ && drive_ == Drive::Code;
    if (engine_->srcClock() == 0 || onCode) {
        clockTick();
    }
    if (!playing_ || countIn_ || drive_ == Drive::Clock || seq_ == nullptr || engine_->platform() == nullptr) {
        return;
    }
    readEnds();
    if (!ended_ || (atEnd_ && !stopAt_)) {
        schedule();
    } else if (atEnd_) {
        pastEnd();
    }
}

void Player::takeTick() {
    if (--takeDown_ <= 0) {
        takeDown_ = 240;
        if (!countIn_) {
            takeLast_ += 240;
        }
    }
}

void Player::clockTick() {
    // The MIDI Clock of the sync output: a counter of its own, the clock's ppq / 24 ticks long,
    // that every tick counts down, stopped or playing, sync output on or off. At 0 it starts
    // again and, with parameter 6 of the playing sequence set, a MIDI Clock goes out. It begins
    // at 0, so the first tick sends one; a playback start sets it to 1 (the DLL's counter,
    // watched run by run; suite syncout).
    // The take's counter of the ticks since its last message counts with it. At 0 it starts again
    // at 240 and the take's time moves on by as much; it does so stopped as well, so a take that
    // was stopped and started again goes on 240 ticks later for every time it ran out.
    takeTick();
    if (--syncDown_ <= 0) {
        syncDown_ += clockTicks();
        ++syncClocks_;
        if (syncOut()) {
            send(engine_->syncPort(), {0xf8});
        }
        // (a count-in does not end before the first MIDI Clock after the start call)
        if (countIn_ && countInWaits_) {
            countInWaits_ = false;
        }
        // the metronome counts the same MIDI clocks, playing or stopped; a count-in's clicks are
        // its clicks
        if (metronome_ && seq_ != nullptr && engine_->platform() != nullptr) {
            metroClock();
        }
    }
}

void Player::pastEnd() {
    // past the end, until SeqIdle sees it, the playback steps on with nothing to play: Now moves
    // in whole MIDI clocks, and the tempo map is followed as before (state matrix, "ended").
    // Past the auto-stop time it is not: the tempo stays what it was there (suite stoptempo).
    const auto clk = static_cast<std::int64_t>(std::max<Tick>(seq_->ppq / 24U, 1));
    if (!stopAt_ && tempoKnown_ != kNever && position() >= static_cast<std::int64_t>(tempoKnown_)) {
        seq_->now = tempoKnown_;
        tempoStep(seq_->now);
    }
    if (position() >= static_cast<std::int64_t>(seq_->now) + clk) {
        seq_->now += static_cast<Tick>((position() - static_cast<std::int64_t>(seq_->now)) / clk * clk);
        if (!stopAt_) {
            tempoStep(seq_->now);
        }
    }
}

void Player::timer() {
    if (playing_ && seq_ != nullptr) {
        readEnds();
    }
    if (playing_ && ended_ && atEnd_ && seq_ != nullptr) {
        if (!stopAt_ && drive_ == Drive::Timer && engine_->platform() != nullptr) {
            schedule();
        } else {
            pastEnd();
        }
        return;
    }
    if (!playing_ || ended_ || seq_ == nullptr || engine_->platform() == nullptr) {
        return;
    }
    if (countIn_) {
        countInRun();
        return;
    }
    if (drive_ == Drive::Clock) {
        return; // the clocks play what they span when they come in
    }
    if (drive_ == Drive::Code) {
        // the ticks of the run have played (tick())
        return;
    }
    schedule();
}

bool Player::countingIn() const {
    return playing_ && recording_ && countIn_;
}

Tick Player::takeStamp() {
    // The take keeps time by itself (the DLL's words at 4332 and 6568, watched): the time of the
    // last message it recorded, and a counter that every tick of the clock counts down from 240.
    // A message is recorded at that time plus the ticks counted, and the counter starts again.
    // So the take's times do not follow Now: SeqSetNow and the auto-shuttle's wrap leave them
    // alone (suite takeclock). A start sets the counter to 241, one tick before; until a tick
    // has come, and during the count-in, a message is recorded at the start.
    if (!countIn_ && takeDown_ <= 240) {
        takeLast_ += static_cast<Tick>(240 - takeDown_);
        takeDown_ = 240;
    }
    return takeLast_;
}

std::uint16_t Player::idle(const bool take) {
    if (!playing_ || silent_ || seq_ == nullptr) {
        return 0; // (a playback always has its sequence: forget() ends it)
    }
    readEnds();
    deliver(); // before the stop output of a playback that has ended
    if (!playing_ || (!ended_ && !stopKept_)) {
        return 0;
    }
    stopKept_ = false;
    playing_ = false;
    ended_ = false;
    if (!stopSent_) {
        stopOutput(seq_->param(qp::kZeroControllers) != 0);
    }
    stopSent_ = false;
    metroStop(take);
    tickBefore(lastRunMs_);
    // (auto-rewind does not move Now here: the engine rewinds only at the auto-shuttle's wrap,
    // and a program that wants Now back after the end calls SeqRewind, which honours it)
    return 1;
}

void Player::jump(const Tick tick) {
    // Now is set during the playback: only the position moves. The streams keep their indexes and
    // the next step comes when it was due, so what is behind the new position plays late at that
    // step, and what was played is not played again (suite playedit).
    if (countIn_) {
        // During a count-in nothing plays yet and the position counter counts toward the
        // count-in's end: Now is set as while stopped, and the take begins there when the
        // count-in is over. The streams keep the places the start gave them, so what lies before
        // the new Now plays at the take's first step (suite countcalls).
        recordTick_ = tick;
        stepNext_ = tick;
        seq_->now = tick;
        return;
    }
    const std::int64_t into = position() - static_cast<std::int64_t>(seq_->now);
    clock_.setValue(static_cast<std::int64_t>(tick) + into - base_);
    stepNext_ = tick + (stepNext_ - seq_->now);
    spanTick_ = tick + (spanTick_ - seq_->now); // (on MIDI clock: the next clock's span moves with it)
    // (the metronome counts MIDI clocks, not the position: its clicks come when they were due)
    seq_->now = tick;
}

bool Player::stop(const bool take) {
    if (seq_ == nullptr || (!waiting_ && !playing_) || silent_) {
        return false;
    }
    if (playing_ && countIn_) {
        // SeqPlayStop during a count-in: the stop output goes out and to the engine's functions
        // the playback is stopped (a second stop and SeqRecordStop do nothing, SeqPlayStart
        // starts). But the count-in counts on to its end, and the position then runs as a
        // take's does, with the tempo map and the metronome, and nothing plays (suite
        // countcalls).
        silent_ = true;
        stopOutput(seq_->param(qp::kZeroControllers) != 0);
        metroStop(take);
        // The stop brings the position counter up to the tick: it adds what has gone by of the
        // step that was pending. A count-in begun before that step came counts the whole step
        // when it comes, so those ticks count twice and the count-in ends that much sooner
        // (watched: the count-in's countdown changes at the stop by 0, +1, -1, -2 or -3 with
        // the ticks left to the step). After a start or a count-in's end that no tick has
        // followed, the pending step is the tick in place: one tick less has gone by than none.
        if (!ranSince_) {
            const std::int64_t clk = clockTicks();
            const std::int64_t p = clock_.value() + pOffset_;
            std::int64_t gone = p % clk;
            if (arm_ || p < 0) {
                gone = firstStart_ ? 0 : -1;
            }
            countInTarget_ -= gone;
            countInLength_ -= gone;
        }
        return true;
    }
    if (waiting_) {
        // SeqPlayStop from the callback of a start that waits for its sync: the stop output goes
        // out and the start is over, though its call goes on asking the callback until that
        // gives up
        waiting_ = false;
        stopOutput(seq_->param(qp::kZeroControllers) != 0);
        return true;
    }
    // (the running tempo stays where the playback was)
    playing_ = false;
    ended_ = false;
    stopOutput(seq_->param(qp::kZeroControllers) != 0);
    metroStop(take);
    // the clock counts on from one tick before the timer's last run; when no run came since the
    // start, from the start's (the last run itself)
    if (ranSince_) {
        tickBefore(lastRunMs_);
    }
    return true;
}

void Player::cancelCountIn() noexcept {
    countIn_ = false;
    playing_ = false;
    silent_ = false;
}

void Player::forget(const Sequence& sequence) noexcept {
    if (seq_ == &sequence) {
        seq_ = nullptr;
        playing_ = false;
        silent_ = false;
        ended_ = false;
        metronome_ = false; // (the DLL goes on reading the sequence that is gone)
        offs_.clear();
    }
}

} // namespace libseq
