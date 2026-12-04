#!/usr/bin/env bash
set -euo pipefail

script="${SNAP_SCRIPT:?}"
harness="${SNAP_HARNESS:?}"
case_id="${1:?}"

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

mkdir -p "$work_dir/bin"

{
	printf '#!%s\n' "$(command -v bash)"
	cat <<'STUB'
set -euo pipefail

state_file="${SNAP_STATE:?}"
log_file="${SNAP_LOG:?}"
read -r state_x state_y state_w state_h <"$state_file"

parse_value() {
  case "$2" in
    -*) printf '%s' "$(($1 - ${2#-}))" ;;
    +*) printf '%s' "$(($1 + ${2#+}))" ;;
    *) printf '%s' "$2" ;;
  esac
}

if [ "$1" = "dispatch" ]; then
  printf '%s\n' "$2" >>"$log_file"
  payload="${2//,/ }"
  # shellcheck disable=SC2086
  set -- $payload
  case "$1" in
    movewin)
      state_x="$(parse_value "$state_x" "$2")"
      state_y="$(parse_value "$state_y" "$3")"
      ;;
    resizewin)
      state_w="$(parse_value "$state_w" "$2")"
      state_h="$(parse_value "$state_h" "$3")"
      ;;
  esac
  printf '%s %s %s %s\n' "$state_x" "$state_y" "$state_w" "$state_h" >"$state_file"
  exit 0
fi

case "$1 $2" in
  "get cursorpos")
    printf '{"x":%s,"y":%s,"monitor":"DP-1"}\n' "$SNAP_CURSOR_X" "$SNAP_CURSOR_Y"
    ;;
  "get monitor"*)
    printf '{"x":%s,"y":%s,"width":%s,"height":%s}\n' \
      "$SNAP_MONITOR_X" "$SNAP_MONITOR_Y" \
      "${SNAP_MONITOR_WIDTH:-1920}" "${SNAP_MONITOR_HEIGHT:-1080}"
    ;;
  "get focusing-client")
    printf '{"is_floating":%s}\n' "${SNAP_IS_FLOATING:-true}"
    ;;
esac
STUB
} >"$work_dir/bin/mmsg"
chmod +x "$work_dir/bin/mmsg"

run_snap() {
	local name="$1"
	local monitor_x="$2"
	local monitor_y="$3"
	local cursor_x="$4"
	local cursor_y="$5"

	export SNAP_STATE="$work_dir/$name.state"
	export SNAP_LOG="$work_dir/$name.log"
	export SNAP_MONITOR_X="$monitor_x"
	export SNAP_MONITOR_Y="$monitor_y"
	export SNAP_CURSOR_X="$cursor_x"
	export SNAP_CURSOR_Y="$cursor_y"

	printf '500 500 800 600\n' >"$SNAP_STATE"
	: >"$SNAP_LOG"
	OJUNY_SNAP_CONFIG="$work_dir/missing.conf" PATH="$work_dir/bin:$PATH" bash "$script"
}

assert_log() {
	local name="$1"
	local expected="$2"
	printf '%s\n' "$expected" >"$work_dir/$name.expected"
	diff -u "$work_dir/$name.expected" "$SNAP_LOG"
}

# INVENTORY: flake.7.1
flake_7_1() {
	local output
	output="$(bash "$harness" "$script")"
	test "$(printf '%s\n' "$output" | tail -n 1)" = "ok"
}

# INVENTORY: snap.2.3
snap_2_3() {
	run_snap snap-2-3 -1920 -1080 -1900 -1060
	assert_log snap-2-3 'movewin,0,0
movewin,-1917,-1035
resizewin,955,513'
}

# INVENTORY: snap.4.1
snap_4_1() {
	run_snap snap-4-1 0 0 100 100
	sed -n '1p' "$SNAP_LOG" | grep -qx 'movewin,3,45'
}

# INVENTORY: snap.4.2
snap_4_2() {
	run_snap snap-4-2 0 0 100 100
	grep -qx 'resizewin,955,513' "$SNAP_LOG"
}

# INVENTORY: snap.4.5
snap_4_5() {
	run_snap snap-4-5 0 0 100 100
	grep -qx 'resizewin,955,513' "$SNAP_LOG"
	! grep -q 'resizewin,1914' "$SNAP_LOG"
}

# INVENTORY: snap.6.1
snap_6_1() {
	run_snap snap-6-1 -1920 -1080 -1900 -1060
	assert_log snap-6-1 'movewin,0,0
movewin,-1917,-1035
resizewin,955,513'
}

# INVENTORY: snap.6.2
snap_6_2() {
	run_snap snap-6-2 0 0 100 100
	sed -n '1p' "$SNAP_LOG" | grep -qx 'movewin,3,45'
	! grep -qx 'movewin,0,0' "$SNAP_LOG"
}

# INVENTORY: snap.6.3
snap_6_3() {
	run_snap snap-6-3 -1920 -1080 -1900 -1060
	test "$(grep -c '^movewin,0,0$' "$SNAP_LOG")" -eq 1
}

# INVENTORY: snap.8.1
snap_8_1() {
	local output
	output="$(bash "$harness" "$script")"
	printf '%s\n' "$output" | grep -qx 'ok'
}

# INVENTORY: snap.8.2
snap_8_2() {
	local mutated="$work_dir/harness-geometry.sh"
	local output status

	sed 's/"3 45 955 513"/"3 45 955 514"/' "$harness" >"$mutated"
	set +e
	output="$(bash "$mutated" "$script" 2>&1)"
	status=$?
	set -e
	test "$status" -ne 0
	printf '%s\n' "$output" | grep -q 'positive_both: final geometry'
}

case "$case_id" in
flake.7.1) flake_7_1 ;;
snap.2.3) snap_2_3 ;;
snap.4.1) snap_4_1 ;;
snap.4.2) snap_4_2 ;;
snap.4.5) snap_4_5 ;;
snap.6.1) snap_6_1 ;;
snap.6.2) snap_6_2 ;;
snap.6.3) snap_6_3 ;;
snap.8.1) snap_8_1 ;;
snap.8.2) snap_8_2 ;;
*)
	printf 'unknown case: %s\n' "$case_id" >&2
	exit 1
	;;
esac
