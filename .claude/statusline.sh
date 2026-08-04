#!/usr/bin/env bash
python3 -c '
import json
import sys

try:
    data = json.load(sys.stdin)
except Exception:
    print("Claude Code")
    sys.exit(0)

def get(d, *keys):
    for k in keys:
        if not isinstance(d, dict) or k not in d:
            return None
        d = d[k]
    return d

model = get(data, "model", "display_name") or "Claude"

ctx = get(data, "context_window", "used_percentage")
ctx_str = f"ctx {round(ctx)}%" if isinstance(ctx, (int, float)) else "ctx n/a"

five_h = get(data, "rate_limits", "five_hour", "used_percentage")
five_h_str = f"5h {round(five_h)}%" if isinstance(five_h, (int, float)) else "5h n/a"

seven_d = get(data, "rate_limits", "seven_day", "used_percentage")
seven_d_str = f"7d {round(seven_d)}%" if isinstance(seven_d, (int, float)) else "7d n/a"

print(f"{model} · {ctx_str} · {five_h_str} · {seven_d_str}")
'
