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

test_example() {
    $SPORTH -b raw examples/$1 | $MD5 | grep -q $2

    if [ $? == 0 ]; then
        echo "$1 PASSED"
    else
        echo "$1 FAILED. Expected $2. Got \`$SPORTH -b raw examples/$1 | $MD5\`"
    fi
}

test_example biscale.sp d902fdb14c75724de42fb1790f0212ae
test_example blsquare.sp bac5404c8f8067e850a21bd5bd75cd24
test_example bltriangle.sp da40c30423ac484aa7c7c259fecf82bd
# test_example branch.sp ee6fcdd92cfb6539e2a323fb58804523
# test_example buthp.sp 2e27fa59191775bd1c212fdd1df03f77
# test_example butlp.sp 34480c097eea3b61b296fe4bd97d6efb
# test_example comb.sp d41d8cd98f00b204e9800998ecf8427e
test_example count.sp 01413f27c03e9775950ee1c0ce698a34
test_example crossfade.sp 264f8bd479c2f0cffd4fef75660034db
test_example dialtone.sp 18c09f8c3527efe8dc3937b105881ebb
test_example dmetro.sp d901386900672985334cae3a3c64d9f8
test_example dtrig.sp aa2c07a87613e1722d76f1884d8820e7
test_example expon.sp 4946ba5a108b90d2097a543d5d3f7973
# test_example f.sp d41d8cd98f00b204e9800998ecf8427e
# test_example filelist.txt d41d8cd98f00b204e9800998ecf8427e
test_example fm.sp 592e0ff0f180c56962ca854a0b79575d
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
test_example line.sp 9e11ab522e7cdc62db5f61c2249e5278
# test_example load.sp d41d8cd98f00b204e9800998ecf8427e
# test_example lpc.sp d41d8cd98f00b204e9800998ecf8427e
test_example lsys.sp ff472deaf32cc14aa5dfe223291fa126
# test_example maygate.sp 89dfb1cdea0dfa48ad7ebfc6ea55be6a
# test_example metro.sp 9483ffc6ab191ea5fdfe4628f75eeb3c
# test_example mincerbuf.sp d41d8cd98f00b204e9800998ecf8427e
# test_example mode.sp a4f28db6f8904805a2ba711bd412d329
# test_example moogladder.sp d41d8cd98f00b204e9800998ecf8427e
# test_example nsmp.sp d41d8cd98f00b204e9800998ecf8427e
# test_example oneart.ini d41d8cd98f00b204e9800998ecf8427e
# test_example oneart.wav d41d8cd98f00b204e9800998ecf8427e
test_example osc.sp 9635e1eee446889a60a0f1c9c9ed1abd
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
test_example portamento.sp 60e45ec9c26151c2bedde4a70fac9f92
# test_example posc3.sp d41d8cd98f00b204e9800998ecf8427e
# test_example print.sp cf10c3426d515f229c8b656ca3594583
# test_example prop.sp d41d8cd98f00b204e9800998ecf8427e
# test_example pshift.sp d41d8cd98f00b204e9800998ecf8427e
# test_example ptrack.sp d41d8cd98f00b204e9800998ecf8427e
# test_example randh.sp 22b9e433b644127dc87bca480c48532d
# test_example randi.sp 4d273adc67b2b19864e44a5311cfadac
# test_example reverse.sp d41d8cd98f00b204e9800998ecf8427e
test_example revsc.sp 8598039f672f73c05ec8aad9a8cf83ac
# test_example rms.sp d41d8cd98f00b204e9800998ecf8427e
# test_example rpt.sp d41d8cd98f00b204e9800998ecf8427e
# test_example samphold.sp ea0dc29144017e00f91e9d8dccddc2dd
test_example seq.sp a4cee91f557d9a88dc131ad859fd9812
# test_example slicer.sp d41d8cd98f00b204e9800998ecf8427e
# test_example slist.sp d41d8cd98f00b204e9800998ecf8427e
# test_example smoothdelay.sp d41d8cd98f00b204e9800998ecf8427e
# test_example sndwarp.sp d41d8cd98f00b204e9800998ecf8427e
# test_example sporth_poly.sp d41d8cd98f00b204e9800998ecf8427e
# test_example streson.sp d41d8cd98f00b204e9800998ecf8427e
# test_example t.db 444ec79bcbdc0f22e9b5e652d61b90af
# test_example tabread.sp d41d8cd98f00b204e9800998ecf8427e
# test_example talkbox.sp d41d8cd98f00b204e9800998ecf8427e
test_example tdiv.sp b54ca800f442e4edc7b9497d3b848780
test_example tenv.sp a51b5caad65a3d89fb550fc6bc1f080d
test_example tenv2.sp 127c4f41acc396276a7f969e48b98b9b
# test_example timer.sp 3790ca7e1826f12bcc8ba31449827d4d
test_example tog.sp 807d37fd975ae317a344017b8b44430b
# test_example tone.sp d41d8cd98f00b204e9800998ecf8427e
# test_example tphasor.sp d41d8cd98f00b204e9800998ecf8427e
# test_example trand.sp 5c3fdc35dbbf28e9cf86a6abf8ff3002
test_example tri.sp 1edcc56fbeaaa93b9fef9b7e802c902b
test_example tseq.sp 1232f7474bd64ccdb1a3c2647bba2076
# test_example variables.sp e8263eec62ec215283c74cfa0ca85cfa
# test_example vdelay.sp d41d8cd98f00b204e9800998ecf8427e
# test_example waveset.sp d41d8cd98f00b204e9800998ecf8427e
# test_example zitarev.sp d41d8cd98f00b204e9800998ecf8427e
# test_example zrev.sp e4157471856c2499ba5ddf5eaa65fd4c
