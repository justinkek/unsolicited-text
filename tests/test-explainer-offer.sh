#!/usr/bin/env bash

. "$(dirname "$0")/built.sh"

LOADER="$BUILT_HOOKS/load-rules.sh"
SKILLS="$(dirname "$BUILT_HOOKS")/skills"

pass=0
fail=0

assert() {
  local label="$1" outcome="$2" detail="$3"
  if [ "$outcome" = "0" ]; then
    printf "  PASS  %s\n" "$label"
    pass=$((pass + 1))
  else
    printf "  FAIL  %s - %s\n" "$label" "$detail"
    fail=$((fail + 1))
  fi
}

payload='{"hook_event_name":"SessionStart","session_id":"test-offer","source":"startup"}'
unset UNSOLICITED_TEXT_HTML_EXPLAINER
default="$(printf '%s' "$payload" | env UNSOLICITED_TEXT_PLAIN=1 bash "$LOADER" 2>/dev/null)"
off="$(printf '%s' "$payload" | env UNSOLICITED_TEXT_PLAIN=1 UNSOLICITED_TEXT_HTML_EXPLAINER=off bash "$LOADER" 2>/dev/null)"

printf "Test group: the offer follows the html explainer switch\n"

printf '%s' "$default" | grep --quiet --fixed-strings 'a text diagram (Recommended) or an html page'
assert "unset, the rules offer a text diagram or an html page" "$?" "no offer in the printed rules"

printf '%s' "$default" | grep --quiet --fixed-strings '`explain` skill'
assert "unset, the offer names the explain skill" "$?" "the skill is not named"

printf '%s' "$off" | grep --quiet --fixed-strings 'an html page'
[ "$?" = "1" ]
assert "off, the rules do not mention an html page" "$?" "the offer is still printed"

printf '%s' "$off" | grep --quiet --fixed-strings 'explain it with a text diagram.'
assert "off, the rules keep the text diagram line" "$?" "the text diagram line is missing"

for value in default off; do
  if [ "$value" = default ]; then text="$default"; else text="$off"; fi
  printf '%s' "$text" | grep --quiet --fixed-strings 'Name every thing by its real name'
  assert "$value: the real names rule is printed" "$?" "the rule is missing"
  printf '%s' "$text" | grep --quiet --fixed-strings '{html-explainer'
  [ "$?" = "1" ]
  assert "$value: no switch tag is left in the printed rules" "$?" "a tag was printed"
done

printf "\nTest group: the skill ships\n"

for file in SKILL.md template.html; do
  [ -f "$SKILLS/explain/$file" ]
  assert "the build carries skills/explain/$file" "$?" "missing from $SKILLS"
done

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
