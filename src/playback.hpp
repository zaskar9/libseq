// libseq: playback (SeqPlayStart, SeqPlayStop, SeqIdle, the engine's timer), as TTSSEQ 1.01 does it.
#pragma once

#include "clock.hpp"
#include "libseq/engine.hpp"

#include <array>
#include <cstddef>
#include <cstdint>
#include <limits>
#include <set>
#include <tuple>
#include <vector>

namespace libseq {

/// The engine's player: what plays, from where, and what is sounding. The engine's timer moves
/// it on (Engine::timer), sending what is due at that moment; SeqIdle reports the end.
class Player {
public:
    explicit Player(Engine& engine) : engine_(&engine) {}

    /// What moves the playback on: the timer (the internal clock), MIDI clock or MIDI Time Code.
    enum class Drive : std::uint8_t { Timer, Clock, Code };
    /// SeqPlayStart, and the start of a recording (SeqRecordStart): false when already playing.
    /// A recording first counts in (parameter 16, measures of clicks before the start position)
    /// and plays on past the end. With external sync the start sends the streams' parameters and
    /// the search-back, but no Song Position, and waits (playing() is false) until go().
    /// `resume`: SeqPlayStart for a take that SeqPlayStop has stopped. The take goes on, without a
    /// count-in, and the start is a playback's start in all else.
    bool start(Sequence& sequence, bool recording = false, Drive drive = Drive::Timer, bool resume = false);
    /// External sync: the playback runs from `from` on. `streams`: where the streams stand, when
    /// that is not `from` (a MIDI Start after a Song Position: Now is 0, the streams stay where the
    /// Song Position put them).
    /// `code`: on MIDI Time Code, the code's time since the SMPTE offset at this moment, in the
    /// clock's units. The playback begins when the code's time comes to the start's.
    void go(Tick from, Tick streams, std::int64_t code = 0);
    void go(Tick from) { go(from, from); }
    /// A start that waits gives up: the stop output goes out.
    void cancel();
    [[nodiscard]] bool waiting() const noexcept { return waiting_; }
    /// A MIDI Time Code lock (at the run that takes the quarter frame after the second label):
    /// Now is set to the start ahead (`at`), which becomes the playback's position (`arrive`),
    /// and then its Song Position goes out, when that is on.
    void lockOutput(Tick at);
    /// A Song Position while a start waits for MIDI sync: Now is set to it, and it becomes the
    /// playback's position (`arrive`).
    void soughtTo(Tick at);
    /// A position becomes the playback's. The engine does this in every start call, at a Song
    /// Position or a time code lock while a start waits, at a Continue that no Song Position
    /// came before, and at the auto-shuttle's wrap. The streams send their patch, volume and
    /// pan. Then, with the search-back on (parameter 1), the search-back goes out when the
    /// position is not 0 and Now has jumped since the last time (parameter 3), and the flag is
    /// cleared either way. With the search-back off the flag is neither read nor cleared.
    void arrive(Tick at);
    /// MIDI clocks taken at this run: each plays the next ppq / 24 ticks. Clocks taken in the run
    /// that also takes the Start or Continue wait for the next clock.
    void clocks(unsigned count, bool held);
    /// MIDI Stop, or the end of the code: the playback ends at this run; SeqIdle reports it.
    void externalStop();
    /// A MIDI Stop that came while the start waited, or time code that stopped or jumped: the
    /// playback runs all the same, and the next SeqIdle ends it.
    void keptStop() noexcept { stopKept_ = true; }
    /// MIDI Time Code, while the playback follows it: the clock's time moves by `moved` (a
    /// quarter frame set it to the code's time).
    void code(std::int64_t moved);
    /// The length of a tick at the running tempo, in the clock's units.
    [[nodiscard]] std::int64_t tickLength() const { return tickSize(); }
    /// The clock's units of a millisecond on time code: the tempo ratio does not count there.
    [[nodiscard]] std::int64_t codePerMs() const noexcept { return 1000LL * clockPpq_ * 64; }
    /// What a timer run of `period` ms adds to the clock on time code (the engine's measured
    /// part, in the clock's units).
    void setCodePart(std::int64_t part, std::uint32_t period) noexcept {
        codePart_ = part;
        codePeriod_ = period == 0 ? 1 : period;
    }
    /// The Song Position a start sends, alone (a take refused for want of a stream).
    void songPositionOnly(Sequence& sequence);
    /// The count-in's beats that have not clicked yet, while it lasts (0 at its last beat).
    [[nodiscard]] std::uint16_t countInLeft() const;
    /// True from the start of a recording until the count-in is over.
    [[nodiscard]] bool countingIn() const;
    /// A take records: its playback runs; on MIDI clock the first clock has come; and no Stop
    /// from outside (or the end of the time code) has ended it.
    [[nodiscard]] bool recording() const noexcept {
        const bool beforeFirstClock = drive_ == Drive::Clock && firstClock_;
        const bool stoppedFromOutside = ended_ && !atEnd_;
        return playing_ && recording_ && !beforeFirstClock && !stoppedFromOutside;
    }
    /// The time of a message the take records now, on the take's own clock: the time of the
    /// message before it plus the ticks counted since. During the count-in it is the start.
    Tick takeStamp();
    /// SeqPlayStop, or the end of a take (SeqRecordStop): false when not playing.
    bool stop(bool take = false);
    /// SeqOpen: the timer starts; the clock starts at 0 at the first SeqOpen only.
    void opened(std::uint32_t now);
    /// The running tempo is set (SeqSetTempo and SeqClearTempoMap on the playing sequence, the
    /// opening and closing of the ports): the clock runs at it, stopped or playing, and a playback
    /// until it comes to its map's next tempo change.
    void setRunningTempo(std::uint16_t tempo);
    static constexpr std::uint16_t kDefaultTempo = 10000;
    /// The clock's tempo ratio (64 is 1.0) and ppq. The engine has one of each, as it has one
    /// running tempo: the ratio is the one last selected in any sequence (SeqSelectTempoRatio, a
    /// Cakewalk load), the ppq that of the playing sequence when SeqSetPlayingSeq chose it. What
    /// a sequence's ratios or ppq become after that does not reach the clock. SeqOpen and
    /// SeqClose set the ratio to 1.0 again, SeqOpen the ppq to 120 (suite clockreg).
    void setRatio(std::uint16_t ratio) noexcept { ratio_ = ratio; }
    void setClockPpq(std::uint16_t ppq) noexcept { clockPpq_ = ppq; }
    static constexpr std::uint16_t kDefaultRatio = 64;
    static constexpr std::uint16_t kDefaultPpq = 120;
    /// The engine's timer starts again (SeqSetPlayingSeq, a load).
    void timerStarted(std::uint32_t now);
    /// The first sequence is created: the count-in's position counter starts, one tick behind.
    void created() noexcept;
    /// A timer run: the clock moves on (playing or not).
    void advance(std::uint32_t now);
    /// The rest of the timer run: what is due plays.
    void timer();
    /// Now is set while playing: the position moves, and nothing else.
    void jump(Tick tick);
    /// SeqIdle: 1 once after the playback ended by itself (the stop output goes out then). `take`:
    /// it was a take's playback, and the take ends with it.
    std::uint16_t idle(bool take = false);
    /// A playback or a take's playback runs, as the engine's functions see it. A playback that
    /// SeqPlayStop stopped during a count-in does not, though its position still counts.
    [[nodiscard]] bool playing() const noexcept { return playing_ && !silent_; }
    /// The transport's position counts, or a count-in counts down.
    [[nodiscard]] bool running() const noexcept { return playing_; }
    /// True after SeqPlayStop during a count-in, until the next start.
    [[nodiscard]] bool stoppedInCountIn() const noexcept { return playing_ && silent_; }
    /// The count-in's callback gave up after SeqPlayStop had stopped the playback: the count-in
    /// is over and nothing else changes (the take stays, the metronome clicks on).
    void cancelCountIn() noexcept;
    /// The sequence playing, null when none.
    [[nodiscard]] const Sequence* sequence() const noexcept { return seq_; }
    /// Forgets the sequence (it is destroyed); its notes are not ended.
    void forget(const Sequence& sequence) noexcept;

private:
    /// A stream in a playback: the index of its next event, and where it is in its loop.
    struct Voice {
        StreamHandle stream = 0;
        std::size_t index = 0;  // the next event; edits of the stream do not move it
        std::int64_t shift = 0; // the ticks this pass of a loop is moved by
        int reps = 1;           // the passes of the loop, as the start found them
        int repsLeft = 0;       // passes still to come after this one
        Tick period = 0;        // a loop's period: the stream's length at the start, in whole measures
        Tick clip = std::numeric_limits<Tick>::max(); // an endless loop: where it stops
    };
    struct Off {
        Tick tick = 0;
        int port = 0;
        std::uint8_t status = 0;
        std::uint8_t key = 0;
    };
    /// 1.01's note-off queue: a binary min-heap on the time. A new entry moves up past parents with
    /// an equal or later time; after the top goes, the last entry moves down only past children with
    /// an earlier time (the left child on a tie). Ends at the same time leave in that order.
    class OffHeap {
    public:
        [[nodiscard]] bool empty() const noexcept { return heap_.empty(); }
        [[nodiscard]] const Off& top() const { return heap_.front(); }
        void clear() noexcept { heap_.clear(); }
        [[nodiscard]] const std::vector<Off>& entries() const noexcept { return heap_; }
        void push(const Off& off);
        Off pop();

    private:
        std::vector<Off> heap_;
    };

    /// The playback position: the clock, plus a take's start after its count-in.
    [[nodiscard]] std::int64_t position() const noexcept { return clock_.value() + base_; }
    /// The sequence the clock follows, the clock's units a millisecond, and the size of a tick.
    [[nodiscard]] const Sequence* followed() const;
    [[nodiscard]] std::int64_t perMs() const;
    [[nodiscard]] std::int64_t tickSize() const;
    void tick();               // what one tick of the clock brings
    void clockTick();          // the MIDI Clock counter and the metronome, one tick on
    void takeTick();           // the take's counter, one tick on
    void pastEnd();            // a step of a playback that has nothing left to play
    void tempoSeek(Tick tick); // the tempo in force at a tick, looked up (a start)
    void tempoStep(Tick now);  // on through the tempo map to a step's tick
    /// The clock counts on from one tick before `at`.
    void tickBefore(std::uint32_t at);
    /// MIDI sync output is on: parameter 6 of the playing sequence.
    [[nodiscard]] bool syncOut() const;
    /// A MIDI clock of the engine's clock: its ppq / 24 ticks.
    [[nodiscard]] std::int64_t clockTicks() const;
    [[nodiscard]] static bool audible(const Stream& stream);
    [[nodiscard]] Tick lastTick() const noexcept { return end_; }
    void schedule();
    void step(Tick now);
    void prepare();
    void seek(Tick tick);
    void play(Voice& voice, Tick now);
    [[nodiscard]] Tick due(const Voice& voice) const; // the tick of a stream's next event
    [[nodiscard]] Tick nextDue() const;               // of the next event or note end of all
    /// What waits for SeqIdle. 1.01's timer does not send sysex banks and does not call the
    /// procedures of string events: it puts a copy of the event into a ring of 64, and SeqIdle
    /// takes them out while a playback runs. Nothing else empties the ring, not a stop, not the
    /// end of the sequence, not SeqClose. It has no count: of n waiting events the last n mod 64
    /// are left (suite deferred).
    struct Deferred {
        bool sysex = false;
        int bank = -1; // sysex: the bank's number
        Event event;   // a string event, as it was when its time came
    };
    void defer(const Deferred& d);
    void deliver();
    void noteOn(int port, std::uint8_t status, std::uint8_t key, std::uint8_t velocity, Tick off);
    void noteOff(const Off& off);
    void searchBack(Tick start);
    void stopOutput(bool zeroControllers);
    void zeroOutput(const std::set<int>& ports);
    void silence();
    void click();
    void clickOff();
    /// The metronome (see metroClock): it begins to count at a position; the meter of its
    /// measure; one MIDI clock of it; and whether the stop of a kind switches it off.
    void metroInit(Tick tick);
    void metroMeter();
    void metroClock();
    void metroStop(bool take);
    void countInRun();
    /// Reads the auto-stop and the auto-shuttle (parameters 23 to 27) as they are now.
    void readEnds();
    void scheduleClock();
    void send(int port, std::initializer_list<std::uint8_t> bytes);

    // (ordered by size, for the padding)
    Engine* engine_;
    Sequence* seq_ = nullptr;
    TickClock clock_;
    std::int64_t syncClocks_ = 0;    // the MIDI Clocks the sync counter has counted
    std::int64_t countInTarget_ = 0; // the count-in ends when the position counter reaches it
    std::int64_t countInLength_ = 0; // the count-in's ticks, as its countdown starts
    std::int64_t countInFirst_ = 0;  // where the position counter is when the step pending at the call comes
    std::int64_t pOffset_ = 0;       // the position counter: the clock plus this
    std::vector<Voice> voices_;
    std::array<Event, 64> ring_{}; // string events that wait for SeqIdle
    std::size_t ringIn_ = 0;
    std::size_t ringOut_ = 0;
    std::array<int, 64> sysxRing_{}; // the numbers of sysex banks that wait for SeqIdle
    std::size_t sysxIn_ = 0;
    std::size_t sysxOut_ = 0;
    OffHeap offs_;
    Tick end_ = 0;                // the last tick anything happens, the ends of notes included
    Tick stepNext_ = 0;           // the tick of the playback's next step
    std::int64_t metroCount_ = 0; // the metronome: MIDI clocks into its measure,
    std::int64_t metroBeat_ = 24; // the clocks of a beat and the beats of that measure,
    std::int64_t metroBeats_ = 4;
    int metroMeasure_ = 0;          // and which measure it is (from 0)
    unsigned clocks_ = 0;           // MIDI clock: clocks held for the next one
    Tick spanTick_ = 0;             // MIDI clock: where the next clock's span begins
    std::int64_t base_ = 0;         // a take after its count-in: its start (the clock counts from -1)
    std::int64_t codePart_ = 0;     // time code: what a timer run adds to the clock,
    std::uint32_t codePeriod_ = 10; // and the timer's period it is for
    Tick recordTick_ = 0;           // recording: where the take starts
    Tick countInBeatTicks_ = 0;
    // the auto-shuttle
    Tick loopThru_ = 0;
    Tick stopTick_ = 0;
    std::uint32_t lastRunMs_ = 0;
    std::uint16_t countInBeats_ = 0;
    std::uint8_t countInNumerator_ = 4;
    bool pStarted_ = false;
    bool playing_ = false;
    bool silent_ = false; // SeqPlayStop came during the count-in: the position runs, nothing plays
    bool ended_ = false;  // reached the end; SeqIdle reports it
    bool clickOn_ = false;
    bool metronome_ = false; // the metronome is on (a start with parameter 13 or 14 turned it on)
    Drive drive_ = Drive::Timer;
    bool waiting_ = false;    // external sync: the start waits for it
    bool firstClock_ = false; // MIDI clock: the next clock is the first after Start or Continue
    bool recording_ = false;
    bool stopKept_ = false;     // SeqIdle ends the playback: a MIDI Stop before the Start, lost time code
    bool takeFresh_ = false;    // a take from its beginning (not one that goes on after SeqPlayStop)
    bool countIn_ = false;      // counting in
    bool countInWaits_ = false; // the count-in waits for the clock's next MIDI clock
    bool loop_ = false;
    bool stopAt_ = false;
    bool ranSince_ = false;   // a timer run came since the start
    bool everOpened_ = false; // SeqOpen came once (the clock carries over a close and open)
    /// The tempo map entry in force in the playback, by index, and the tick of the entry after it
    /// as the last step saw it (tempoStep).
    std::size_t tempoIx_ = 0;
    Tick tempoKnown_ = std::numeric_limits<Tick>::max();
    bool arm_ = false;         // a playback has started: its first run begins with a tick in place
    bool everStarted_ = false; // a playback or a take was started since the engine was loaded
    bool firstStart_ = false;  // the start that runs is the first one since then
    /// The running tempo, bpm times 100: the clock's, stopped or playing.
    std::uint16_t runningTempo_ = kDefaultTempo;
    std::uint16_t ratio_ = kDefaultRatio;
    std::uint16_t clockPpq_ = kDefaultPpq;
    std::int64_t syncDown_ = 0; // ticks to the next MIDI Clock of the sync output
    /// The take's clock: the time of the last message recorded, and a counter of the ticks since,
    /// which counts down from 240 and starts again there.
    std::int64_t takeDown_ = 240;
    Tick takeLast_ = 0;
    bool atEnd_ = false;    // ended at the sequence's end (SeqIdle has not seen it yet)
    bool atStop_ = false;   // ended at the auto-stop time
    bool stopSent_ = false; // ended in the start call, its stop output sent already
};

} // namespace libseq
