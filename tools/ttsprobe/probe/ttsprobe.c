/* ttsprobe: calls the exported functions of a 16-bit Windows DLL from a script and logs the results.
 *
 *   ttsprobe SCRIPT OUTPUT
 *
 * It observes a DLL through its interface: it loads the DLL, looks functions up by their
 * exported name, calls them with the argument words the script gives, and writes what comes back.
 * Only the commands watch, snap, diff and peek go further: they read the DLL's data segment.
 *
 * Script lines (one command each; '#' starts a comment):
 *   load NAME                 LoadLibrary(NAME); "load" again switches to another DLL
 *   buf N SIZE                allocate buffer N (0..15) of SIZE bytes, zeroed
 *   fill N OFFSET HEX...      write bytes into buffer N
 *   put N OFFSET "text"       write a zero-terminated string into buffer N
 *   putw N OFFSET %V|HEX      write a word into buffer N: variable V's low word, or a number
 *   call NAME ARG...          call NAME; the result (DX:AX) is printed and kept as $r
 *   call.w / call.d / call.p / call.v NAME ARG...
 *                             the same, printing the result as the function's type: a word (AX),
 *                             a dword (DX:AX), a far pointer (@N+OFF inside buffer N, null, or
 *                             "ptr"), or nothing (void); for comparable output
 *   dxs HEX                   AX and DX on entry to every call (default 0), to tell void, word and
 *                             dword results apart (a register that comes back unchanged was not set)
 *   cbptr K [L]               callbacks show words K,K+1 as a far pointer: the bytes it points to
 *                             (word L gives the count, else 16), so no address reaches the output
 *   let N                     keep the last result in variable N (0..9); argument %N pushes its low
 *                             word, %dN the whole dword (for handles the engine hands out)
 *   mode oracle|raw           oracle: leave out what differs between runs (handles, times,
 *                             repeat counts), so two runs give the same text; raw is the default
 *   dump N OFFSET LEN         hex dump of buffer N
 *   dumpr LEN / strr          hex dump / string at the far pointer $r (DX:AX) of the last call
 *   echo TEXT                 copy TEXT to the output
 *   sleep MS                  wait MS milliseconds, dispatching window messages meanwhile
 *   idle MS                   the same, calling SEQIDLE() in between (prints non-zero results)
 *   time                      print GetTickCount() (the virtual clock under Wine's WINE_VTIME)
 *   cbret HEX                 what the callbacks cb0..cb8 return (default 1)
 *   cbretafter MS HEX         from MS ms after this command on, the callbacks return HEX instead (for
 *                             an engine loop that runs until its callback says stop)
 *   cbdo cbN|ccN W0|* LINE   when that callback is called with first word W0 (hex; * for any), it
 *                             runs LINE inside the callback, before returning; several cbdo add up,
 *                             "cbdo -" removes them all. In LINE, %wN is word N of the callback's
 *                             arguments, and "ret HEX" sets what this call of the callback returns.
 *                             The callback's call is printed when it happens, the lines it runs
 *                             follow, indented, and the call that caused it says "..." first
 *   cbdo1 cbN|ccN W0|* LINE  the same, but only for the first call that matches: the lines are
 *                             taken out before they run, so a callback that LINE itself causes
 *                             does not run them again
 *   win                       create a hidden window; argument hwnd passes it. The messages it gets
 *                             (WM_USER and above) are printed like callbacks, "message(msg,wparam,
 *                             lparam high,lparam low)", and "cbdo msg MSG LINE" answers them
 *   add N HEX                 add HEX to variable N (set N HEX sets it)
 *   letw N K                  keep word K of the callback running its commands in variable N
 *   dumpcb K OFF LEN          inside a callback: hex dump of LEN bytes at the far pointer in words
 *                             K (segment) and K+1 (offset) of the callback, plus OFF
 *   fillcb K OFF HEX...       inside a callback: write bytes there (an event procedure's event)
 *   dumph K OFF LEN           inside a callback: word K of the callback is a global memory handle;
 *                             lock it and dump LEN bytes at OFF (the block that comes with code 3
 *                             in the load and save callbacks)
 *   fillh K OFF HEX...        inside a callback: write bytes into that block
 *   gdump N OFF LEN           the word at the start of buffer N is a global memory handle (one a
 *                             function wrote there, such as a save into memory): lock it and dump
 *                             LEN bytes at OFF
 *   gfree N                   free that block
 *   cbmask HEX [merge]        callback words whose bit is set print as "----" (values that differ
 *                             from run to run, such as free memory); with "merge", repeated calls
 *                             that differ only in those words are counted as one
 *   watch on|off              watch the DLL's own data segment: it is copied before every call and
 *                             compared after it, and the bytes the call changed are printed as
 *                             "data OFFSET: old -> new". This looks inside the DLL while it runs
 *                             (level 2 of docs/reverse-engineering/code-reading.md); its output is
 *                             not part of the oracle suites
 *   snap / diff               copy the data segment now / print what changed since the copy (for
 *                             changes outside a call: a sleep, the timer)
 *   peek OFFSET LEN           hex dump of LEN bytes of the data segment at OFFSET (hex)
 *   cbyield 0|1               whether the callbacks yield (PeekMessage) before returning (default 0);
 *                             needed when the engine waits in a loop that calls the callback
 * Argument cbN (N = 0..8) is a far pointer to a callback taking N words (Pascal: it removes them);
 * ccN is the same with the C convention (the caller removes them). Each call is printed after the
 * command during which it happened ("callback cbN(words) at ms").
 * Arguments of call, in declaration order (as Wine's +snoop prints them), also:
 *   %wN      word N of the callback running its commands; %bN+OFF the word at OFF in buffer N
 *   1a2b     one word (hex)
 *   d:HEX    a dword, pushed as high word then low word (like a far pointer or a LONG)
 *   @N       far pointer to buffer N (two words: segment, offset); @N+OFF adds an offset
 *   "text"   far pointer to a temporary copy of the string
 *   $r / $ax / $dx   the last result: dword, or one of its words
 *   null     a null far pointer (two zero words)
 * The caller's SP is restored after each call, so the callee's calling convention does not matter
 * for the stack; the argument count does matter for what the callee sees.
 */
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAXBUF 16
#define MAXARG 32

static BYTE far* g_buf[MAXBUF];
static unsigned g_len[MAXBUF];
static char g_str[8][256];
static HINSTANCE g_dll = 0;
static DWORD g_r = 0;
static FILE* g_out;
static int g_oracle = 0;
static DWORD g_var[10];
static WORD g_dxs = 0;

/* ---- "watch": the DLL's automatic data segment, copied and compared. A DLL's instance handle is
 * the handle of that segment, so GlobalLock gives its address and GlobalSize its size. ---- */
static int g_watch = 0;
static BYTE huge* g_snap = NULL;
static DWORD g_snaplen = 0;

static BYTE huge* dllData(void) {
    return g_dll ? (BYTE huge*)GlobalLock((HGLOBAL)g_dll) : NULL;
}

static void snapData(void) {
    BYTE huge* d = dllData();
    DWORD i;
    if (!d) return;
    if (!g_snap) {
        g_snaplen = GlobalSize((HGLOBAL)g_dll);
        g_snap = (BYTE huge*)GlobalLock(GlobalAlloc(GMEM_FIXED, g_snaplen));
    }
    for (i = 0; i < g_snaplen; ++i) g_snap[i] = d[i];
}

/* the changed bytes in runs; a run goes on over up to 3 unchanged bytes, and prints 16 bytes a line */
static void diffData(const char* indent) {
    BYTE huge* d = dllData();
    DWORD i = 0;
    if (!d || !g_snap) return;
    while (i < g_snaplen) {
        DWORD end, last, k, at;
        if (d[i] == g_snap[i]) { ++i; continue; }
        last = i;
        for (end = i + 1; end < g_snaplen && end - last <= 3; ++end)
            if (d[end] != g_snap[end]) last = end;
        for (at = i; at <= last; at += 16) {
            DWORD stop = at + 16 <= last + 1 ? at + 16 : last + 1;
            fprintf(g_out, "%sdata %04lx:", indent, at);
            for (k = at; k < stop; ++k) fprintf(g_out, " %02x", g_snap[k]);
            fprintf(g_out, " ->");
            for (k = at; k < stop; ++k) fprintf(g_out, " %02x", d[k]);
            fprintf(g_out, "\n");
        }
        i = last + 1;
    }
}

/* ---- callbacks: cbN takes N words (Pascal); each call is stored and printed by flushcb() ---- */
#define MAXCB 256
typedef struct { int id; int n; WORD w[8]; DWORD at; DWORD count; BYTE data[64]; int dlen; } CbRec;
static CbRec g_cb[MAXCB];
static int g_cbhead = 0, g_cbtail = 0, g_cblost = 0;
static DWORD g_cbret = 1;
static DWORD g_cbret2 = 0, g_cbswitch = 0; /* "cbretafter": from tick g_cbswitch on, return g_cbret2 */
static int g_cbyield = 0;
static unsigned g_cbmask = 0; /* "cbmask": callback words not printed */
static int g_cbmerge = 0;     /* "cbmask HEX merge": repeats that differ only in masked words merge */
/* "cbdo": commands run inside a callback */
#define MAXDO 32
typedef struct { int id; long match; int once; char line[400]; } CbDo;
static CbDo g_do[MAXDO];
static int g_ndo = 0;
static WORD g_cw[8];           /* the words of the callback running its commands (%wN) */
static DWORD g_doret;          /* "ret" inside a callback */
static int g_dodepth = 0;
static void run(char* line);
static void printcbhead(int id, int n, WORD far* w);
static void flushcb(void);
static int g_cbptr = -1, g_cblen = -1; /* "cbptr K L": words K,K+1 are a far pointer, word L its length */

/* virtual time (Wine's MMSYSTEM with WINE_VTIME): the clock moves on only where the probe waits,
 * one millisecond at a time; a call into the DLL takes none */
typedef void (FAR PASCAL* VtAdvance)(WORD ms);
typedef DWORD (FAR PASCAL* VtNow)(void);
static VtAdvance g_vtadvance = NULL;
static VtNow g_vtnow = NULL;
static void vtinit(void) {
    HINSTANCE mm = LoadLibrary("MMSYSTEM.DLL");
    if ((UINT)mm < 32) return;
    g_vtnow = (VtNow)GetProcAddress(mm, "VTIMENOW");
    g_vtadvance = (VtAdvance)GetProcAddress(mm, "VTIMEADVANCE");
    if (!g_vtnow || !g_vtadvance || g_vtnow() == 0xffffffffUL) g_vtnow = NULL, g_vtadvance = NULL;
}
/* the clock: virtual, or GetTickCount */
static DWORD nowms(void) { return g_vtnow ? g_vtnow() : GetTickCount(); }
/* where the probe waits: a millisecond of virtual time, or a Yield */
static void waitms(void) { if (g_vtadvance) g_vtadvance(1); else Yield(); }

static DWORD cbrecord(int id, int n, WORD w0, WORD w1, WORD w2, WORD w3, WORD w4, WORD w5, WORD w6, WORD w7) {
    int next = (g_cbhead + 1) % MAXCB;
    int last = (g_cbhead + MAXCB - 1) % MAXCB;
    if (g_cbyield) { /* lets other tasks and timers run: in virtual time, a millisecond goes by */
        MSG m;
        if (g_vtadvance) g_vtadvance(1); else PeekMessage(&m, NULL, 0, 0, PM_NOREMOVE);
    }
    if (g_cbswitch && nowms() >= g_cbswitch) { g_cbret = g_cbret2; g_cbswitch = 0; }
    if (g_ndo && g_dodepth < 4) {
        int i, any = 0;
        WORD wv[8];
        wv[0] = w0; wv[1] = w1; wv[2] = w2; wv[3] = w3; wv[4] = w4; wv[5] = w5; wv[6] = w6; wv[7] = w7;
        for (i = 0; i < g_ndo; ++i)
            if (g_do[i].id == id && (g_do[i].match < 0 || (WORD)g_do[i].match == w0)) any = 1;
        if (any) {
            WORD save[8];
            DWORD ret = g_cbret, saver = g_doret;
            char line[400];
            int k, nidx = 0;
            int idx[MAXDO];
            for (k = 0; k < 8; ++k) { save[k] = g_cw[k]; g_cw[k] = wv[k]; }
            /* the lines of this call; those of "cbdo1" are taken out before any of them runs */
            for (i = 0; i < g_ndo; ++i)
                if (g_do[i].id == id && (g_do[i].match < 0 || (WORD)g_do[i].match == w0)) {
                    idx[nidx++] = i;
                    if (g_do[i].once) g_do[i].id = -1;
                }
            g_doret = g_cbret;
            flushcb();   /* earlier callbacks first, so the output stays in order */
            printcbhead(id, n, (WORD far*)wv);
            fprintf(g_out, " {\n");
            fflush(g_out);
            ++g_dodepth;
            for (k = 0; k < nidx && idx[k] < g_ndo; ++k) {
                i = idx[k];
                {
                    static const char* quiet[] = { "letw", "ret", "fill", "fillcb", "fillh", "put", "putw", "buf", "let", "add", "set", "cbret", "cbyield",
                                                   "cbmask", "cbptr", "dxs", "cbretafter", "sleep", NULL };
                    int q, loud = 1;
                    strcpy(line, g_do[i].line);
                    for (q = 0; quiet[q]; ++q)
                        if (strncmp(line, quiet[q], strlen(quiet[q])) == 0 && (line[strlen(quiet[q])] == ' ' || !line[strlen(quiet[q])])) loud = 0;
                    if (loud) fprintf(g_out, "  ");
                    run(line);
                }
            }
            --g_dodepth;
            fprintf(g_out, "} -> %lx\n", g_doret);
            fflush(g_out);
            ret = g_doret;
            g_doret = saver;
            for (k = 0; k < 8; ++k) g_cw[k] = save[k];
            return ret;
        }
    }
    /* repeated identical calls (a polling loop) are counted, not stored again; with "cbmask HEX
     * merge" the masked words do not count, as they do not print */
#define SAMEW(k, v) ((g_cbmerge && (g_cbmask & (1u << (k)))) || g_cb[last].w[k] == (v))
    if (g_cbhead != g_cbtail && g_cb[last].id == id && SAMEW(0, w0) && SAMEW(1, w1) && SAMEW(2, w2) &&
        SAMEW(3, w3) && SAMEW(4, w4) && SAMEW(5, w5) && SAMEW(6, w6) && SAMEW(7, w7)) { ++g_cb[last].count; return g_cbret; }
    if (next == g_cbtail) { ++g_cblost; return g_cbret; }
    g_cb[g_cbhead].count = 1;
    g_cb[g_cbhead].dlen = -1;
    if (g_cbptr >= 0 && g_cbptr + 1 < n) {
        WORD wv[8];
        BYTE far* q;
        int k, len;
        wv[0] = w0; wv[1] = w1; wv[2] = w2; wv[3] = w3; wv[4] = w4; wv[5] = w5; wv[6] = w6; wv[7] = w7;
        q = (BYTE far*)MAKELONG(wv[g_cbptr + 1], wv[g_cbptr]);
        len = (g_cblen >= 0 && g_cblen < n) ? (int)wv[g_cblen] : 16;
        if (len > 64) len = 64;
        if (q == NULL) len = 0;
        for (k = 0; k < len; ++k) g_cb[g_cbhead].data[k] = q[k];
        g_cb[g_cbhead].dlen = q == NULL ? -2 : len;
    }
    g_cb[g_cbhead].id = id; g_cb[g_cbhead].n = n; g_cb[g_cbhead].at = nowms();
    g_cb[g_cbhead].w[0] = w0; g_cb[g_cbhead].w[1] = w1; g_cb[g_cbhead].w[2] = w2; g_cb[g_cbhead].w[3] = w3;
    g_cb[g_cbhead].w[4] = w4; g_cb[g_cbhead].w[5] = w5; g_cb[g_cbhead].w[6] = w6; g_cb[g_cbhead].w[7] = w7;
    g_cbhead = next;
    return g_cbret;
}

#define CBATTR __far __pascal __export
DWORD CBATTR cb0(void) { return cbrecord(0, 0, 0, 0, 0, 0, 0, 0, 0, 0); }
DWORD CBATTR cb1(WORD a) { return cbrecord(1, 1, a, 0, 0, 0, 0, 0, 0, 0); }
DWORD CBATTR cb2(WORD a, WORD b) { return cbrecord(2, 2, a, b, 0, 0, 0, 0, 0, 0); }
DWORD CBATTR cb3(WORD a, WORD b, WORD c) { return cbrecord(3, 3, a, b, c, 0, 0, 0, 0, 0); }
DWORD CBATTR cb4(WORD a, WORD b, WORD c, WORD d) { return cbrecord(4, 4, a, b, c, d, 0, 0, 0, 0); }
DWORD CBATTR cb5(WORD a, WORD b, WORD c, WORD d, WORD e) { return cbrecord(5, 5, a, b, c, d, e, 0, 0, 0); }
DWORD CBATTR cb6(WORD a, WORD b, WORD c, WORD d, WORD e, WORD f) { return cbrecord(6, 6, a, b, c, d, e, f, 0, 0); }
DWORD CBATTR cb7(WORD a, WORD b, WORD c, WORD d, WORD e, WORD f, WORD g) { return cbrecord(7, 7, a, b, c, d, e, f, g, 0); }
DWORD CBATTR cb8(WORD a, WORD b, WORD c, WORD d, WORD e, WORD f, WORD g, WORD h) { return cbrecord(8, 8, a, b, c, d, e, f, g, h); }
/* the same with the C convention (the caller removes the arguments): ccN */
#define CCATTR __far __cdecl __export
DWORD CCATTR cc0(void) { return cbrecord(10, 0, 0, 0, 0, 0, 0, 0, 0, 0); }
DWORD CCATTR cc1(WORD a) { return cbrecord(11, 1, a, 0, 0, 0, 0, 0, 0, 0); }
DWORD CCATTR cc2(WORD a, WORD b) { return cbrecord(12, 2, a, b, 0, 0, 0, 0, 0, 0); }
DWORD CCATTR cc3(WORD a, WORD b, WORD c) { return cbrecord(13, 3, a, b, c, 0, 0, 0, 0, 0); }
DWORD CCATTR cc4(WORD a, WORD b, WORD c, WORD d) { return cbrecord(14, 4, a, b, c, d, 0, 0, 0, 0); }
DWORD CCATTR cc5(WORD a, WORD b, WORD c, WORD d, WORD e) { return cbrecord(15, 5, a, b, c, d, e, 0, 0, 0); }
DWORD CCATTR cc6(WORD a, WORD b, WORD c, WORD d, WORD e, WORD f) { return cbrecord(16, 6, a, b, c, d, e, f, 0, 0); }
DWORD CCATTR cc7(WORD a, WORD b, WORD c, WORD d, WORD e, WORD f, WORD g) { return cbrecord(17, 7, a, b, c, d, e, f, g, 0); }
DWORD CCATTR cc8(WORD a, WORD b, WORD c, WORD d, WORD e, WORD f, WORD g, WORD h) { return cbrecord(18, 8, a, b, c, d, e, f, g, h); }
static FARPROC g_cbfn[19];
static HWND g_hwnd = 0;
LRESULT CALLBACK __export probewndproc(HWND h, UINT m, WPARAM w, LPARAM l) {
    if (m >= WM_USER) {
        cbrecord(9, 4, (WORD)m, (WORD)w, HIWORD(l), LOWORD(l), 0, 0, 0, 0);
        return 0;
    }
    return DefWindowProc(h, m, w, l);
}
static HINSTANCE g_inst;

/* Instance thunks, as Windows 3.1 programs make for callbacks: they load the program's DS. */
static void makecallbacks(HINSTANCE inst) {
    g_cbfn[0] = MakeProcInstance((FARPROC)cb0, inst); g_cbfn[1] = MakeProcInstance((FARPROC)cb1, inst);
    g_cbfn[2] = MakeProcInstance((FARPROC)cb2, inst); g_cbfn[3] = MakeProcInstance((FARPROC)cb3, inst);
    g_cbfn[4] = MakeProcInstance((FARPROC)cb4, inst); g_cbfn[5] = MakeProcInstance((FARPROC)cb5, inst);
    g_cbfn[6] = MakeProcInstance((FARPROC)cb6, inst); g_cbfn[7] = MakeProcInstance((FARPROC)cb7, inst);
    g_cbfn[8] = MakeProcInstance((FARPROC)cb8, inst);
    g_cbfn[10] = MakeProcInstance((FARPROC)cc0, inst); g_cbfn[11] = MakeProcInstance((FARPROC)cc1, inst);
    g_cbfn[12] = MakeProcInstance((FARPROC)cc2, inst); g_cbfn[13] = MakeProcInstance((FARPROC)cc3, inst);
    g_cbfn[14] = MakeProcInstance((FARPROC)cc4, inst); g_cbfn[15] = MakeProcInstance((FARPROC)cc5, inst);
    g_cbfn[16] = MakeProcInstance((FARPROC)cc6, inst); g_cbfn[17] = MakeProcInstance((FARPROC)cc7, inst);
    g_cbfn[18] = MakeProcInstance((FARPROC)cc8, inst);
}

static void flushcb(void) {
    while (g_cbtail != g_cbhead) {
        CbRec* r = &g_cb[g_cbtail];
        int i;
        if (r->id == 9) fprintf(g_out, "message(");
        else if (r->id >= 10) fprintf(g_out, "callback cc%d(", r->id - 10); else fprintf(g_out, "callback cb%d(", r->id);
        for (i = 0; i < r->n; ++i) {
            if (r->dlen != -1 && i == g_cbptr) {
                int k;
                if (r->dlen == -2) fprintf(g_out, "%snull", i ? "," : "");
                else {
                    fprintf(g_out, "%s[", i ? "," : "");
                    for (k = 0; k < r->dlen; ++k) fprintf(g_out, "%s%02x", k ? " " : "", r->data[k]);
                    fprintf(g_out, "]");
                }
                ++i;
                continue;
            }
            if (g_cbmask & (1u << i)) fprintf(g_out, "%s----", i ? "," : "");
            else fprintf(g_out, "%s%04x", i ? "," : "", r->w[i]);
        }
        if (g_oracle) fprintf(g_out, r->count > 1 ? "), repeated\n" : ")\n");
        else if (r->count > 1) fprintf(g_out, ") at %lu, %lu times\n", r->at, r->count);
        else fprintf(g_out, ") at %lu\n", r->at);
        g_cbtail = (g_cbtail + 1) % MAXCB;
    }
    if (g_cblost) { fprintf(g_out, "callback records lost: %d\n", g_cblost); g_cblost = 0; }
}

static void printcbhead(int id, int n, WORD far* w) {
    int i;
    if (id == 9) fprintf(g_out, "message(");
    else if (id >= 10) fprintf(g_out, "callback cc%d(", id - 10); else fprintf(g_out, "callback cb%d(", id);
    for (i = 0; i < n; ++i) {
        if (g_cbmask & (1u << i)) fprintf(g_out, "%s----", i ? "," : "");
        else fprintf(g_out, "%s%04x", i ? "," : "", w[i]);
    }
    fprintf(g_out, ")");
}

static DWORD callfar(FARPROC fn, int n, WORD far* w) {
    WORD rax = 0, rdx = 0, savesp = 0, dxs = g_dxs;
    _asm {
        push ds
        push si
        push di
        mov savesp, sp
        mov cx, n
        les bx, w
    next:
        jcxz done
        push word ptr es:[bx]
        add bx, 2
        dec cx
        jmp next
    done:
        mov dx, dxs
        mov ax, dxs
        call dword ptr fn
        mov sp, savesp
        pop di
        pop si
        pop ds
        mov rax, ax
        mov rdx, dx
    }
    return ((DWORD)rdx << 16) | rax;
}

static char* nexttok(char** p) {
    char* s = *p;
    char* t;
    while (*s == ' ' || *s == '\t') ++s;
    if (*s == 0 || *s == '#') { *p = s; return NULL; }
    if (*s == '"') {
        t = ++s;
        while (*s && *s != '"') ++s;
        if (*s) *s++ = 0;
        *p = s;
        return t - 1; /* keeps the opening quote as a marker */
    }
    t = s;
    while (*s && *s != ' ' && *s != '\t') ++s;
    if (*s) *s++ = 0;
    *p = s;
    return t;
}

static void hexdump(BYTE far* p, unsigned len) {
    unsigned i;
    for (i = 0; i < len; ++i) {
        fprintf(g_out, "%s%02x", (i % 16 == 0) ? (i ? "\n  " : "  ") : " ", p[i]);
    }
    fprintf(g_out, "\n");
}

static void run(char* line) {
    char* p = line;
    char* cmd = nexttok(&p);
    if (cmd == NULL) return;
    if (strcmp(cmd, "echo") == 0) {
        fprintf(g_out, "%s\n", p);
    } else if (strcmp(cmd, "sleep") == 0) {
        /* sleep MS: wait while dispatching messages (the engine's timer and window messages run) */
        DWORD until = nowms() + strtoul(nexttok(&p), NULL, 0);
        MSG msg;
        while (nowms() < until) {
            while (PeekMessage(&msg, NULL, 0, 0, PM_REMOVE)) {
                TranslateMessage(&msg);
                DispatchMessage(&msg);
            }
            flushcb();
            waitms();
        }
    } else if (strcmp(cmd, "idle") == 0) {
        /* idle MS: like sleep, but calls SEQIDLE() between messages, as Cakewalk's message loop
         * does; prints each non-zero result with the time since the command started */
        DWORD start = nowms();
        DWORD until = start + strtoul(nexttok(&p), NULL, 0);
        FARPROC idle = g_dll ? GetProcAddress(g_dll, "SEQIDLE") : NULL;
        MSG msg;
        while (nowms() < until) {
            while (PeekMessage(&msg, NULL, 0, 0, PM_REMOVE)) {
                TranslateMessage(&msg);
                DispatchMessage(&msg);
            }
            if (idle) {
                DWORD r = callfar(idle, 0, (WORD far*)&r);
                if (LOWORD(r) && g_oracle) fprintf(g_out, "SEQIDLE() -> %04x\n", LOWORD(r));
                else if (LOWORD(r)) fprintf(g_out, "SEQIDLE() -> %04x:%04x at +%lu ms\n", HIWORD(r), LOWORD(r), nowms() - start);
            }
            flushcb();
            waitms();
        }
    } else if (strcmp(cmd, "dxs") == 0) {
        /* dxs HEX: the value DX holds when a function is called (default 0); a DX that comes back
         * unchanged suggests a function that returns only a word */
        g_dxs = (WORD)strtoul(nexttok(&p), NULL, 16);
    } else if (strcmp(cmd, "cbptr") == 0) {
        /* cbptr K [L]: callbacks print words K,K+1 (segment, offset) as the bytes they point to,
         * word L giving the length (16 without L); cbptr -1 turns it off */
        char* l;
        g_cbptr = atoi(nexttok(&p));
        l = nexttok(&p);
        g_cblen = l ? atoi(l) : -1;
    } else if (strcmp(cmd, "let") == 0) {
        g_var[atoi(nexttok(&p)) % 10] = g_r;
    } else if (strcmp(cmd, "mode") == 0) {
        g_oracle = strcmp(nexttok(&p), "oracle") == 0;
    } else if (strcmp(cmd, "cbyield") == 0) {
        /* cbyield 0|1: whether the callbacks call PeekMessage (yield) before returning */
        g_cbyield = atoi(nexttok(&p));
    } else if (strcmp(cmd, "cbdo") == 0 || strcmp(cmd, "cbdo1") == 0) {
        /* cbdo cbN|ccN W0|* LINE, or cbdo -; cbdo1 for the first matching call only */
        char* t = nexttok(&p);
        if (strcmp(t, "-") == 0) g_ndo = 0;
        else if (g_ndo < MAXDO) {
            char* m = nexttok(&p);
            g_do[g_ndo].id = strcmp(t, "msg") == 0 ? 9 : t[2] - '0' + (t[1] == 'c' ? 10 : 0);
            g_do[g_ndo].match = strcmp(m, "*") == 0 ? -1L : (long)strtoul(m, NULL, 16);
            g_do[g_ndo].once = cmd[4] == '1';
            while (*p == ' ' || *p == '\t') ++p;
            strncpy(g_do[g_ndo].line, p, sizeof g_do[g_ndo].line - 1);
            g_do[g_ndo].line[sizeof g_do[g_ndo].line - 1] = 0;
            ++g_ndo;
        }
    } else if (strcmp(cmd, "win") == 0) {
        WNDCLASS wc;
        memset(&wc, 0, sizeof wc);
        wc.lpfnWndProc = probewndproc;
        wc.hInstance = g_inst;
        wc.lpszClassName = "TTSPROBE";
        RegisterClass(&wc);
        g_hwnd = CreateWindow("TTSPROBE", "ttsprobe", WS_OVERLAPPED, 0, 0, 10, 10, NULL, NULL, g_inst, NULL);
        if (!g_oracle) fprintf(g_out, "win %04x\n", (unsigned)g_hwnd);
    } else if (strcmp(cmd, "add") == 0 || strcmp(cmd, "set") == 0) {
        int v = atoi(nexttok(&p)) % 10;
        DWORD x = strtoul(nexttok(&p), NULL, 16);
        g_var[v] = cmd[0] == 'a' ? g_var[v] + x : x;
    } else if (strcmp(cmd, "letw") == 0) {
        int v = atoi(nexttok(&p)) % 10;
        g_var[v] = g_cw[atoi(nexttok(&p)) & 7];
    } else if (strcmp(cmd, "ret") == 0) {
        /* ret HEX: inside a callback's commands, what this call of the callback returns */
        g_doret = strtoul(nexttok(&p), NULL, 16);
    } else if (strcmp(cmd, "cbmask") == 0) {
        /* cbmask HEX [merge]: the callback words whose bit is set print as "----"; with "merge",
         * repeated calls that differ only in those words count as one */
        char* m;
        g_cbmask = (unsigned)strtoul(nexttok(&p), NULL, 16);
        m = nexttok(&p);
        g_cbmerge = m != NULL && strcmp(m, "merge") == 0;
    } else if (strcmp(cmd, "cbretafter") == 0) {
        /* cbretafter MS HEX: MS ms from now on, the callbacks return HEX */
        DWORD ms = strtoul(nexttok(&p), NULL, 10);
        g_cbret2 = strtoul(nexttok(&p), NULL, 16);
        g_cbswitch = nowms() + ms;
        if (!g_cbswitch) g_cbswitch = 1;
    } else if (strcmp(cmd, "cbret") == 0) {
        /* cbret HEX: what the callbacks return from now on (default 1) */
        g_cbret = strtoul(nexttok(&p), NULL, 16);
    } else if (strcmp(cmd, "watch") == 0) {
        g_watch = strcmp(nexttok(&p), "on") == 0;
        if (g_watch) {
            snapData();
            fprintf(g_out, "watch: data segment of %lu bytes\n", g_snaplen);
        }
    } else if (strcmp(cmd, "snap") == 0) {
        snapData();
    } else if (strcmp(cmd, "diff") == 0) {
        diffData("");
    } else if (strcmp(cmd, "peek") == 0) {
        DWORD at = strtoul(nexttok(&p), NULL, 16), len = strtoul(nexttok(&p), NULL, 0), k;
        BYTE huge* d = dllData();
        if (d && !g_snaplen) g_snaplen = GlobalSize((HGLOBAL)g_dll);
        fprintf(g_out, "peek %04lx:", at);
        for (k = at; d && k < at + len && k < g_snaplen; ++k) fprintf(g_out, " %02x", d[k]);
        fprintf(g_out, "\n");
    } else if (strcmp(cmd, "time") == 0) {
        if (!g_oracle) fprintf(g_out, "time %lu\n", nowms());
    } else if (strcmp(cmd, "load") == 0) {
        char* name = nexttok(&p);
        g_dll = LoadLibrary(name);
        if (g_oracle) fprintf(g_out, "load %s -> %s\n", name, (UINT)g_dll < 32 ? "failed" : "ok");
        else fprintf(g_out, "load %s -> %04x\n", name, (unsigned)g_dll);
        if ((UINT)g_dll < 32) g_dll = 0;
    } else if (strcmp(cmd, "buf") == 0) {
        int n = atoi(nexttok(&p));
        unsigned size = (unsigned)strtoul(nexttok(&p), NULL, 0);
        HGLOBAL h = GlobalAlloc(GMEM_FIXED | GMEM_ZEROINIT, size);
        g_buf[n] = (BYTE far*)GlobalLock(h);
        g_len[n] = size;
    } else if (strcmp(cmd, "fill") == 0) {
        int n = atoi(nexttok(&p));
        unsigned off = (unsigned)strtoul(nexttok(&p), NULL, 0);
        char* t;
        while ((t = nexttok(&p)) != NULL) g_buf[n][off++] = (BYTE)strtoul(t, NULL, 16);
    } else if (strcmp(cmd, "putw") == 0) {
        /* putw N OFFSET %V|HEX: write a word into buffer N, the low word of variable V or a number
         * (to pass a handle the engine handed out in a structure, or in a word read and written) */
        int n = atoi(nexttok(&p));
        unsigned off = (unsigned)strtoul(nexttok(&p), NULL, 0);
        char* t = nexttok(&p);
        WORD v = t[0] == '%' ? LOWORD(g_var[atoi(t + 1) % 10]) : (WORD)strtoul(t, NULL, 16);
        *(WORD far*)(g_buf[n] + off) = v;
    } else if (strcmp(cmd, "put") == 0) {
        int n = atoi(nexttok(&p));
        unsigned off = (unsigned)strtoul(nexttok(&p), NULL, 0);
        char* t = nexttok(&p);
        _fstrcpy((char far*)(g_buf[n] + off), t + 1);
    } else if (strcmp(cmd, "dump") == 0) {
        int n = atoi(nexttok(&p));
        unsigned off = (unsigned)strtoul(nexttok(&p), NULL, 0);
        unsigned len = (unsigned)strtoul(nexttok(&p), NULL, 0);
        fprintf(g_out, "dump %d+%u:\n", n, off);
        hexdump(g_buf[n] + off, len);
    } else if (strcmp(cmd, "dumpcb") == 0 || strcmp(cmd, "fillcb") == 0) {
        /* dumpcb K OFF LEN / fillcb K OFF HEX...: the far pointer in the running callback's words K, K+1 */
        int k = atoi(nexttok(&p)) & 7;
        unsigned off = (unsigned)strtoul(nexttok(&p), NULL, 0);
        BYTE far* q = (BYTE far*)MAKELONG(g_cw[(k + 1) & 7], g_cw[k]);
        if (cmd[0] == 'd') {
            unsigned len = (unsigned)strtoul(nexttok(&p), NULL, 0);
            fprintf(g_out, "dump w%d+%u:\n", k, off);
            if (q) hexdump(q + off, len);
        } else if (q) {
            char* t;
            q += off;
            while ((t = nexttok(&p)) != NULL && *t) *q++ = (BYTE)strtoul(t, NULL, 16);
        }
    } else if (strcmp(cmd, "dumph") == 0 || strcmp(cmd, "fillh") == 0) {
        /* dumph K OFF LEN / fillh K OFF HEX...: word K of the running callback is a global memory handle */
        int k = atoi(nexttok(&p)) & 7;
        unsigned off = (unsigned)strtoul(nexttok(&p), NULL, 0);
        HGLOBAL h = (HGLOBAL)g_cw[k];
        BYTE far* q = h ? (BYTE far*)GlobalLock(h) : NULL;
        if (cmd[0] == 'd') {
            unsigned len = (unsigned)strtoul(nexttok(&p), NULL, 0);
            fprintf(g_out, "dump h%d+%u:\n", k, off);
            if (q) hexdump(q + off, len);
        } else if (q) {
            char* t;
            BYTE far* d = q + off;
            while ((t = nexttok(&p)) != NULL && *t) *d++ = (BYTE)strtoul(t, NULL, 16);
        }
        if (q) GlobalUnlock(h);
    } else if (strcmp(cmd, "gdump") == 0 || strcmp(cmd, "gfree") == 0) {
        /* gdump N OFF LEN / gfree N: the word at the start of buffer N is a global memory handle */
        int n = atoi(nexttok(&p));
        HGLOBAL h = (n >= 0 && n < MAXBUF && g_buf[n]) ? (HGLOBAL)*(WORD far*)g_buf[n] : 0;
        if (cmd[1] == 'd') {
            unsigned off = (unsigned)strtoul(nexttok(&p), NULL, 0);
            unsigned len = (unsigned)strtoul(nexttok(&p), NULL, 0);
            BYTE far* q = h ? (BYTE far*)GlobalLock(h) : NULL;
            fprintf(g_out, "dump g%d+%u:\n", n, off);
            if (q) { hexdump(q + off, len); GlobalUnlock(h); }
        } else if (h) {
            GlobalFree(h);
        }
    } else if (strcmp(cmd, "dumpr") == 0) {
        unsigned len = (unsigned)strtoul(nexttok(&p), NULL, 0);
        BYTE far* q = (BYTE far*)g_r;
        if (g_oracle) fprintf(g_out, "dump $r:\n"); else fprintf(g_out, "dump %04x:%04x:\n", HIWORD(g_r), LOWORD(g_r));
        if (q) hexdump(q, len);
    } else if (strcmp(cmd, "strr") == 0) {
        char far* q = (char far*)g_r;
        if (g_oracle) fprintf(g_out, "str $r = \"%s\"\n", q ? q : (char far*)"");
        else fprintf(g_out, "str %04x:%04x = \"%s\"\n", HIWORD(g_r), LOWORD(g_r), q ? q : (char far*)"");
    } else if (strncmp(cmd, "call", 4) == 0 && (cmd[4] == 0 || cmd[4] == '.')) {
        WORD w[MAXARG];
        int n = 0;
        char type = cmd[4] ? cmd[5] : 'r';
        char* name = nexttok(&p);
        char* t;
        FARPROC fn = g_dll ? GetProcAddress(g_dll, name) : NULL;
        fprintf(g_out, "%s(", name);
        while ((t = nexttok(&p)) != NULL && n < MAXARG - 1) {
            fprintf(g_out, "%s%s%s", n ? "," : "", t, t[0] == '"' ? "\"" : "");
            if (t[0] == '"') {
                /* each string gets its own copy that stays alive: the engine may keep the pointer
                 * (SeqRegisterEventKind does) */
                char far* q = (char far*)GlobalLock(GlobalAlloc(GMEM_FIXED, strlen(t + 1) + 1));
                _fstrcpy(q, (char far*)(t + 1));
                w[n++] = HIWORD((DWORD)q); w[n++] = LOWORD((DWORD)q);
            } else if (t[0] == '@') {
                int b = atoi(t + 1);
                char* plus = strchr(t, '+');
                BYTE far* q = g_buf[b] + (plus ? (unsigned)strtoul(plus + 1, NULL, 0) : 0);
                w[n++] = HIWORD((DWORD)q); w[n++] = LOWORD((DWORD)q);
            } else if (strncmp(t, "d:", 2) == 0) {
                DWORD v = strtoul(t + 2, NULL, 16);
                w[n++] = HIWORD(v); w[n++] = LOWORD(v);
            } else if (t[0] == 'c' && (t[1] == 'b' || t[1] == 'c') && t[2] >= '0' && t[2] <= '8' && t[3] == 0) {
                DWORD q = (DWORD)g_cbfn[t[2] - '0' + (t[1] == 'c' ? 10 : 0)];
                w[n++] = HIWORD(q); w[n++] = LOWORD(q);
            } else if (t[0] == '%' && t[1] == 'b') {
                /* %bN+OFF: the word at offset OFF of buffer N (a length just read, say) */
                int b = atoi(t + 2);
                char* plus = strchr(t, '+');
                w[n++] = *(WORD far*)(g_buf[b] + (plus ? (unsigned)strtoul(plus + 1, NULL, 0) : 0));
            } else if (t[0] == '%' && t[1] == 'w') {
                w[n++] = g_cw[atoi(t + 2) & 7];
            } else if (t[0] == '%' && t[1] == 'd') {
                DWORD v = g_var[atoi(t + 2) % 10];
                w[n++] = HIWORD(v); w[n++] = LOWORD(v);
            } else if (t[0] == '%') {
                w[n++] = LOWORD(g_var[atoi(t + 1) % 10]);
            } else if (strcmp(t, "hwnd") == 0) {
                w[n++] = (WORD)g_hwnd;
            } else if (strcmp(t, "null") == 0) {
                w[n++] = 0; w[n++] = 0;
            } else if (strcmp(t, "$r") == 0) {
                w[n++] = HIWORD(g_r); w[n++] = LOWORD(g_r);
            } else if (strcmp(t, "$ax") == 0) {
                w[n++] = LOWORD(g_r);
            } else if (strcmp(t, "$dx") == 0) {
                w[n++] = HIWORD(g_r);
            } else {
                w[n++] = (WORD)strtoul(t, NULL, 16);
            }
        }
        if (fn == NULL) {
            fprintf(g_out, ") -> not found\n");
            return;
        }
        if (g_ndo && !g_dodepth) fprintf(g_out, ") ...\n");   /* callbacks with commands print in between */
        if (g_watch && !g_dodepth) snapData();
        g_r = callfar(fn, n, (WORD far*)w);
        if (g_ndo && !g_dodepth) fprintf(g_out, "%s(...", name);
        if (type == 'w') fprintf(g_out, ") -> %04x\n", LOWORD(g_r));
        else if (type == 'd') fprintf(g_out, ") -> %08lx\n", g_r);
        else if (type == 'v') fprintf(g_out, ")\n");
        else if (type == 'p') {
            int b, found = 0;
            if (g_r == 0) fprintf(g_out, ") -> null\n");
            else {
                for (b = 0; b < MAXBUF && !found; ++b)
                    if (g_buf[b] && HIWORD(g_r) == HIWORD((DWORD)g_buf[b]) && LOWORD(g_r) >= LOWORD((DWORD)g_buf[b]) &&
                        LOWORD(g_r) - LOWORD((DWORD)g_buf[b]) <= g_len[b]) {
                        fprintf(g_out, ") -> @%d+%u\n", b, LOWORD(g_r) - LOWORD((DWORD)g_buf[b]));
                        found = 1;
                    }
                if (!found) fprintf(g_out, ") -> ptr\n");
            }
        } else fprintf(g_out, ") -> %04x:%04x\n", HIWORD(g_r), LOWORD(g_r));
        if (g_watch && !g_dodepth) diffData("  ");
        flushcb();
    } else {
        fprintf(g_out, "? %s\n", cmd);
    }
    fflush(g_out);
}

int PASCAL WinMain(HINSTANCE inst, HINSTANCE prev, LPSTR cmdline, int show) {
    char args[256], line[512];
    char *script, *output, *p;
    FILE* in;
    g_inst = inst;
    makecallbacks(inst);
    vtinit();
    _fstrcpy(args, cmdline);
    p = args;
    script = nexttok(&p);
    output = nexttok(&p);
    if (script == NULL || output == NULL) return 1;
    in = fopen(script, "r");
    g_out = fopen(output, "w");
    if (in == NULL || g_out == NULL) return 2;
    while (fgets(line, sizeof line, in)) {
        line[strcspn(line, "\r\n")] = 0;
        run(line);
    }
    fclose(in);
    fclose(g_out);
    if (g_dll) FreeLibrary(g_dll);
    return 0;
}
