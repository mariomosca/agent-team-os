#!/usr/bin/env bash
# ab_detect_agent <cwd>: agente della cartella secondo l'agent-map della cache del CLI Roster
# (~/.roster/cache/agent-map.json; AB_AGENT_MAP indica un file preciso; RS07-F4.10). Senza cache: nessun agente
# (stringa vuota), mai un errore. La vecchia riserva AGENT_MAP.json del bus è tolta dal 28/11/2026 (DC29-F8.1).
# (vince il prefisso piu' lungo, poi il fallback della mappa). Stessa regola di hooks/voice-notify/identity.mjs.
# Nato il 30/10/2026 (DC29-F5.5) per statusline.sh e mvd-nudge.sh.
ab_agent_map_file() {
  local c="${ROSTER_HOME:-$HOME/.roster}/cache/agent-map.json"
  if [ -n "${AB_AGENT_MAP:-}" ]; then printf '%s' "$AB_AGENT_MAP"
  else printf '%s' "$c"; fi
}
ab_detect_agent() {
  /usr/bin/python3 -I - "${1:-$PWD}" "$(ab_agent_map_file)" <<'PY' 2>/dev/null
import json, sys
cwd, path = sys.argv[1].rstrip("/") or "/", sys.argv[2]
try:
    m = json.load(open(path))
except Exception:
    sys.exit(0)
best, n = None, -1
for r in m.get("rules") or []:
    p = str(r.get("pattern", "")).rstrip("/")
    if not p:
        continue
    hit = cwd == p if r.get("match") == "exact" else (cwd == p or cwd.startswith(p + "/"))
    if hit and len(p) > n:
        best, n = r.get("agent"), len(p)
print(best or m.get("fallback") or "")
PY
}
