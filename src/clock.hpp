// libseq: the engine's clock (TTSSEQ 1.01).
//
// Found in virtual time (tools/ttsprobe/wine/mmsystem16-vtime.patch): the DLL's timer, its clock
// and the MIDI devices run on a millisecond clock that moves only where the probe waits, so a run
// gives the same output to the millisecond every time. Each rule below reproduces the DLL in
// every case tried (ttsseq-api.md, Timing, lists the cases and what each rule rules out).
//
// The engine keeps one tick counter: the playback position while playing, a free-running clock
// while stopped. It starts at 0 at the first SeqOpen and carries over SeqClose and the next
// SeqOpen. At every timer run it counts the ticks the time since the last run makes, one by one,
// and keeps the rest. Its tempo, tempo ratio and ppq are the engine's own, not a sequence's
// (Player). When its timer starts (at SeqOpen, SeqSetPlayingSeq and every Cakewalk load), the
// next run counts a tick at once and counts on from that moment; so does the run after a stop
// (unless no run came since the start) and after the end of a count-in, at -1. A playback start
// counts from the last run itself. Its MIDI clocks (ppq / 24 ticks) begin the count-in and set
// its clicks; the MIDI Clock of the sync output has a counter of its own (Player::tick).
#pragma once

#include <cstdint>

namespace libseq {

class TickClock {
public:
    /// Time is kept in units of 1 / (1000 * ppq * the tempo ratio) of a millisecond (a tempo ratio
    /// of 64 is the song's tempo): a millisecond is `perMs` = 1000 * ppq * ratio of them, a tick
    /// at a tempo the microseconds of its quarter note (rounded, TempoMap::usPerQuarter) * 64.

    [[nodiscard]] std::int64_t value() const noexcept { return value_; }

    /// A timer run at `now`. The ticks are counted one by one: `onTick()` after each, where the
    /// engine does what the tick brings (it may set the tempo, and the value), then `tickSize()`
    /// for the size of the tick that begins there. A tick keeps the size it began with: a tempo
    /// set while it runs counts from the next tick on (the DLL's tick counters and time
    /// accumulators, watched run by run; suites syncout, runtempo).
    template <class TickSize, class OnTick>
    void run(std::uint32_t now, std::int64_t perMs, TickSize tickSize, OnTick onTick) {
        runBy(now, static_cast<std::int64_t>(now - last_) * perMs, tickSize, onTick);
    }
    /// The same, for a run that moves the time by `units` (on time code the timer's part is
    /// not its period: the engine measures the code's speed).
    template <class TickSize, class OnTick>
    void runBy(std::uint32_t now, std::int64_t units, TickSize tickSize, OnTick onTick) {
        rest_ += units;
        last_ = now;
        if (first_) {
            first_ = false;
            ++value_;
            onTick();
        }
        if (inPlace_) {
            if (rest_ < 0) {
                return; // (the time has not come to the value yet)
            }
            inPlace_ = false;
            onTick();
        }
        for (;;) {
            if (size_ == 0) {
                size_ = tickSize();
            }
            if (rest_ < size_) {
                return;
            }
            rest_ -= size_;
            ++value_;
            size_ = 0;
            onTick();
        }
    }
    void setValue(std::int64_t v) noexcept {
        value_ = v;
        size_ = 0;
    }
    /// Counting on from one tick before `at` (a timer start, a stop at its last run, the end of a
    /// count-in): the rest so far is dropped, and the next run counts a tick at once, whatever
    /// the tempo is by then.
    void tickBefore(std::uint32_t at) noexcept {
        last_ = at;
        rest_ = 0;
        size_ = 0;
        first_ = true;
        inPlace_ = false;
    }
    /// Counting on from `at` exactly (a playback start, at the last run), with `rest` units of
    /// the next tick gone by already.
    void from(std::uint32_t at, std::int64_t rest = 0) noexcept {
        last_ = at;
        rest_ = rest;
        size_ = 0;
        first_ = false;
        inPlace_ = false;
    }
    /// MIDI Time Code. The DLL's clock keeps two times: the time that has run, and the time of
    /// the tick to be counted next; a run counts ticks while the second is not above the first
    /// (its two accumulators, watched run by run). On time code the first is the code's time and
    /// the second the position's. `rest` above is their difference: negative while the code has
    /// not come to the position yet. `shift` moves the time that has run (a quarter frame sets
    /// it to the code's time), the value stays. `inPlace`: the first tick counted, once the time
    /// has come to the value, does not move the value (the tick a start begins with).
    void shift(std::int64_t units) noexcept { rest_ += units; }
    void inPlace() noexcept { inPlace_ = true; }

private:
    std::int64_t value_ = 0;
    std::int64_t rest_ = 0;
    std::int64_t size_ = 0; // of the tick that is running; 0: not begun
    bool first_ = false;    // the next run counts a tick at once
    bool inPlace_ = false;  // the next tick counted does not move the value
    std::uint32_t last_ = 0;
};

} // namespace libseq
