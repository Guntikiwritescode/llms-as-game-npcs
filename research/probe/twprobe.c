// twprobe.c: logs the march check objects and march fields of the army named in the watch file ("go <cqi> <turn> <faction>", "end <cqi> <outcome>").
// macOS arm64, loaded with DYLD_INSERT_LIBRARIES.
// Files: $TWPROBE_LOG and $TWPROBE_WATCH, or twprobe.log and twprobe_watch.txt in $TW_GAME_IO. Test env: TWPROBE_V0, TWPROBE_V1, TWPROBE_ANYHOST=1.
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <unistd.h>
#include <sys/mman.h>

#define IMG_VTAB0 0x103d45ff0ULL
#define IMG_VTAB1 0x103d46020ULL

static FILE *g_log;
static uint64_t g_v0, g_v1;
static const char *g_watchfile;

static double now_ms(void) { struct timeval tv; gettimeofday(&tv, NULL); return tv.tv_sec * 1000.0 + tv.tv_usec / 1000.0; }
static int rd(uint64_t a, void *out, size_t n) {
    if (a < 0x1000) return 0;
    mach_vm_size_t got = 0;
    kern_return_t kr = mach_vm_read_overwrite(mach_task_self(), (mach_vm_address_t)a, n, (mach_vm_address_t)out, &got);
    return kr == KERN_SUCCESS && got == n;
}
static uint64_t r64(uint64_t a, int *ok) { uint64_t v = 0; if (!rd(a, &v, 8)) *ok = 0; return v; }
static uint32_t r32(uint64_t a, int *ok) { uint32_t v = 0; if (!rd(a, &v, 4)) *ok = 0; return v; }
static uint8_t r8(uint64_t a, int *ok) { uint8_t v = 0; if (!rd(a, &v, 1)) *ok = 0; return v; }

static void logf_(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
static void logf_(const char *fmt, ...) {
    if (!g_log) return;
    va_list ap; va_start(ap, fmt);
    fprintf(g_log, "%.0f ", now_ms());
    vfprintf(g_log, fmt, ap);
    fputc('\n', g_log);
    fflush(g_log);
    va_end(ap);
}

// the class name of a C++ object: [obj] = vtable, [vtable-8] = typeinfo, [typeinfo+8] = mangled name
static void cls(uint64_t obj, char *out, size_t cap) {
    int ok = 1; out[0] = 0;
    if (!obj) { snprintf(out, cap, "null"); return; }
    uint64_t vt = r64(obj, &ok); if (!ok || !vt) { snprintf(out, cap, "unreadable"); return; }
    uint64_t ti = r64(vt - 8, &ok); if (!ok || !ti) { snprintf(out, cap, "vt=0x%llx", (unsigned long long)vt); return; }
    uint64_t np = r64(ti + 8, &ok);
    char b[120] = {0};
    // the name pointer can carry a high flag bit (non-unique type names on arm64); clear it
    np &= 0x7fffffffffffffffULL;
    if (!ok || !np || !rd(np, b, sizeof b - 1)) { snprintf(out, cap, "vt=0x%llx", (unsigned long long)vt); return; }
    for (size_t i = 0; i < sizeof b && b[i]; i++) if (b[i] < 32 || b[i] > 126) { b[i] = 0; break; }
    snprintf(out, cap, "%s", b[0] ? b : "?");
}

static int scan_models(uint64_t *out, int max) {
    int n = 0;
    mach_vm_address_t addr = 0;
    static uint64_t buf[1 << 19];
    while (n < max) {
        mach_vm_size_t size = 0; natural_t depth = 0;
        vm_region_submap_info_data_64_t info; mach_msg_type_number_t cnt = VM_REGION_SUBMAP_INFO_COUNT_64;
        if (mach_vm_region_recurse(mach_task_self(), &addr, &size, &depth, (vm_region_recurse_info_t)&info, &cnt) != KERN_SUCCESS) break;
        if (info.is_submap) { addr += size; continue; }
        if ((info.protection & VM_PROT_READ) && (info.protection & VM_PROT_WRITE) && info.pages_resident > 0 && size < (8ULL << 30)) {
            for (mach_vm_address_t p = addr; p < addr + size && n < max; p += sizeof(buf)) {
                mach_vm_size_t chunk = addr + size - p; if (chunk > sizeof(buf)) chunk = sizeof(buf);
                static char vec[(4 << 20) / 4096 + 1];
                if (mincore((void *)p, chunk, vec) != 0) continue;
                size_t pg = getpagesize(), np = (chunk + pg - 1) / pg, inc = 0;
                for (size_t k = 0; k < np; k++) if (vec[k] & MINCORE_INCORE) { inc = 1; break; }
                if (!inc) continue;
                mach_vm_size_t got = 0;
                if (mach_vm_read_overwrite(mach_task_self(), p, chunk, (mach_vm_address_t)buf, &got) != KERN_SUCCESS) continue;
                size_t words = got / 8;
                for (size_t i = 0; i + 4 < words; i += 2) if (buf[i] == g_v0 && buf[i + 4] == g_v1) { out[n++] = p + i * 8; if (n >= max) break; }
            }
        }
        addr += size;
    }
    return n;
}

// the character with this cqi in the current faction's list (F+0x900, count F+0x8fc; cqi at char+0xe8)
static uint64_t find_char(uint64_t F, uint32_t cqi) {
    int o = 1;
    uint32_t cnt = r32(F + 0x8fc, &o); uint64_t arr = r64(F + 0x900, &o);
    if (!o || !arr || cnt > 4000) return 0;
    for (uint32_t k = 0; k < cnt; k++) {
        int ok = 1; uint64_t h = r64(arr + 8 * k, &ok); if (!ok || !h) continue;
        uint64_t C = r64(h, &ok); if (!ok || !C) continue;
        if (r32(C + 0xe8, &ok) == cqi && ok) return C;
    }
    return 0;
}

static void describe(uint64_t M, uint64_t C, char *out, size_t cap) {
    int ok = 1; size_t l = 0; char a[128], b[128], c[128], d[128], e[128], f[128], g[128];
    uint64_t fh = r64(C + 0x300, &ok); uint64_t force = (ok && fh) ? r64(fh, &ok) : 0; ok = 1;
    uint64_t h5f8 = force ? r64(force + 0x5f8, &ok) : 0; ok = 1;
    uint64_t S1 = h5f8 ? r64(h5f8 + 0x90, &ok) : 0; ok = 1;
    uint64_t h680 = force ? r64(force + 0x680, &ok) : 0; ok = 1;
    uint64_t S2 = h680 ? r64(h680 + 0x78, &ok) : 0; ok = 1;
    uint64_t p1 = S1 ? r64(S1 + 0x150, &ok) : 0; ok = 1;
    uint64_t p2 = S2 ? r64(S2 + 0x160, &ok) : 0; ok = 1;
    uint64_t m0 = r64(C + 0x8e0, &ok), m1 = r64(C + 0x8f0, &ok), m2 = r64(C + 0x8f8, &ok); ok = 1;
    uint8_t mv = r8(C + 0x930, &ok); ok = 1;
    cls(h5f8, a, sizeof a); cls(S1, b, sizeof b); cls(h680, c, sizeof c); cls(S2, d, sizeof d);
    cls(m0, e, sizeof e); cls(m1, f, sizeof f); cls(m2, g, sizeof g);
    uint64_t mm = r64(M + 0x2a90, &ok); uint64_t G = r64(r64(mm + 0x20, &ok) + 0x98, &ok);
    uint32_t walker = r32(mm + 0xd8, &ok); uint32_t wstate = r32(r64(G + 0x2aa0, &ok) + 0x58, &ok);
    uint64_t p2aa8 = r64(G + 0x2aa8, &ok); uint64_t e2aa8 = p2aa8 ? r64(p2aa8, &ok) : 0;
    // f5f8, f680, c8e0, c8f0, c8f8: class of the object at that offset in the army (f) or character (c); S1/S2_pend: the two pending-order pointers; x2aa8: entry at +0x2aa8 of the game object
    l += snprintf(out + l, cap - l, "move_byte=%u force=0x%llx f5f8=%s S1=%s S1_pend=0x%llx f680=%s S2=%s S2_pend=0x%llx",
                  mv, (unsigned long long)force, a, b, (unsigned long long)p1, c, d, (unsigned long long)p2);
    l += snprintf(out + l, cap - l, " c8e0=%s c8f0=%s c8f8=%s walker=%u world=%u x2aa8=%s", e, f, g, walker, wstate, e2aa8 ? "SET" : "empty");
}

static void *run(void *arg) {
    (void)arg;
    sleep(getenv("TWPROBE_ANYHOST") ? 0 : 20);
    uint64_t M[4] = {0}; int nm = 0; double last_scan = 0, last_beat = 0;
    char lastw[256] = {0};
    uint32_t wcqi = 0; uint64_t wC = 0; double w_t0 = 0; char wlast[1024] = {0}; int wlines = 0;
    logf_("TWPROBE start v0=0x%llx v1=0x%llx watchfile=%s", (unsigned long long)g_v0, (unsigned long long)g_v1, g_watchfile);
    for (;;) {
        double t = now_ms();
        if (nm) { int o = 1; if (r64(M[0], &o) != g_v0 || !o) { nm = 0; logf_("TWPROBE model gone"); } }
        if (!nm && t - last_scan > 10000) {
            last_scan = t; nm = scan_models(M, 4);
            logf_("TWPROBE scan found=%d in %.0f ms first=0x%llx", nm, now_ms() - t, (unsigned long long)(nm ? M[0] : 0));
        }
        char wb[256] = {0};
        FILE *wf = fopen(g_watchfile, "r");
        if (wf) { if (!fgets(wb, sizeof wb, wf)) wb[0] = 0; fclose(wf); }
        size_t wl = strlen(wb); while (wl && (wb[wl - 1] == '\n' || wb[wl - 1] == '\r')) wb[--wl] = 0;
        if (wb[0] && strcmp(wb, lastw) != 0) {
            memcpy(lastw, wb, sizeof lastw);
            logf_("WATCHFILE %s", wb);
            unsigned c = 0;
            if (sscanf(wb, "go %u", &c) == 1) { wcqi = c; wC = 0; w_t0 = now_ms(); wlast[0] = 0; wlines = 0; }
            else if (sscanf(wb, "end %u", &c) == 1 && c == wcqi) {
                if (wC && nm) { char d[1024]; describe(M[0], wC, d, sizeof d); logf_("END cqi=%u %s", wcqi, d); }
                wcqi = 0; wC = 0;
            }
        }
        if (nm && wcqi) {
            int o = 1; uint64_t mm = r64(M[0] + 0x2a90, &o); uint64_t G = r64(r64(mm + 0x20, &o) + 0x98, &o);
            uint64_t F = r64(r64(G + 0x2a88, &o) + 0x60, &o);
            if (!wC && F) { wC = find_char(F, wcqi); logf_("FIND cqi=%u char=0x%llx", wcqi, (unsigned long long)wC); }
            if (wC) {
                char d[1024]; describe(M[0], wC, d, sizeof d);
                if (strcmp(d, wlast) != 0 && wlines < 300) { logf_("W cqi=%u t=%.0f %s", wcqi, now_ms() - w_t0, d); memcpy(wlast, d, sizeof d); wlines++; }
            }
            if (now_ms() - w_t0 > 25000) { logf_("WATCH timeout cqi=%u", wcqi); wcqi = 0; wC = 0; }
        }
        if (t - last_beat > 5000) { last_beat = t; logf_("B nm=%d", nm); }
        usleep(wcqi ? 100000 : 50000);
    }
    return NULL;
}

__attribute__((constructor)) static void twprobe_init(void) {
    const char *self = NULL; intptr_t slide = 0;
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const struct mach_header *h = _dyld_get_image_header(i);
        if (h && h->filetype == MH_EXECUTE) { self = _dyld_get_image_name(i); slide = _dyld_get_image_vmaddr_slide(i); break; }
    }
    if (!getenv("TWPROBE_ANYHOST")) {
        if (!self || !strstr(self, "Contents/MacOS/Total War ROME II")) return;
    }
    static char logpath[1024], watchpath[1024];
    const char *io = getenv("TW_GAME_IO");
    const char *lp = getenv("TWPROBE_LOG"), *wp = getenv("TWPROBE_WATCH");
    const char *sep = (io && *io && io[strlen(io) - 1] != '/') ? "/" : "";
    if (!lp && io) { snprintf(logpath, sizeof logpath, "%s%stwprobe.log", io, sep); lp = logpath; }
    if (!wp && io) { snprintf(watchpath, sizeof watchpath, "%s%stwprobe_watch.txt", io, sep); wp = watchpath; }
    if (!lp || !wp) return;
    g_log = fopen(lp, "a");
    if (!g_log) return;
    g_watchfile = wp;
    g_v0 = IMG_VTAB0 + slide; g_v1 = IMG_VTAB1 + slide;
    if (getenv("TWPROBE_V0")) g_v0 = strtoull(getenv("TWPROBE_V0"), NULL, 0);
    if (getenv("TWPROBE_V1")) g_v1 = strtoull(getenv("TWPROBE_V1"), NULL, 0);
    logf_("TWPROBE loaded into %s slide=0x%lx", self ? self : "?", (long)slide);
    pthread_t th; pthread_create(&th, NULL, run, NULL); pthread_detach(th);
}
