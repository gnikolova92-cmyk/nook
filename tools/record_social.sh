#!/bin/zsh
# Records one social clip from the simulator and writes <out>/<clip>-raw.mov and <out>/<clip>-marks.txt.
#
#   tools/record_social.sh <study|drift|friends|cabin> <out-dir> [simulator-id]
#
# Build once first:  xcodebuild build-for-testing -project ios/MaplesNook.xcodeproj -scheme MaplesNook \
#                      -destination 'platform=iOS Simulator,id=<simulator-id>'
set -e
CLIP=$1
OUT=$2
SIM=${3:-941DEDD8-1220-4EAC-9F17-3FAF36802FA2}
case $CLIP in
  study) TEST=testStudyWithMe ;;
  drift) TEST=testDriftedOff ;;
  friends) TEST=testPickAFriend ;;
  cabin) TEST=testWinterCabin ;;
  *) echo "unknown clip $CLIP"; exit 1 ;;
esac
ROOT=${0:A:h:h}
mkdir -p $OUT
xcrun simctl status_bar $SIM override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
rm -f $OUT/$CLIP-raw.mov
START=$(python3 -c 'import time; print(time.time())')
xcrun simctl io $SIM recordVideo --codec h264 --force $OUT/$CLIP-raw.mov 2>/dev/null &
REC=$!
sleep 1
TEST_RUNNER_SOCIAL_CLIP=$CLIP xcodebuild test-without-building -project $ROOT/ios/MaplesNook.xcodeproj -scheme MaplesNook \
  -destination "platform=iOS Simulator,id=$SIM" -only-testing:MaplesNookUITests/SocialClipsUITests/$TEST > $OUT/$CLIP-test.log 2>&1 || true
sleep 1
kill -INT $REC
wait $REC || true
grep -o 'SOCIAL_SEG .*' $OUT/$CLIP-test.log | awk -v s=$START '{ printf "%s %.3f %.3f\n", $2, $3 - s, $4 - s }' > $OUT/$CLIP-marks.txt
grep -E "Test Case .*(passed|failed|skipped)" $OUT/$CLIP-test.log || true
cat $OUT/$CLIP-marks.txt
