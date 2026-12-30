#!/bin/sh
# Claude Code status line: model · effort · context used · plan limits.
# Claude pipes session JSON on stdin; whatever we print is shown at the bottom.
# rate_limits (5h / 7d windows) only exist on Pro/Max after the first API reply;
# per-model limits (Opus/Fable) are not exposed here, only in /usage.
jq -r '
  def pct: if . == null then "–" else (. | floor | tostring) + "%" end;
  # color a usage percentage: plain <50, yellow <80, red otherwise
  def warn: if . == null then "–"
            elif . >= 80 then "\u001b[31m" + pct + "\u001b[0m"
            elif . >= 50 then "\u001b[33m" + pct + "\u001b[0m"
            else pct end;
  [ .model.display_name,
    (.effort.level // empty),
    "ctx " + (.context_window.used_percentage | pct),
    (.rate_limits.five_hour.used_percentage | select(. != null) | "5h " + warn),
    (.rate_limits.seven_day.used_percentage | select(. != null) | "7d " + warn)
  ] | join("  ·  ")
'
