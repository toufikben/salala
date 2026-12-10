#!/usr/bin/env bash
# Promo capture: drive the real app on the CI emulator and photograph each
# function the promo clips narrate. Runs ONLY on the GitHub runner (the
# workflow uploads the result to the promo-latest release); a developer
# machine never renders anything.
#
# Every tap coordinate comes from the live uiautomator dump (find_text.py) —
# coordinates typed from a screenshot would drift with every layout change
# and film the wrong thing confidently.

set +e
mkdir -p promo-shots

adb wait-for-device
for _ in $(seq 1 60); do
  [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ] && break
  sleep 2
done

dump() {
  adb shell uiautomator dump /sdcard/promo-ui.xml >/dev/null 2>&1
  adb pull /sdcard/promo-ui.xml promo-shots/ui.xml >/dev/null 2>&1
  echo "dump: $(stat -c%s promo-shots/ui.xml 2>/dev/null || echo MISSING) bytes"
}

find_xy() {
  python3 qa/promo/find_text.py promo-shots/ui.xml "$1" 2>&1 || true
}

# Cold start on swiftshader takes a while: the first seconds are the white
# splash, and taps fired then (plus the swipes of a scrolling search) walk
# the state away. Wait until the named text is actually on screen.
wait_text() {
  local target="$1"
  # Few dumps, well spaced: a dump every few seconds for minutes froze the
  # launcher outright on swiftshader (run 48398389346's ANR dialog), which
  # then owned the screen the journey needed.
  for _ in $(seq 1 15); do
    dump
    if [ -n "$(find_xy "$target")" ]; then
      echo "on screen: $target"
      return 0
    fi
    sleep 4
  done
  echo "TIMEOUT waiting for: $target; texts: $(find_xy --list)"
  return 1
}

tap_text() {
  local target="$1"
  for _ in 1 2 3 4; do
    dump
    local xy
    xy=$(find_xy "$target")
    if [ -n "$xy" ]; then
      echo "tap [$target] at $xy"
      # shellcheck disable=SC2086
      adb shell input tap $xy
      sleep 2
      return 0
    fi
    sleep 2
  done
  echo "NOT FOUND: $target; texts: $(find_xy --list)"
  return 1
}

swipe_up() {
  adb shell input swipe 540 1700 540 900 600
  sleep 1
  # adb swipes alone did not move these lists on the CI emulator (every dump
  # kept the same top texts); PageDown keys scroll a focused list too, and
  # the two together have not failed yet.
  adb shell input keyevent 85
  sleep 1
}

tap_xy() {
  echo "tap xy $1 $2"
  adb shell input tap "$1" "$2"
  sleep 2
}

tap_text_scrolling() {
  local target="$1"
  for _ in 1 2 3 4 5 6; do
    tap_text "$target" && return 0
    swipe_up
  done
  return 1
}

tap_edit() {
  dump
  local xy
  xy=$(python3 qa/promo/find_text.py promo-shots/ui.xml "--edit $1" 2>&1 || true)
  if [ -z "$xy" ]; then
    echo "NO EDITABLE FIELD #$1"
    return 1
  fi
  echo "tap editable #$1 at $xy"
  # shellcheck disable=SC2086
  adb shell input tap $xy
  sleep 2
}

# Bottom navigation by position: the workflow pins the pixel_6 profile
# (1080x2400), so the four destinations sit at fixed quarters of the bar.
tap_nav() {
  echo "tap nav $1"
  # 2270, not 2330: at 2330 the tap lands in the system gesture strip below
  # the app's own navigation bar and does nothing (run 48398389346: the
  # litters/buyers/settings shots all came out as the herd again).
  adb shell input tap "$1" 2270
  sleep 3
}

shot() {
  adb exec-out screencap -p > "promo-shots/$1.png"
  echo "shot $1 ($(stat -c%s "promo-shots/$1.png" 2>/dev/null || echo '?') bytes)"
  sleep 1
}

back() {
  adb shell input keyevent 4
  sleep 2
}

adb shell pm clear com.toufikben.ledger
# The first launch asks for notification permission and the system dialog
# then owns the screen (run 48388275526: every tap missed behind it). Grant
# up front on this throwaway emulator — that alone keeps the dialog away.
adb shell pm grant com.toufikben.ledger android.permission.POST_NOTIFICATIONS
adb shell am start -n com.toufikben.ledger/.MainActivity
sleep 12

wait_text "One record per animal"
shot 01_onboarding
tap_text "Skip"
wait_text "Add animal"

# The animal form, filled the way a breeder fills it. Fields are tapped by
# their order in the tree (Name, then Species): their labels do not surface
# as node text reliably, but the editable nodes themselves do.
tap_text_scrolling "Add animal"
shot 02_animal_form
tap_edit 0 && adb shell input text Pup
adb shell input keyevent 111
sleep 1
tap_edit 1 && adb shell input text dog
adb shell input keyevent 111
sleep 1
swipe_up
tap_text_scrolling "Save"
sleep 2
shot 03_animal_created

# The ledger page, then its scroll. Pup is found through the herd search
# rather than by scrolling the grouped list: with the banner and chips
# above, his card starts below the fold, and scrolling under this emulator
# proved unreliable mid-journey.
tap_xy 540 300
adb shell input text Pup
sleep 2
tap_text "Pup"
shot 04_detail
adb shell input keyevent 85
sleep 1
shot 05_detail_scroll
back

# The calendar, from the herd's own toolbar. Back only once the calendar is
# actually on screen (its month arrows are the tell): a failed tap followed
# by Back would leave the app entirely and strand the rest of the journey.
if tap_text "Calendar" || adb shell input tap 891 202; then
  sleep 2
  dump
  if [ -n "$(find_xy 'Next month')" ]; then
    shot 06_calendar
    back
  else
    echo "calendar did not open; continuing from here"
  fi
fi

# The other three destinations, by their fixed quarters of the bottom bar.
tap_nav 405 && shot 07_litters
tap_nav 675 && shot 08_buyers
tap_nav 945 && shot 09_settings

# Share: QR + store link.
tap_text_scrolling "Share Companion"
shot 10_share_qr
back

# About, for the closing card.
adb shell input swipe 540 700 540 1800 300
sleep 1
tap_text_scrolling "About"
shot 11_about
back

# The money page, for the finance clip: from Settings, the kennel in numbers.
adb shell input swipe 540 700 540 1800 300
sleep 1
tap_text_scrolling "The kennel in numbers"
shot 12_stats
back

adb shell am force-stop com.toufikben.ledger
echo "capture done:"
ls -la promo-shots/
