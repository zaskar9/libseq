// libseq: external sync (SeqSetSrcClock, and SeqPlayStart with MIDI sync or MIDI Time Code; TTSSEQ
// 1.01).
//
// Found with the probe and scripted input (suites sync and mtc; ttsseq-api.md, External sync).
//
// MIDI sync (source 1). The start sends the streams' parameters and the search-back for Now, then
// waits for Start or Continue, calling back (2, 0, 0) once and (5, 0, 0) over and over. Start
// plays from tick 0, Continue from the last Song Position that came in (kept until then, while
// stopped or playing), else from Now; a Song Position during the wait, and Continue, send the
// search-back for the new position. A Stop during the wait is kept: the playback ends at once.
// Each clock plays the next ppq / 24 ticks at the timer's next run (Player::scheduleClock); the
// tempo map plays no part. Stop ends the playback; SeqIdle reports it.
//
// MIDI Time Code (source 3; ttsseq-api.md, Timing, and the comment further down). The start
// calls back (3, 0, 0) once and (5, 0, 0) while it has no lock. Input is taken at the timer's
// runs. A label is tried once two groups began in order; it must be of the engine's frame
// rate (the one set last, in whatever sequence), and the start it leads to must have a Song Position. At the lock the
// streams' parameters, the Song Position of the start ahead and its search-back go out, and the callback gets (4,
// seconds * 256 + frames, hours * 256 + minutes) of the code from then on. The chase runs until the count of quarter
// frames is ChaseDelay past the label; the start call returns then. The playback follows the count; the next SeqIdle
// ends it when the code is lost for FlywheelAmount or has jumped. A start that gives up sends the stop output.
#include "playback.hpp"

#include "libseq/engine.hpp"

#include <algorithm>
#include <cmath>

namespace libseq {

namespace {

/// The frames a second the code's label counts, by the code's rate (0 to 3).
double nominal(const int rate) noexcept {
    switch (rate) {
    case 0:
        return 24.0;
    case 1:
        return 25.0;
    default:
        return 30.0;
    }
}

/// The code rate of a sequence's frame rate (SeqSetFPS).
int rateOf(const std::uint16_t fps) noexcept {
    switch (fps) {
    case 24:
        return 0;
    case 25:
        return 1;
    case 29:
        return 2;
    default:
        return 3;
    }
}

} // namespace

bool Engine::setSrcClock(const std::uint16_t source) {
    if (source != kSourceInternal && source != kSourceMidi && source != kSourceCode) {
        return false;
    }
    if (player_->running() || player_->waiting()) {
        return false; // not while the transport runs, or a start waits for its sync
    }
    clockSource_ = source;
    restartTimer(); // (the DLL's timer start count goes up, and its clock begins again)
    code_.part = 0; // (and the timer's part is the timer's period again)
    return true;
}

bool Engine::setFrameRate(const SeqHandle seq, const std::uint16_t fps) {
    Sequence* s = sequence(seq);
    if (s == nullptr || !s->setFps(fps)) {
        return false;
    }
    codeRate_ = fps;
    return true;
}

bool Engine::setFrameOffset(const SeqHandle seq, const std::uint32_t frames) {
    Sequence* s = sequence(seq);
    if (s == nullptr) {
        return false;
    }
    s->frameOffset = frames;
    codeOffset_ = frames;
    return true;
}

double Engine::offsetSeconds(const Sequence& s) {
    const HMSF t = framesToHMSF(s.frameOffset, s.fps);
    return ((t.hours * 60.0 + t.minutes) * 60.0 + t.seconds) + t.frames / nominal(rateOf(s.fps));
}

// ---- MIDI sync

bool Engine::startOnClock(Sequence& s, const StartProc& callback, const bool recording, const bool resume) {
    if (!player_->start(s, recording, Player::Drive::Clock, resume)) {
        return false;
    }
    clockSync_.waiting = true;
    clockSync_.go = 0;
    clockSync_.held = 0;
    clockSync_.sought.reset();
    clockSync_.stopKept = false;
    if (clockSync_.position) {
        // a Song Position that came while stopped is taken now, as one that comes during the wait
        clockSync_.sought = clockSync_.position;
        player_->soughtTo(*clockSync_.position);
    }
    bool first = true;
    while (clockSync_.go == 0) {
        const bool giveUp = callback && callback(first ? startproc::kWaitSync : startproc::kWaiting, 0, 0) != 0;
        // (the callback may have destroyed the sequence, with SeqClose or SeqDestroySeq: the DLL
        // goes on waiting for a sequence that is gone; libseq gives the start up)
        if (giveUp || !alive(s)) {
            clockSync_.waiting = false;
            player_->cancel();
            return false;
        }
        first = false;
        if (platform_ == nullptr) {
            break;
        }
        platform_->wait();
    }
    clockSync_.waiting = false;
    if (!player_->waiting()) {
        return false; // the callback stopped the start with SeqPlayStop before the sync came
    }
    Tick from = 0;
    if (clockSync_.go == 2) {
        // Continue: from the Song Position, which became the playback's position when it was
        // taken; with none the playback goes on from Now, which becomes its position now,
        // without a jump
        from = clockSync_.position.value_or(s.now);
        if (!clockSync_.sought) {
            player_->arrive(from);
        }
    } else {
        s.setParam(qp::kNowJumped, 1); // Start: the engine's own SeqSetNow to tick 0
    }
    clockSync_.position.reset();
    // A Start begins at tick 0, and the streams go back there with it, unless a Song Position
    // came during the wait: then they stay where it put them, and what lies before does not play.
    player_->go(from, clockSync_.sought.value_or(from));
    player_->clocks(clockSync_.held, true);
    if (clockSync_.stopKept) {
        // a Stop that came during the wait does not stop what the Start begins: the playback (or
        // the take) runs, and the next SeqIdle ends it
        player_->keptStop();
    }
    return true;
}

void Engine::syncInput(const std::span<const std::uint8_t> message) {
    if (clockSource_ == kSourceCode && message[0] == 0xf1 && message.size() > 1) {
        quarterFrame(message[1]);
        return;
    }
    if (clockSource_ != kSourceMidi) {
        return; // on the internal clock, MIDI sync is ignored
    }
    Sequence* s = sequence(current_);
    switch (message[0]) {
    case 0xf8:
        if (clockSync_.waiting) {
            if (clockSync_.go != 0) {
                ++clockSync_.held; // taken with the Start: they play with the next clock
            }
        } else {
            player_->clocks(1, false);
        }
        break;
    case 0xfa:
    case 0xfb:
        if (clockSync_.waiting && clockSync_.go == 0) {
            clockSync_.go = message[0] == 0xfa ? 1 : 2;
        }
        break;
    case 0xfc:
        if (clockSync_.waiting) {
            clockSync_.stopKept = true;
        } else {
            player_->externalStop();
        }
        break;
    case 0xf2:
        if (message.size() > 2 && s != nullptr) {
            const Tick sixteenths = message[1] | (Tick{message[2]} << 7);
            clockSync_.position = sixteenths * (s->ppq / 4U);
            if (clockSync_.waiting) {
                clockSync_.sought = clockSync_.position;
                player_->soughtTo(*clockSync_.position);
            }
        }
        break;
    default:
        break;
    }
}

// ---- MIDI Time Code
//
// The engine reads one label, at the lock. From then on it counts quarter frames by its own
// clock, at every tick of it, with code or without, and a quarter frame that comes in corrects
// the count by the difference between its piece and the count, taken to the nearest of eight.
// Labels are checked against the count. (Written from the description in ttsseq-api.md, Timing,
// "How the engine follows time code"; the suites mtc, mtcbreaks, codemove, codeend and codegap
// are recorded on the DLL.)

double Engine::codeTicks(const Sequence& s, const double seconds) {
    return ticksAfter(s, seconds - offsetSeconds(s));
}

double Engine::ticksAfter(const Sequence& s, const double seconds) {
    // the tick, with its fraction, that lies so many seconds after the beginning, by the tempo map
    if (seconds <= 0) {
        return 0;
    }
    const double units = seconds * 1e6 * s.ppq;
    const Tick base = s.tempoMap.tickAt(static_cast<std::uint64_t>(units), 0, 1, false);
    const double tick = 6e9 / std::max<double>(s.tempoMap.tempoAt(base), 1.0);
    return static_cast<double>(base) + (units - static_cast<double>(s.tempoMap.elapsedAt(base))) / tick;
}

void Engine::codeMove(const std::int64_t quarters) {
    // the count and the code's time move together; for drop frame a quarter frame's time has a
    // remainder in 999ths, carried and rounded to the nearest
    CodeSync& c = code_;
    c.count += quarters;
    c.n += quarters * c.unit;
    if (c.rest != 0) {
        c.carry += quarters * c.rest;
        while (c.carry > 499) {
            c.carry -= 999;
            ++c.n;
        }
        while (c.carry < -499) {
            c.carry += 999;
            --c.n;
        }
    }
}

void Engine::codeCatchUp() {
    // the count runs with the clock: a quarter frame is counted for each quarter frame's time
    // the clock has moved past the code's time
    CodeSync& c = code_;
    while (c.n <= c.t - c.unit) {
        codeMove(1);
        ++c.since;
    }
    if (c.since >= 4) {
        c.inOrder = 0;
    }
}

std::int64_t Engine::codePart() const {
    // what a timer run adds to the clock on time code: the timer's period, until the code's
    // speed has been measured
    return code_.part != 0 ? code_.part : static_cast<std::int64_t>(timerPeriod_) * (player_->codePerMs() / 64);
}

void Engine::codeSet(const bool measure) {
    // The clock's time is the code's. On the way the engine measures the code's speed, so that
    // its timer moves the clock at the code's pace between quarter frames (SyncAllowRateTweak).
    // It keeps a reference, the code's time when it last measured, and the sum of the
    // corrections since. Once the clock has moved by 128 timer parts by itself, and the
    // corrections add up to 8 parts or more, the part becomes what the code moved per run, if
    // that is between half and twice the timer's period.
    CodeSync& c = code_;
    if (!measure || !options_.syncAllowRateTweak) {
        c.ref = c.n;
        c.sum = 0;
    } else {
        const std::int64_t part = codePart();
        const std::int64_t code = c.n - c.ref;
        c.sum += c.n - c.t;
        const std::int64_t clock = code - c.sum;
        const auto u32 = [](const std::int64_t v) { return static_cast<std::uint32_t>(v); };
        if (u32(clock) >= u32(128 * part) && (u32(std::abs(c.sum)) >= u32(8 * part) || u32(code) >= 0xe0000000U)) {
            const std::int64_t runs = std::max<std::int64_t>(clock / part, 1);
            const std::int64_t measured = (code + runs / 2) / runs;
            const std::int64_t period = static_cast<std::int64_t>(timerPeriod_) * (player_->codePerMs() / 64);
            if (measured >= period / 2 && measured <= period * 2) {
                c.part = measured;
            }
            c.ref = c.n;
            c.sum = 0;
        }
    }
    if (c.following) {
        player_->code((c.n - c.t) * 64);
    }
    c.t = c.n;
    c.since = 0;
    player_->setCodePart(codePart() * 64, timerPeriod_);
}

void Engine::codeLost() {
    // the code stopped, or jumped: a chase goes back to waiting; in a playback the end is noted
    // and the next SeqIdle ends it
    CodeSync& c = code_;
    if (c.chasing) {
        c.chasing = false;
        c.waiting = true;
        c.inOrder = 0;
    } else if (c.following) {
        player_->keptStop();
    }
}

void Engine::codeTick() {
    // What a tick of the clock brings on time code, before the playback's own work: the count
    // catches up, lost code is noted, and a chase that has come far enough is over. The engine
    // does this at ticks, not at timer runs: at a tempo where a tick is longer than the timer's
    // period, a run without a tick does none of it.
    CodeSync& c = code_;
    if (!c.chasing && !c.following) {
        return;
    }
    codeCatchUp();
    if (c.since > c.flywheel) {
        codeLost();
    }
    if (c.chasing && c.ready && c.count >= c.endCount) {
        c.due = true;
    }
}

void Engine::codeRun(const std::uint32_t now) {
    CodeSync& c = code_;
    if (c.following && !player_->playing()) {
        c.following = false;
    }
    if ((c.waiting || c.chasing) && !player_->waiting()) {
        c.waiting = false;
        c.chasing = false;
    }
    if (c.chasing || c.following) {
        // (on time code the timer moves the clock by its part, whatever the tempo ratio)
        c.t += static_cast<std::int64_t>(now - c.lastMs) * codePart() / static_cast<std::int64_t>(timerPeriod_);
        // During a chase the clock counts ticks of its own, from the code's time at the lock
        // on, at the running tempo. (In a playback the ticks are the playback's: Player::tick.)
        const std::int64_t tick = std::max<std::int64_t>(player_->tickLength() / 64, 1);
        while (c.chasing && !c.due && c.next <= c.t) {
            codeTick();
            c.next += tick;
        }
    }
    c.lastMs = now;
}

void Engine::codeLock(const Sequence& s, const std::int64_t frame) {
    // A label is tried while the start waits. `frame` is the frame that begins with this
    // quarter frame: the label's, which named the group before, plus 2.
    CodeSync& c = code_;
    const auto refuse = [&c]() {
        c.waiting = true;
        c.chasing = false;
        c.inOrder = 0;
    };
    if (((c.field[3] >> 5) & 3) != rateOf(codeRate_)) {
        refuse();
        return;
    }
    // The playback will start where the code is after the chase, and not before the offset.
    // The offset here is the engine's own; the start position below comes from the sequence's.
    const auto offset = static_cast<std::int64_t>(codeOffset_);
    const std::int64_t chase = (static_cast<std::int64_t>(std::clamp(chaseDelay_, 5U, 50U)) * c.frames + 5) / 10;
    const std::int64_t target = std::max(frame + chase, offset);
    // the start position for the target: one MIDI beat past it, rounded down to a MIDI beat (a
    // target at the offset starts at the beginning); its Song Position must fit 14 bits
    const auto beat = static_cast<Tick>(std::max<std::uint16_t>(s.ppq / 4, 1));
    Tick start = 0;
    const std::int64_t past = target - static_cast<std::int64_t>(s.frameOffset);
    if (past > 0) {
        // (the sequence's frames: 29 is 30 drop frame, 29.97 frames a second)
        const double rate = s.fps == 29 ? 30000.0 / 1001.0 : static_cast<double>(s.fps);
        const auto tick = static_cast<Tick>(std::floor(ticksAfter(s, static_cast<double>(past) / rate)));
        start = (tick / beat + 1) * beat;
    }
    if (start / beat > 0x3fff) {
        refuse();
        return;
    }
    c.start = start;
    player_->lockOutput(start);
    c.count = 4 * frame;
    const std::int64_t tick = player_->tickLength() / 64;
    c.endCount = 4 * target - (tick + c.unit - 1) / c.unit;
    c.n = (frame - offset) * 4 * c.unit;
    c.carry = 0;
    c.t = c.n;
    c.next = c.n; // (the clock's next tick is due at once)
    c.ref = c.n;
    c.sum = 0;
    c.since = 0;
    player_->setCodePart(codePart() * 64, timerPeriod_);
    c.waiting = false;
    c.ready = false;
    c.due = false;
    c.locked = true;
    c.chasing = true;
    if (platform_ != nullptr) {
        c.lastMs = platform_->milliseconds();
    }
}

void Engine::quarterFrame(const std::uint8_t data) {
    CodeSync& c = code_;
    const Sequence* s = player_->sequence();
    if (c.following && !player_->playing()) {
        c.following = false;
    }
    if ((c.waiting || c.chasing) && !player_->waiting()) {
        c.waiting = false;
        c.chasing = false;
    }
    if (c.chasing || c.following) {
        codeCatchUp();
    } else if (!c.waiting) {
        return;
    }
    const int piece = data >> 4;
    const auto bits = static_cast<std::uint8_t>(data & 0x0fU);
    if (piece != c.expect) {
        c.inOrder = 0;
    }
    c.expect = (piece + 1) & 7;
    std::int64_t labelled = -1; // the frame a label says begins here
    if (piece == 0 && c.inOrder == 2) {
        // two groups began in order before this one: the four fields are a label
        const int hours = c.field[3] & 0x1f;
        const int minutes = c.field[2] & 0x3f;
        const int seconds = c.field[1] & 0x3f;
        const int frames = c.field[0] & 0x1f;
        std::int64_t named = (seconds - 60) * c.frames + frames; // (the last minute before midnight)
        if (hours != 23 || minutes != 59) {
            named = ((hours * 60LL + minutes) * 60 + seconds) * c.frames + frames;
            if (rateOf(codeRate_) == 2) {
                // drop frame: the label leaves out two numbers at every minute but each tenth;
                // the frame number counts the frames that are there
                const std::int64_t tens = named / 18000;
                std::int64_t rest = named % 18000;
                for (std::int64_t minute = 9; minute >= 1; --minute) {
                    if (rest >= 1800 * minute + 2) {
                        rest -= 2 * minute;
                        break;
                    }
                }
                named = rest + tens * 17982;
            }
        }
        c.phase = static_cast<int>(named & 1) * 4;
        labelled = named + 2;
        if (c.waiting) {
            if (s != nullptr) {
                codeLock(*s, labelled);
            }
            c.field[0] = bits;
            return;
        }
    } else if (piece == 0) {
        ++c.inOrder;
    }
    auto& field = c.field.at(static_cast<std::size_t>(piece / 2));
    field = piece % 2 == 0 ? bits : static_cast<std::uint8_t>(field | (bits << 4U));
    if (c.waiting) {
        return;
    }
    // chasing or following: the piece says where in its group of eight the count should be
    const auto move = static_cast<std::int64_t>(((piece - static_cast<int>(c.count & 7) + c.phase + 3) & 7) - 3);
    if (labelled >= 0) {
        if (static_cast<std::int16_t>(move) != static_cast<std::int16_t>(4 * labelled - c.count)) {
            if (++c.wrong > 2) {
                c.wrong = 0;
                codeLost(); // the third label in a row that does not fit: the code has jumped
                return;
            }
        } else {
            c.wrong = 0;
        }
    }
    codeMove(move);
    codeSet(c.since < 50); // (after 50 or more counted with no quarter frame the reference starts again)
}

bool Engine::startOnCode(Sequence& s, const StartProc& callback, const bool recording, const bool resume) {
    if (!player_->start(s, recording, Player::Drive::Code, resume)) {
        return false;
    }
    // a start clears the flags and the count of groups; what else the decoder holds stays
    CodeSync& c = code_;
    c.inOrder = 0;
    c.chasing = false;
    c.following = false;
    c.locked = false;
    c.ready = false;
    c.due = false;
    c.waiting = true;
    c.frames = static_cast<std::int64_t>(nominal(rateOf(codeRate_)));
    const std::int64_t unit = player_->codePerMs() / 64 * 250 / c.frames;
    const bool drop = rateOf(codeRate_) == 2;
    c.unit = drop ? unit * 1000 / 999 : unit;
    c.rest = drop ? unit * 1000 % 999 : 0;
    c.flywheel = (c.frames * static_cast<std::int64_t>(std::clamp(flywheel_, 1U, 50U)) + 1) * 2 / 5;
    if ((callback && callback(startproc::kWaitCode, 0, 0) != 0) || !alive(s)) {
        c.waiting = false;
        player_->cancel();
        return false;
    }
    for (;;) {
        if (c.due) {
            break;
        }
        c.ready = true;
        std::uint32_t r = 0;
        if (c.locked) {
            // (once a lock was made the callback hears the code's time, also while a lost lock
            // is waited for again)
            std::int64_t frames = std::max<std::int64_t>(c.count, 0) / 4;
            if (rateOf(codeRate_) == 2) {
                // (drop frame: back to the label's numbers, which leave two out at most minutes)
                const std::int64_t rest = frames % 17982;
                frames += 18 * (frames / 17982) + (rest >= 2 ? 2 * ((rest - 2) / 1798) : 0);
            }
            const std::int64_t whole = frames / c.frames;
            const auto h = static_cast<unsigned>(whole / 3600);
            const auto m = static_cast<unsigned>(whole / 60 % 60);
            r = callback
                    ? callback(startproc::kLocking, static_cast<std::uint16_t>((whole % 60) * 256 + frames % c.frames),
                               static_cast<std::uint16_t>(h * 256 + m))
                    : 0;
        } else if (callback) {
            r = callback(startproc::kWaiting, 0, 0);
        }
        if (r != 0 || !alive(s) || platform_ == nullptr) {
            c.waiting = false;
            c.chasing = false;
            player_->cancel();
            return false;
        }
        platform_->wait();
    }
    c.due = false;
    c.chasing = false;
    player_->go(c.start, c.start, c.t * 64);
    c.following = true;
    return true;
}

} // namespace libseq
