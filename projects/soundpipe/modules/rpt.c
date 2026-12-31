#include <math.h>
#include <stdlib.h>
#include "soundpipe.h"

static int sp_rpt_set(sp_rpt *p, SPFLOAT bpm, int div, int rep);

int sp_rpt_create(sp_rpt **p)
{
    *p = calloc(1, sizeof(sp_rpt));
    return SP_OK;
}

int sp_rpt_destroy(sp_rpt **p)
{
    sp_rpt *pp = *p;
    sp_auxdata_free(&pp->aux);
    free(*p);
    return SP_OK;
}

int sp_rpt_init(sp_data *sp, sp_rpt *p, SPFLOAT maxdur)
{
    SPFLOAT nsamps = round(maxdur * sp->sr);
    p->size = nsamps < 1 ? 1 : (uint32_t)nsamps;
    sp_auxdata_alloc(&p->aux, p->size * sizeof(SPFLOAT));
    p->playpos = 0;
    p->bufpos = 0;
    p->running = 0;
    p->reps = 4;
    p->count = p->reps;
    p->sr = sp->sr;
    p->bpm = 130;
    p->div = 4;
    p->rep = 4;
    p->rc = SP_OK;
    return SP_OK;
}

int sp_rpt_compute(sp_data *sp, sp_rpt *p, SPFLOAT *trig,
        SPFLOAT *in, SPFLOAT *out)
{
    SPFLOAT *buf = (SPFLOAT *)p->aux.ptr;

    if (*trig > 0) {
        p->rc = sp_rpt_set(p, p->bpm, p->div, p->rep);
        p->running = 1;
        p->playpos = 0;
        p->bufpos = 0;
        p->count = p->reps + 1;
    } else if (p->rc == SP_OK && p->bufpos * sizeof(SPFLOAT) < p->aux.size) {
        p->rc = sp_rpt_set(p, p->bpm, p->div, p->rep);
    }

    /* after an error, pass the input through until a trigger succeeds */
    if (p->rc == SP_NOT_OK) {
        *out = *in;
        return SP_NOT_OK;
    }

    if (p->bufpos * sizeof(SPFLOAT) < p->aux.size) {
        buf[p->bufpos] = *in;
        p->bufpos++;
    } else {
        p->running = 0;
    }

    if(p->running && p->count > 0) {
        if (p->playpos == 0) {
            p->count--;
        }
        *out = buf[p->playpos];
        p->playpos = (p->playpos + 1) % p->size;
    } else {
        *out = *in;
    }

    return SP_OK;
}

static int sp_rpt_set(sp_rpt *p, SPFLOAT bpm, int div, int rep)
{
    double size = (p->sr * (60.0 / bpm)) / (SPFLOAT) div;
    p->reps = rep;
    /* range-check before converting; bpm or div may be zero or negative */
    if (!(size >= 1)) {
        fprintf(stderr, "Error: Size must be at least one sample.\n");
        return SP_NOT_OK;
    } else if (floor(size) > p->aux.size / sizeof(SPFLOAT)) {
        fprintf(stderr, "Error: not enough memory allocated for buffer.\n");
        return SP_NOT_OK;
    } else {
        p->size = (uint32_t)size;
    }
    return SP_OK;
}
