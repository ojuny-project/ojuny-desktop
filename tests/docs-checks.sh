#!/usr/bin/env bash
set -euo pipefail

gen_py="${GEN_PY:?}"
gen_nix="${GEN_NIX:?}"
options_md="${OPTIONS_MD:?}"
docs_yml="${DOCS_YML:?}"
case_id="${1:?}"

work_root="$(mktemp -d)"
trap 'rm -rf "$work_root"' EXIT

one_record='[{"path":"desktop.ojuny.enable","type":"boolean","default":"false","description":"Enable Ojuny Desktop."}]'
four_records='[{"path":"desktop.ojuny.enable","type":"boolean","default":"false","description":"Enable."},{"path":"desktop.ojuny.dux.enable","type":"boolean","default":"true","description":"Enable dux."},{"path":"desktop.ojuny.dux.settings","type":"attribute set","default":"{ }","description":"Settings."},{"path":"desktop.ojuny.mango.snap.range","type":"integer","default":"150","description":"Range."}]'

make_repo() {
	local dir="$1"
	mkdir -p "$dir/scripts" "$dir/bin"
	cp "$gen_py" "$dir/scripts/gen-options.py"
	cp "$gen_nix" "$dir/scripts/gen-options.nix"
	cp "$options_md" "$dir/options.generated.md"
	chmod u+w "$dir/options.generated.md"
}

stub_nix() {
	local dir="$1"
	local json="$2"
	{
		printf '#!%s\n' "$(command -v bash)"
		cat <<EOF
printf '%s\n' '$json'
EOF
	} >"$dir/bin/nix"
	chmod +x "$dir/bin/nix"
}

run_generator() {
	local dir="$1"
	(cd "$dir" && PATH="$dir/bin:$PATH" python3 scripts/gen-options.py >/dev/null)
}

stale_step() {
	yq -r '.jobs.options.steps[] | select(.name == "Fail when the checked-in reference is stale") | .run' "$docs_yml"
}

placeholder_step() {
	yq -r '.jobs.docs.steps[] | select(.name == "Fail on placeholder strings") | .run' "$docs_yml"
}

make_placeholder_workspace() {
	local dir="$1"
	mkdir -p "$dir/docs" "$dir/notes"
	printf 'your-org github:you/ TODO TBD coming soon see defaults/schema\n' >"$dir/README.md"
	printf 'TODO in docs\n' >"$dir/docs/guide.md"
	printf 'TODO in notes\n' >"$dir/notes/keep.md"
}

# INVENTORY: scripts.2.1
scripts_2_1() {
	local dir="$work_root/scripts-2-1"
	make_repo "$dir"
	stub_nix "$dir" "$one_record"
	run_generator "$dir"
	test -f "$dir/options.generated.md"
}

# INVENTORY: scripts.2.6
scripts_2_6() {
	local dir="$work_root/scripts-2-6"
	make_repo "$dir"
	stub_nix "$dir" "$one_record"
	run_generator "$dir"
	grep -q 'python3 scripts/gen-options.py' "$dir/options.generated.md"
	grep -q 'CI fails when this file is stale' "$dir/options.generated.md"
}

# INVENTORY: scripts.2.7
scripts_2_7() {
	local dir="$work_root/scripts-2-7"
	make_repo "$dir"
	stub_nix "$dir" "$four_records"
	run_generator "$dir"
	grep -q '^4 public options under' "$dir/options.generated.md"
}

# INVENTORY: ci.1.2
ci_1_2() {
	local dir="$work_root/ci-1-2"
	local step output status
	mkdir -p "$dir"
	step="$(stale_step)"
	(
		cd "$dir"
		git init -q
		printf 'checked in\n' >options.generated.md
		git add options.generated.md
		git -c user.email=check@example.invalid -c user.name=check commit -qm base
		printf 'modified\n' >options.generated.md
		set +e
		output="$(bash -c "$step" 2>&1)"
		status=$?
		set -e
		test "$status" -eq 1
		printf '%s\n' "$output" | grep -q 'options.generated.md is stale'
	)
}

# INVENTORY: ci.1.3
ci_1_3() {
	local dir="$work_root/ci-1-3"
	local step status
	mkdir -p "$dir"
	step="$(stale_step)"
	(
		cd "$dir"
		git init -q
		printf 'checked in\n' >options.generated.md
		git add options.generated.md
		git -c user.email=check@example.invalid -c user.name=check commit -qm base
		set +e
		bash -c "$step"
		status=$?
		set -e
		test "$status" -eq 0
		git diff --quiet -- options.generated.md
	)
}

# INVENTORY: ci.2.2
ci_2_2() {
	local args
	args="$(yq -r '.jobs.docs.steps[] | select(.name == "Check links") | .with.args' "$docs_yml")"
	printf '%s\n' "$args" | grep -q -- '--offline'
	printf '%s\n' "$args" | grep -q 'README.md'
}

# INVENTORY: ci.3.1
ci_3_1() {
	local dir="$work_root/ci-3-1"
	local log="$work_root/ci-3-1-rg.log"
	local step
	make_placeholder_workspace "$dir"
	mkdir -p "$dir/bin"
	{
		printf '#!%s\n' "$(command -v bash)"
		cat <<'STUB'
printf '%s\n' "$*" >>"$RG_LOG"
STUB
	} >"$dir/bin/rg"
	chmod +x "$dir/bin/rg"
	: >"$log"
	step="$(placeholder_step)"
	(cd "$dir" && PATH="$dir/bin:$PATH" RG_LOG="$log" bash -c "$step")
	grep -q 'README.md' "$log"
	grep -q 'docs' "$log"
}

# INVENTORY: ci.3.2
ci_3_2() {
	local dir="$work_root/ci-3-2"
	local step output status
	make_placeholder_workspace "$dir"
	step="$(placeholder_step)"
	set +e
	output="$(cd "$dir" && bash -c "$step" 2>&1)"
	status=$?
	set -e
	test "$status" -eq 1
	printf '%s\n' "$output" | grep -q 'your-org'
	printf '%s\n' "$output" | grep -q 'github:you/'
	printf '%s\n' "$output" | grep -q 'TODO'
	! printf '%s\n' "$output" | grep -q 'notes/keep.md'
}

# INVENTORY: ci.3.3
ci_3_3() {
	local dir="$work_root/ci-3-3"
	local bin="$work_root/ci-3-3-bin"
	local shell step output status
	make_placeholder_workspace "$dir"
	mkdir -p "$bin"
	ln -s "$(command -v grep)" "$bin/grep"
	shell="$(command -v bash)"
	step="$(placeholder_step)"
	set +e
	output="$(cd "$dir" && PATH="$bin" "$shell" -c "$step" 2>&1)"
	status=$?
	set -e
	test "$status" -eq 1
	printf '%s\n' "$output" | grep -q 'README.md'
	printf '%s\n' "$output" | grep -q 'docs/guide.md'
	! printf '%s\n' "$output" | grep -q 'notes/keep.md'
}

# INVENTORY: docs.16.1
docs_16_1() {
	grep -q 'Generated file. Do not edit by hand.' "$options_md"
}

# INVENTORY: docs.16.2
docs_16_2() {
	grep -q 'python3 scripts/gen-options.py' "$options_md"
	grep -q 'CI fails when this file is stale' "$options_md"
}

# INVENTORY: docs.16.3
docs_16_3() {
	local count actual
	count="$(sed -n 's/^\([0-9]\+\) public options under.*/\1/p' "$options_md")"
	actual="$(grep -c '^- `desktop\.ojuny\.' "$options_md")"
	test -n "$count"
	test "$count" = "$actual"
}

case "$case_id" in
scripts.2.1) scripts_2_1 ;;
scripts.2.6) scripts_2_6 ;;
scripts.2.7) scripts_2_7 ;;
ci.1.2) ci_1_2 ;;
ci.1.3) ci_1_3 ;;
ci.2.2) ci_2_2 ;;
ci.3.1) ci_3_1 ;;
ci.3.2) ci_3_2 ;;
ci.3.3) ci_3_3 ;;
docs.16.1) docs_16_1 ;;
docs.16.2) docs_16_2 ;;
docs.16.3) docs_16_3 ;;
*)
	printf 'unknown case: %s\n' "$case_id" >&2
	exit 1
	;;
esac
