// Test host for twprobe: fake model/faction/character/force with the probe's offsets, real C++ objects for the class names
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <unistd.h>
struct STANCE_AMBUSH_STATE { virtual ~STANCE_AMBUSH_STATE() {} virtual int busy() { return 1; } char pad[0x200]; };
struct STANCE_DEFAULT_STATE { virtual ~STANCE_DEFAULT_STATE() {} virtual int busy() { return 0; } char pad[0x200]; };
struct HOLDER { virtual ~HOLDER() {} char pad[0x100]; };
struct MARCH { virtual ~MARCH() {} char pad[0x80]; };
static void put64(void *b, size_t o, uint64_t v) { memcpy((char *)b + o, &v, 8); }
static void put32(void *b, size_t o, uint32_t v) { memcpy((char *)b + o, &v, 4); }
static void wfile(const char *p, const char *s) { FILE *f = fopen(p, "w"); fputs(s, f); fclose(f); }
int main() {
    uint64_t V0 = strtoull(getenv("TWPROBE_V0"), NULL, 0), V1 = strtoull(getenv("TWPROBE_V1"), NULL, 0);
    const char *W = getenv("TWPROBE_WATCH");
    char *M = (char *)aligned_alloc(16, 0x3000); memset(M, 0, 0x3000);
    char *mm = (char *)calloc(1, 0x200), *g1 = (char *)calloc(1, 0x200), *fm = (char *)calloc(1, 0x100), *Wd = (char *)calloc(1, 0x100);
    char *F = (char *)calloc(1, 0x1000);
    put64(M, 0, V0); put64(M, 0x20, V1);
    put64(M, 0x2a90, (uint64_t)mm); put64(mm, 0x20, (uint64_t)g1); put64(g1, 0x98, (uint64_t)M);
    put64(M, 0x2a88, (uint64_t)fm); put64(fm, 0x60, (uint64_t)F);
    put64(M, 0x2aa0, (uint64_t)Wd); put32(Wd, 0x58, 12);
    char *C = (char *)calloc(1, 0x1000); put32(C, 0xe8, 777);
    uint64_t *H = (uint64_t *)calloc(1, 8); H[0] = (uint64_t)C; uint64_t *HP = (uint64_t *)calloc(1, 8); HP[0] = (uint64_t)H;
    put32(F, 0x8fc, 1); put64(F, 0x900, (uint64_t)HP);
    char *force = (char *)calloc(1, 0x1000); uint64_t *fh = (uint64_t *)calloc(1, 8); fh[0] = (uint64_t)force; put64(C, 0x300, (uint64_t)fh);
    HOLDER *h1 = new HOLDER(), *h2 = new HOLDER();
    STANCE_AMBUSH_STATE *amb = new STANCE_AMBUSH_STATE(); STANCE_DEFAULT_STATE *def = new STANCE_DEFAULT_STATE();
    put64(force, 0x5f8, (uint64_t)h1); put64(force, 0x680, (uint64_t)h2);
    put64(h1, 0x90, (uint64_t)amb); put64(h2, 0x78, (uint64_t)def);
    sleep(2);
    wfile(W, "go 777 3 rom_carthage\n");
    usleep(500000);
    put64(h1, 0x90, (uint64_t)def);
    usleep(400000);
    MARCH *mo = new MARCH(); put64(C, 0x8f0, (uint64_t)mo);
    usleep(400000);
    wfile(W, "end 777 moved\n");
    usleep(500000);
    return 0;
}
