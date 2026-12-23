#!/usr/bin/env bats

setup() {
  source "$BATS_TEST_DIRNAME/../status.sh"
  _program_status() { echo "$1:$2" >>"$BATS_TEST_TMPDIR/reports"; }
}

@test "with-status preserves arguments and stdout; only the command name is reported" {
  run with-status /usr/bin/printf '%s' 'two words'
  [ "$status" -eq 0 ]
  [ "$output" = "two words" ]
  [ "$(<"$BATS_TEST_TMPDIR/reports")" = $'printf:working\nprintf:done' ]
}

@test "with-status preserves failure status" {
  run with-status bash -c 'exit 42'
  [ "$status" -eq 42 ]
  [ "$(<"$BATS_TEST_TMPDIR/reports")" = $'bash:working\nbash:error' ]
}

@test "with-status treats cancellation as idle" {
  run with-status bash -c 'exit 130'
  [ "$status" -eq 130 ]
  [ "$(<"$BATS_TEST_TMPDIR/reports")" = $'bash:working\nbash:idle' ]
}

@test "TERM inside a wrapped function never reports its argument" {
  upgrade() { kill -TERM "$BASHPID"; }
  run _with_status brew upgrade private-formula
  [ "$status" -eq 143 ]
  [ "$(<"$BATS_TEST_TMPDIR/reports")" = $'brew:working\nbrew:idle' ]
}

@test "a child that handles Ctrl-C keeps its exit status" {
  run with-status bash -c 'kill -INT "$PPID"; exit 7'
  [ "$status" -eq 7 ]
  [ "$(<"$BATS_TEST_TMPDIR/reports")" = $'bash:working\nbash:error' ]
}
