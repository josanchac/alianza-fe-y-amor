#!/bin/bash
# Red de seguridad de JPK: bloquea herramientas que escriben en Supabase,
# sin importar con qué nombre aparezca el conector (Supabase, claude_ai_Supabase
# o el identificador largo que le pone la app de escritorio).
# Se ejecuta antes de cada herramienta de un conector (PreToolUse, matcher "mcp__.*").
# Salida 2 = bloquear y explicar el motivo. Salida 0 = dejar pasar.

entrada="$(cat)"
herramienta="$(printf '%s' "$entrada" | /usr/bin/jq -r '.tool_name // empty' 2>/dev/null)"

# Si no se pudo leer el nombre, se bloquea por precaución.
if [ -z "$herramienta" ]; then
  echo "JPK: no se pudo leer el nombre de la herramienta; se bloquea por precaución." >&2
  exit 2
fi

# Parte final del nombre: mcp__<conector>__<herramienta> → <herramienta>
accion="${herramienta##*__}"

case "$accion" in
  execute_sql|apply_migration|deploy_edge_function|create_edge_function_secret|\
  create_branch|delete_branch|merge_branch|reset_branch|rebase_branch|\
  restore_project|pause_project|create_project|\
  create_notebook|run_notebook|delete_notebook)
    echo "JPK: «$herramienta» está bloqueada. JPK nunca escribe en Supabase (CLAUDE.md §6, decisión 0003)." >&2
    exit 2
    ;;
esac

exit 0
