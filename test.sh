#!/bin/bash

set -o pipefail

# Find the sporth binary (check build directory first, then current directory)
if [ -x "build/bin/sporth" ]; then
    SPORTH="build/bin/sporth"
elif [ -x "./sporth" ]; then
    SPORTH="./sporth"
else
    echo "Error: sporth binary not found. Run 'make' first."
    exit 1
fi

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
   MD5=md5sum
else
   MD5=md5
fi

# USE_DOUBLE builds write 64-bit samples, so they have their own checksums
DOUBLE=0
if [ "$SPORTH" = "build/bin/sporth" ] &&
    grep -qiE '^USE_DOUBLE:BOOL=(ON|1|TRUE|YES|Y)$' build/CMakeCache.txt; then
    DOUBLE=1
fi

failures=0

# test_example <file> <float md5> <double md5>
test_example() {
    local expected=$2
    if [ $DOUBLE == 1 ]; then expected=$3; fi

    $SPORTH -b raw examples/$1 | $MD5 | grep -q "$expected"

    if [ $? == 0 ]; then
        echo "$1 PASSED"
    else
        echo "$1 FAILED. Expected $expected. Got \`$SPORTH -b raw examples/$1 | $MD5\`"
        failures=$((failures + 1))
    fi
}

test_example biscale.sp d902fdb14c75724de42fb1790f0212ae 2f18a2bbaec18428c26beddd3a171bd4
test_example blsquare.sp bac5404c8f8067e850a21bd5bd75cd24 2fa0191898f16eaf159737a09f63a84e
test_example bltriangle.sp da40c30423ac484aa7c7c259fecf82bd 0a2ee7b17df4829b01986afe35ba53cd
# test_example branch.sp ee6fcdd92cfb6539e2a323fb58804523
# test_example buthp.sp 2e27fa59191775bd1c212fdd1df03f77
# test_example butlp.sp 34480c097eea3b61b296fe4bd97d6efb
# test_example comb.sp d41d8cd98f00b204e9800998ecf8427e
test_example count.sp 01413f27c03e9775950ee1c0ce698a34 c4e3339a7b1b902149b8e02a331d955b
test_example crossfade.sp 264f8bd479c2f0cffd4fef75660034db e4201f336aecbcbb7813670a91106f97
test_example dialtone.sp 18c09f8c3527efe8dc3937b105881ebb bc3541a769a5108aa480904d8e12dec8
test_example dmetro.sp d901386900672985334cae3a3c64d9f8 ba51608b7652d8d08739dd5aaeafaa23
test_example dtrig.sp aa2c07a87613e1722d76f1884d8820e7 73c40f99fed0168f3a2e35822572bf91
test_example expon.sp 4946ba5a108b90d2097a543d5d3f7973 3d04eb097e1fd2ef716cfa573318d272
# test_example f.sp d41d8cd98f00b204e9800998ecf8427e
# test_example filelist.txt d41d8cd98f00b204e9800998ecf8427e
test_example fm.sp 592e0ff0f180c56962ca854a0b79575d c52b5ec995ed243719ac31334a618de3
# test_example fof.sp d41d8cd98f00b204e9800998ecf8427e
# test_example fog.sp d41d8cd98f00b204e9800998ecf8427e
# test_example gain.c d41d8cd98f00b204e9800998ecf8427e
# test_example gbuzz.sp d41d8cd98f00b204e9800998ecf8427e
# test_example gen_line.sp d41d8cd98f00b204e9800998ecf8427e
# test_example gen_sinesum.sp d41d8cd98f00b204e9800998ecf8427e
# test_example gen_sporth.sp d41d8cd98f00b204e9800998ecf8427e
# test_example imp.wav d41d8cd98f00b204e9800998ecf8427e
# test_example jitter.sp d41d8cd98f00b204e9800998ecf8427e
# test_example kona.sp d41d8cd98f00b204e9800998ecf8427e
# test_example ladspa.sp d41d8cd98f00b204e9800998ecf8427e
test_example line.sp 9e11ab522e7cdc62db5f61c2249e5278 a3bd82b3cfa5b9f6fb2ea069344de328
# test_example load.sp d41d8cd98f00b204e9800998ecf8427e
# test_example lpc.sp d41d8cd98f00b204e9800998ecf8427e
test_example lsys.sp ff472deaf32cc14aa5dfe223291fa126 c10b07aa35d509b96733851fce4c77f2
# test_example maygate.sp 89dfb1cdea0dfa48ad7ebfc6ea55be6a
# test_example metro.sp 9483ffc6ab191ea5fdfe4628f75eeb3c
# test_example mincerbuf.sp d41d8cd98f00b204e9800998ecf8427e
# test_example mode.sp a4f28db6f8904805a2ba711bd412d329
# test_example moogladder.sp d41d8cd98f00b204e9800998ecf8427e
# test_example nsmp.sp d41d8cd98f00b204e9800998ecf8427e
# test_example oneart.ini d41d8cd98f00b204e9800998ecf8427e
# test_example oneart.wav d41d8cd98f00b204e9800998ecf8427e
test_example osc.sp 9635e1eee446889a60a0f1c9c9ed1abd 5b41f28ff7233dffd3c4a85fc49d09b4
# test_example padsynth.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pan.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pareq.sp d41d8cd98f00b204e9800998ecf8427e
# test_example paulstretch.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pdhalf.sp d41d8cd98f00b204e9800998ecf8427e
# test_example phaser.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pluck.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pluck_simple.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pluck_stereo.sp d41d8cd98f00b204e9800998ecf8427e
# test_example port.sp d41d8cd98f00b204e9800998ecf8427e
test_example portamento.sp 60e45ec9c26151c2bedde4a70fac9f92 52b09c6ad1f07139d5cd73eb8c467308
# test_example posc3.sp d41d8cd98f00b204e9800998ecf8427e
# test_example print.sp cf10c3426d515f229c8b656ca3594583
# test_example prop.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pshift.sp d41d8cd98f00b204e9800998ecf8427e
# test_example ptrack.sp d41d8cd98f00b204e9800998ecf8427e
# test_example randh.sp 22b9e433b644127dc87bca480c48532d
# test_example randi.sp 4d273adc67b2b19864e44a5311cfadac
# test_example reverse.sp d41d8cd98f00b204e9800998ecf8427e
test_example revsc.sp 8598039f672f73c05ec8aad9a8cf83ac 9b4b92f3991b6fb0d81f65a09b1dc919
# test_example rms.sp d41d8cd98f00b204e9800998ecf8427e
# test_example rpt.sp d41d8cd98f00b204e9800998ecf8427e
# test_example samphold.sp ea0dc29144017e00f91e9d8dccddc2dd
test_example seq.sp a4cee91f557d9a88dc131ad859fd9812 83e9dca2c3379afb12140776484ad99b
# test_example slicer.sp d41d8cd98f00b204e9800998ecf8427e
# test_example slist.sp d41d8cd98f00b204e9800998ecf8427e
# test_example smoothdelay.sp d41d8cd98f00b204e9800998ecf8427e
# test_example sndwarp.sp d41d8cd98f00b204e9800998ecf8427e
# test_example sporth_poly.sp d41d8cd98f00b204e9800998ecf8427e
# test_example streson.sp d41d8cd98f00b204e9800998ecf8427e
# test_example t.db 444ec79bcbdc0f22e9b5e652d61b90af
# test_example tabread.sp d41d8cd98f00b204e9800998ecf8427e
# test_example talkbox.sp d41d8cd98f00b204e9800998ecf8427e
test_example tdiv.sp b54ca800f442e4edc7b9497d3b848780 93cedd96f9419bff27fdedd3ae1d11d9
test_example tenv.sp a51b5caad65a3d89fb550fc6bc1f080d e30e167269c5ca999b7e6f3b23074b45
test_example tenv2.sp 127c4f41acc396276a7f969e48b98b9b f29e83d3960a279bc76b72ade3e95040
# test_example timer.sp 3790ca7e1826f12bcc8ba31449827d4d
test_example tog.sp 807d37fd975ae317a344017b8b44430b 770bf8fc0fa1cf480a46c9202a66a4d9
# test_example tone.sp d41d8cd98f00b204e9800998ecf8427e
# test_example tphasor.sp d41d8cd98f00b204e9800998ecf8427e
# test_example trand.sp 5c3fdc35dbbf28e9cf86a6abf8ff3002
test_example tri.sp 1edcc56fbeaaa93b9fef9b7e802c902b adbda7378dfe4b697a524c4f3dd420bd
test_example tseq.sp 1232f7474bd64ccdb1a3c2647bba2076 b21bbc779ef816347f6e960a49c3284a
# test_example variables.sp e8263eec62ec215283c74cfa0ca85cfa
# test_example vdelay.sp d41d8cd98f00b204e9800998ecf8427e
# test_example waveset.sp d41d8cd98f00b204e9800998ecf8427e
# test_example zitarev.sp d41d8cd98f00b204e9800998ecf8427e
# test_example zrev.sp e4157471856c2499ba5ddf5eaa65fd4c

# A patch that fails to parse is torn down with its ugens uninitialised. Fresh
# memory is filled with junk (macOS and glibc) so stale pointers crash.
test_teardown() {
    echo "$1" | MallocScribble=1 MALLOC_PERTURB_=170 \
        $SPORTH -b raw -d 1 > /dev/null 2>&1

    if [ $? -ge 128 ]; then
        echo "teardown of '$1' FAILED"
        failures=$((failures + 1))
        teardown_failures=$((teardown_failures + 1))
    fi
}

teardown_failures=0

# every ugen with no arguments; the unknown name stops those that need none
for ugen in $(sed -n 's/^SPORTH_UGEN("\([^"]*\)".*/\1/p' projects/sporth/h/ugens.h); do
    test_teardown "$ugen nosuchugen"
done

# valid ugens followed by an error
test_teardown "1 0.5 0.1 delay nosuchugen"
test_teardown "1 metro 3 'a|a:ab|b:a' lsys nosuchugen"
test_teardown "1 1 0.9 10000 revsc nosuchugen"
test_teardown "1 jcrev nosuchugen"
test_teardown "440 0.5 saw nosuchugen"

# FFT sizes the table generators reject
test_teardown "'a' '0 1' gen_vals 'p' 1023 440 40 'a' gen_padsynth"
test_teardown "'a' '1' gen_vals 'a' 'b' scrambler"
test_teardown "'a' '1' gen_vals 'b' 'a' scrambler"

if [ $teardown_failures == 0 ]; then echo "teardown PASSED"; fi

# scrubby <window size>: checksum of a short render
scrubby_md5() {
    echo "'t' 4096 gen_sine tick 0 0.09 0.1 line 1 1 $1 't' scrubby" |
        $SPORTH -b raw -d 4000 | $MD5
}

# window sizes round down to a power of two, and are at least 8
if [ "$(scrubby_md5 1)" == "$(scrubby_md5 8)" ] &&
    [ "$(scrubby_md5 1000)" == "$(scrubby_md5 512)" ] &&
    [ "$(scrubby_md5 512)" != "$(scrubby_md5 8)" ]; then
    echo "scrubby PASSED"
else
    echo "scrubby FAILED"
    failures=$((failures + 1))
fi

if [ "$failures" -gt 0 ]; then
    echo "$failures test(s) FAILED"
    exit 1
fi
