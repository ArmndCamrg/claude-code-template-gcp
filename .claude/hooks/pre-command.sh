#!/usr/bin/env bash
# pre-command.sh — PreToolUse guard (defense-in-depth, NOT the sole control).
# Blocks terraform apply/destroy always, and Cloud Run deploys/mutations whose
# target project is listed in .claude/prod-projects.txt (exact match).
# Fail-closed deny rules in settings.json back up the plain terraform forms.
# Determined shell quoting can evade text matching by design.

DENYLIST=".claude/prod-projects.txt"
input="$(cat)"
cmd="$(printf '%s' "$input" | python3 -c 'import sys,json
try:
    print(json.load(sys.stdin).get("tool_input",{}).get("command",""))
except Exception:
    pass' 2>/dev/null)"
[ -z "$cmd" ] && cmd="$input"

# terraform apply/destroy — always blocked (tolerate -chdir=DIR)
if printf '%s' "$cmd" | grep -Eiq 'terraform([[:space:]]+-chdir=[^[:space:]]+)?[[:space:]]+(apply|destroy)'; then
  echo "BLOQUEADO: terraform apply/destroy no se ejecuta desde Claude Code." >&2
  exit 2
fi

# Cloud Run deploy / services update|replace — block if target project is prod
if printf '%s' "$cmd" | grep -Eiq 'gcloud[[:space:]]+(alpha[[:space:]]+|beta[[:space:]]+)?run[[:space:]]+(deploy|services[[:space:]]+(update|replace))'; then
  proj="$(printf '%s' "$cmd" | grep -Eio -- '--project[= ][^[:space:]]+' | head -1 | sed -E 's/--project[= ]//')"
  [ -z "$proj" ] && proj="$(gcloud config get-value project 2>/dev/null)"
  [ "$proj" = "(unset)" ] && proj=""
  if [ ! -s "$DENYLIST" ] || ! grep -qvE '^[[:space:]]*(#|$)' "$DENYLIST"; then
    echo "AVISO: prod-projects.txt sin configurar — el check de proyecto prod esta inactivo en este template. terraform sigue bloqueado." >&2
    exit 0
  fi
  if [ -z "$proj" ]; then
    echo "BLOQUEADO: no se pudo determinar el proyecto destino del deploy. Especifica --project o ejecuta con aprobacion humana." >&2
    exit 2
  fi
  if grep -Fxq "$proj" "$DENYLIST"; then
    echo "BLOQUEADO: '$proj' es un proyecto de produccion (ver $DENYLIST). Requiere aprobacion humana fuera de Claude Code." >&2
    exit 2
  fi
fi

exit 0
