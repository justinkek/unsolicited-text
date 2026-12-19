#!/usr/bin/env bash

REPOSITORY="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE="$REPOSITORY/skills/explain/template.html"
STEPS="$REPOSITORY/skills/explain/SKILL.md"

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

none() { ! grep --quiet --extended-regexp --ignore-case "$1" "$2"; }

printf "Test group: the page needs nothing but itself\n"

none '<script' "$TEMPLATE"
assert "the template holds no script" "$?" "found <script"

none '(src|href)="[a-z]+:|(src|href)="//' "$TEMPLATE"
assert "the template links to no other address" "$?" "found a src or href to an address"

none '@import|url\([^#]' "$TEMPLATE"
assert "the template fetches no stylesheet, font or image" "$?" "found @import or url( to another file"

none ' on[a-z]+=' "$TEMPLATE"
assert "the template has no event handler attribute" "$?" "found an on... attribute"

printf "\nTest group: the tabs and the keys\n"

tabs="$(grep --count 'class="tab" type="radio"' "$TEMPLATE")"
panels="$(grep --count 'class="panel"' "$TEMPLATE")"
[ "$tabs" -ge 2 ] && [ "$tabs" = "$panels" ]
assert "one panel for each tab radio ($tabs, $panels)" "$?" "tabs and panels differ"

grep --quiet 'id="tab-1" checked' "$TEMPLATE"
assert "the first tab is the one checked" "$?" "tab-1 is not checked"

[ "$(grep --count 'id="tab-[0-9]*" checked' "$TEMPLATE")" = "1" ]
assert "only one tab is checked" "$?" "more than one checked"

diagrams="$(grep --count '<figure class="diagram">' "$TEMPLATE")"
keys="$(grep --count 'class="key"' "$TEMPLATE")"
[ "$diagrams" -ge 1 ] && [ "$diagrams" = "$keys" ]
assert "every diagram has a key ($diagrams diagrams, $keys keys)" "$?" "counts differ"

printf "\nTest group: the steps name what the page must hold\n"

for word in 'overview' 'key' 'real name' 'one file' 'no script' 'template.html'; do
  grep --quiet --ignore-case --fixed-strings "$word" "$STEPS"
  assert "SKILL.md names: $word" "$?" "not found"
done

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
