#include <string.h>
#include <stdlib.h>
#include "soundpipe.h"

int sp_reverse_create(sp_reverse **p)
{
    *p = calloc(1, sizeof(sp_reverse));
    return SP_OK;
}

int sp_reverse_destroy(sp_reverse **p)
{
    sp_reverse *pp = *p;
    sp_auxdata_free(&pp->buf);
    free(*p);
    return SP_OK;
}

int sp_reverse_init(sp_data *sp, sp_reverse *p, SPFLOAT delay)
{
    SPFLOAT nsamps = delay * sp->sr * 2;
    p->bufpos = 0;
    p->bufsize = nsamps < 1 ? 1 : (uint32_t)nsamps;
    sp_auxdata_alloc(&p->buf, p->bufsize * sizeof(SPFLOAT));
    return SP_OK;
}

int sp_reverse_compute(sp_data *sp, sp_reverse *p, SPFLOAT *in, SPFLOAT *out)
{
    SPFLOAT *buf = (SPFLOAT *)p->buf.ptr;
    *out = buf[p->bufpos];
    buf[(p->bufsize - 1) - p->bufpos] = *in;
    p->bufpos = (p->bufpos + 1) % p->bufsize;
    return SP_OK;
}
