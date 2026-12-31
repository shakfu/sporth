/* Zero and negative sizes, counts and frequencies in soundpipe modules. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include "soundpipe.h"

static int failures = 0;

/* not assert(): Release builds define NDEBUG */
#define CHECK(cond) do { \
    if(!(cond)) { \
        fprintf(stderr, "%s:%d: FAILED: %s\n", __FILE__, __LINE__, #cond); \
        failures++; \
    } \
} while(0)

static void test_createn(int nchan, int expected)
{
    sp_data *sp;
    sp_createn(&sp, nchan);
    CHECK(sp->nchan == expected);
    CHECK(sp_out(sp, 0, 1) == SP_OK);
    sp_destroy(&sp);
}

/* An impulse must come out after exactly `expected` samples. */
static void test_delay(sp_data *sp, SPFLOAT time, uint32_t expected)
{
    sp_delay *d;
    SPFLOAT in, out;
    uint32_t i;

    sp_delay_create(&d);
    sp_delay_init(sp, d, time);
    CHECK(d->bufsize == expected);
    if(d->bufsize == expected) {
        for(i = 0; i <= expected; i++) {
            in = (i == 0);
            sp_delay_compute(sp, d, &in, &out);
            CHECK(out == (i == expected));
        }
    }
    sp_delay_destroy(&d);
}

static void test_ftbl_create(sp_data *sp, size_t size, size_t expected)
{
    sp_ftbl *ft;
    CHECK(sp_ftbl_create(sp, &ft, size) == SP_OK);
    CHECK(ft->size == expected);
    CHECK(ft->tbl[0] == 0);
    sp_ftbl_destroy(&ft);
}

static void test_ftbl_bind(sp_data *sp)
{
    SPFLOAT tbl[4] = {1, 2, 3, 4};
    sp_ftbl *ft;

    CHECK(sp_ftbl_bind(sp, &ft, tbl, 0) == SP_NOT_OK);
    CHECK(ft == NULL);

    CHECK(sp_ftbl_bind(sp, &ft, tbl, 4) == SP_OK);
    CHECK(ft->size == 4);
    CHECK(ft->tbl == tbl);
    sp_ftbl_destroy(&ft);
}

/* Feed an impulse; output must stay bounded. */
#define TEST_BUFFERED(name, sp, time, expected) do { \
    sp_##name *p; \
    SPFLOAT in, out; \
    int i; \
    sp_##name##_create(&p); \
    sp_##name##_init(sp, p, time); \
    CHECK(p->bufsize == (expected)); \
    if(p->bufsize == (expected)) { \
        for(i = 0; i < 1000; i++) { \
            in = (i == 0); \
            sp_##name##_compute(sp, p, &in, &out); \
            if(!(fabs(out) <= 1)) break; \
        } \
        CHECK(i == 1000); \
    } \
    sp_##name##_destroy(&p); \
} while(0)

static void test_gen_rand(sp_data *sp, const char *args, size_t expected)
{
    sp_ftbl *ft;
    sp_ftbl_create(sp, &ft, 8);
    CHECK(sp_gen_rand(sp, ft, args) == SP_OK);
    CHECK(ft->size == expected);
    sp_ftbl_destroy(&ft);
}

static void test_sdelay(sp_data *sp, int size, int expected)
{
    sp_sdelay *d;
    SPFLOAT in, out;
    int i;

    sp_sdelay_create(&d);
    sp_sdelay_init(sp, d, size);
    CHECK(d->size == expected);
    if(d->size == expected) {
        for(i = 0; i <= expected; i++) {
            in = (i == 0);
            sp_sdelay_compute(sp, d, &in, &out);
            CHECK(out == (i == expected));
        }
    }
    sp_sdelay_destroy(&d);
}

/* A count of n cycles through 0..n-1. */
static void test_count(sp_data *sp, int count, int period)
{
    sp_count *c;
    SPFLOAT in = 1, out;
    int i;

    sp_count_create(&c);
    sp_count_init(sp, c);
    c->count = count;
    for(i = 0; i < 9; i++) {
        sp_count_compute(sp, c, &in, &out);
        CHECK(out == i % period);
    }
    sp_count_destroy(&c);
}

/* Dividing by n passes every nth trigger. */
static void test_tdiv(sp_data *sp, uint32_t num, int period)
{
    sp_tdiv *t;
    SPFLOAT in = 1, out;
    int i;

    sp_tdiv_create(&t);
    sp_tdiv_init(sp, t);
    t->num = num;
    for(i = 0; i < 9; i++) {
        sp_tdiv_compute(sp, t, &in, &out);
        CHECK(out == (i % period == 0));
    }
    sp_tdiv_destroy(&t);
}

static void test_randh(sp_data *sp, SPFLOAT freq, uint32_t expected)
{
    sp_randh *r;
    SPFLOAT out;

    sp_randh_create(&r);
    sp_randh_init(sp, r);
    r->freq = freq;
    sp_randh_compute(sp, r, NULL, &out);
    CHECK(r->dur == expected);
    CHECK(out >= 0 && out <= 1);
    sp_randh_destroy(&r);
}

/* A trigger repeats the first segment until the buffer has filled. */
static void test_rpt_repeats(sp_data *sp, SPFLOAT maxdur, int nsamps)
{
    sp_rpt *r;
    SPFLOAT trig, in, out;
    int i, size, bad = 0;

    sp_rpt_create(&r);
    sp_rpt_init(sp, r, maxdur);
    CHECK(r->aux.size == nsamps * sizeof(SPFLOAT));
    r->bpm = 600;
    r->div = 4;
    r->rep = 100;
    size = sp->sr / 40;
    for(i = 0; i < nsamps + 100; i++) {
        trig = (i == 0);
        in = i;
        sp_rpt_compute(sp, r, &trig, &in, &out);
        if(out != (i < nsamps ? i % size : i)) bad++;
    }
    CHECK(bad == 0);
    sp_rpt_destroy(&r);
}

/* Settings with no valid segment length report an error and pass the input. */
static void test_rpt_invalid(sp_data *sp, SPFLOAT maxdur, SPFLOAT bpm, int div)
{
    sp_rpt *r;
    SPFLOAT trig = 1, in = 1, out;

    sp_rpt_create(&r);
    sp_rpt_init(sp, r, maxdur);
    r->bpm = bpm;
    r->div = div;
    sp_rpt_compute(sp, r, &trig, &in, &out);
    trig = 0;
    in = 2;
    CHECK(sp_rpt_compute(sp, r, &trig, &in, &out) == SP_NOT_OK);
    CHECK(out == 2);
    sp_rpt_destroy(&r);
}

/* div breaks mid-repeat, is restored, and the next trigger repeats again. */
static void test_rpt_recovers(sp_data *sp)
{
    sp_rpt *r;
    SPFLOAT trig, in, out;
    int i, expected, status, bad = 0;
    const int size = sp->sr / 40, fail = 2000, restore = 2001, retrig = 3000;

    sp_rpt_create(&r);
    sp_rpt_init(sp, r, 1);
    r->bpm = 600;
    r->rep = 100;
    for(i = 0; i < 9000; i++) {
        trig = (i == 0 || i == retrig);
        in = i;
        r->div = (i >= fail && i < restore) ? 0 : 4;
        status = sp_rpt_compute(sp, r, &trig, &in, &out);
        if(i < fail) expected = i % size;
        else if(i < retrig) expected = i;
        else expected = retrig + (i - retrig) % size;
        if(out != expected) bad++;
        if(status != (i >= fail && i < retrig ? SP_NOT_OK : SP_OK)) bad++;
    }
    CHECK(bad == 0);
    sp_rpt_destroy(&r);
}

/* Frame sizes outside openlpc's limits are clamped. */
static void test_lpc(sp_data *sp, int framesize, int expected)
{
    sp_lpc *l;
    SPFLOAT in, out;
    int i, bad = 0;

    sp_lpc_create(&l);
    sp_lpc_init(sp, l, framesize);
    CHECK(l->framesize == expected);
    if(l->framesize == expected) {
        for(i = 0; i < 10000; i++) {
            in = 0.5 * sin(i * 0.06);
            sp_lpc_compute(sp, l, &in, &out);
            if(!(fabs(out) <= 1.01)) bad++;
        }
    }
    CHECK(bad == 0);
    sp_lpc_destroy(&l);
}

static void test_nsmp(sp_data *sp)
{
    sp_nsmp *n;
    sp_ftbl *ft;
    SPFLOAT trig = 1, out = 1;

    sp_ftbl_create(sp, &ft, 8);

    /* no entries: silence */
    sp_nsmp_create(&n);
    CHECK(sp_nsmp_init(sp, n, ft, sp->sr, "/dev/null") == SP_OK);
    sp_nsmp_compute(sp, n, &trig, &out);
    CHECK(out == 0);
    sp_nsmp_destroy(&n);

    /* a failed or missing init must still be safe to destroy */
    sp_nsmp_create(&n);
    CHECK(sp_nsmp_init(sp, n, ft, sp->sr, "/no/such.ini") == SP_NOT_OK);
    sp_nsmp_destroy(&n);
    sp_nsmp_create(&n);
    sp_nsmp_destroy(&n);

    sp_ftbl_destroy(&ft);
}

/* Window sizes are rounded down to a power of two, and are at least 8. */
static void test_mincer(sp_data *sp, int winsize, int expected)
{
    sp_mincer *m;
    sp_ftbl *ft;
    SPFLOAT out;
    int i, bad = 0;

    sp_ftbl_create(sp, &ft, 4096);
    sp_gen_sine(sp, ft);
    sp_mincer_create(&m);
    sp_mincer_init(sp, m, ft, winsize);
    CHECK(m->N == expected);
    if(m->N == expected) {
        for(i = 0; i < 5000; i++) {
            m->time = (SPFLOAT)i / sp->sr;
            sp_mincer_compute(sp, m, NULL, &out);
            if(!(fabs(out) <= 2)) bad++;
        }
    }
    CHECK(bad == 0);
    sp_mincer_destroy(&m);
    sp_ftbl_destroy(&ft);
}

static void test_padsynth(sp_data *sp, size_t size, int expected)
{
    sp_ftbl *ft, *amps;

    sp_ftbl_create(sp, &ft, size);
    sp_ftbl_create(sp, &amps, 1);
    sp_gen_vals(sp, amps, "0 1 0.5");
    CHECK(sp_gen_padsynth(sp, ft, amps, 440, 40) == expected);
    sp_ftbl_destroy(&ft);
    sp_ftbl_destroy(&amps);
}

/* The source is silent, so the result must be too. */
static void test_scrambler(sp_data *sp, size_t size, int expected)
{
    sp_ftbl *src, *dst;

    sp_ftbl_create(sp, &src, size);
    CHECK(sp_gen_scrambler(sp, src, &dst) == expected);
    if(expected == SP_OK) {
        CHECK(dst->tbl[0] == 0);
        sp_ftbl_destroy(&dst);
    } else {
        CHECK(dst == NULL);
    }
    sp_ftbl_destroy(&src);
}

int main(void)
{
    sp_data *sp;

    test_createn(0, 1);
    test_createn(-1, 1);
    test_createn(2, 2);

    sp_create(&sp);
    test_delay(sp, 0, 1);
    test_delay(sp, -0.1, 1);
    test_delay(sp, 10.0 / sp->sr, 10);
    test_ftbl_create(sp, 0, 1);
    test_ftbl_create(sp, 8, 8);
    test_ftbl_bind(sp);
    test_gen_rand(sp, "1 0", 1);
    test_gen_rand(sp, "1 0.5 2 0.5", 8);
    TEST_BUFFERED(comb, sp, 0, 1);
    TEST_BUFFERED(comb, sp, -0.1, 1);
    TEST_BUFFERED(comb, sp, 0.01, 441);
    TEST_BUFFERED(allpass, sp, 0, 1);
    TEST_BUFFERED(allpass, sp, -0.1, 1);
    TEST_BUFFERED(allpass, sp, 0.01, 441);
    TEST_BUFFERED(reverse, sp, 0, 1);
    TEST_BUFFERED(reverse, sp, -0.1, 1);
    TEST_BUFFERED(reverse, sp, 0.01, 882);
    test_sdelay(sp, 0, 1);
    test_sdelay(sp, -1, 1);
    test_sdelay(sp, 10, 10);
    test_count(sp, 0, 1);
    test_count(sp, 4, 4);
    test_tdiv(sp, 0, 1);
    test_tdiv(sp, 3, 3);
    test_randh(sp, 0, 1);
    test_randh(sp, -5, 1);
    test_randh(sp, -sp->sr, 1);
    test_randh(sp, 0.000001, UINT32_MAX);
    test_randh(sp, 10, 4411);
    test_rpt_repeats(sp, 0.5, 22050);
    test_rpt_repeats(sp, 1, 44100);
    test_rpt_repeats(sp, 1.5, 66150);
    /* these print the module's own errors to stderr */
    test_rpt_invalid(sp, 0, 130, 4);
    test_rpt_invalid(sp, -1, 130, 4);
    test_rpt_invalid(sp, 1, 130, 0);
    test_rpt_invalid(sp, 1, 130, -4);
    test_rpt_invalid(sp, 1, 0, 4);
    test_rpt_recovers(sp);
    test_lpc(sp, 0, 2);
    test_lpc(sp, -1, 2);
    test_lpc(sp, 512, 512);
    test_lpc(sp, 667, 667);
    test_lpc(sp, 4096, 667);
    test_nsmp(sp);
    test_mincer(sp, -1, 8);
    test_mincer(sp, 1, 8);
    test_mincer(sp, 31, 16);
    test_mincer(sp, 1024, 1024);
    test_padsynth(sp, 1, SP_NOT_OK);
    test_padsynth(sp, 1023, SP_NOT_OK);
    test_padsynth(sp, 2, SP_OK);
    test_padsynth(sp, 1024, SP_OK);
    test_scrambler(sp, 1, SP_NOT_OK);
    test_scrambler(sp, 2, SP_OK);
    test_scrambler(sp, 1023, SP_OK);
    sp_destroy(&sp);

    if(failures == 0) printf("soundpipe edge cases PASSED\n");
    return failures != 0;
}
