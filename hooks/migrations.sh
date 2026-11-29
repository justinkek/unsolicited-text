#!/usr/bin/env bash

# What earlier versions left behind. Sourced by the SDK's apply_migrations,
# once per version, before anything reads state.

# 0.1.2 kept its notes under the state directory of the day.
superseded="$HOME/.local/state/unsolicited-text"
if [ -d "$superseded" ]; then
  rm -f "$superseded/notes"/*.stop-notes
  rmdir "$superseded/notes" 2>/dev/null
  rmdir "$superseded" 2>/dev/null
fi

# Before 0.6.8 the settings were `KEY = value` lines in a file called settings,
# and the two migrations below rewrite that file before it is converted.
lines="$PLUGIN_HOME/settings"

# 0.1.4 called the settings file config.
superseded="$PLUGIN_HOME/config"
if [ -f "$superseded" ] && [ ! -f "$lines" ] && [ ! -f "$PLUGIN_SETTINGS" ]; then
  mv "$superseded" "$lines"
fi

# 0.1.38 counted the update check in seconds rather than days.
if [ -f "$lines" ]; then
  seconds="$(sed -n 's/^[[:space:]]*UNSOLICITED_TEXT_UPDATE_CHECK_INTERVAL[[:space:]]*=[[:space:]]*//p' "$lines" \
    | sed 's/[[:space:]]*$//' | tail -n 1)"
  case "$seconds" in
    '' | *[!0-9]*) ;;
    *)
      days="$(( (seconds + 86399) / 86400 ))"
      [ "$days" -lt 1 ] && days=1
      sed "s/^[[:space:]]*UNSOLICITED_TEXT_UPDATE_CHECK_INTERVAL[[:space:]]*=.*/UNSOLICITED_TEXT_UPDATE_CHECK_DAYS = $days/" \
        "$lines" > "$lines.renamed" \
        && mv "$lines.renamed" "$lines"
      ;;
  esac
fi

# 0.6.8 keeps the settings in settings.json, and the old file as settings.old.
settings_converted

unset lines superseded seconds days
