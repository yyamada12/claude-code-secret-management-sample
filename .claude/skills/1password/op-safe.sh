#!/usr/bin/env bash
# op-safe: strict allowlist wrapper around the 1Password CLI (op).
#
# Only these forms are permitted:
#   op-safe vault [list|get|edit|create|delete|group|user|...] [flags]
#       (no vault subcommand reveals secret values — only metadata/ACLs)
#   op-safe item  list [flags]
#       (titles, IDs, vault, category — no field values; 'item get/edit/delete/template/...' are blocked)
#   op-safe run   [flags] -- command ...
#       (the single sanctioned channel for exposing secret values, via env-var injection)
#
# Everything else exits 1, including:
#   read     — reads a single secret value via op:// reference
#   inject   — substitutes secret references into a template
#   item get|edit|delete|create|template|share|move
#   document, service-account, connect, events-api
#   account, user, group, whoami, signin, signout, plugin, completion, update
#   any usage of the global --debug flag (HTTP dumps may include secret values)

set -euo pipefail

die() {
  printf 'op-safe: %s\n' "$*" >&2
  cat >&2 <<'USAGE'

Allowed forms:
  op-safe vault [list|get|edit|create|delete|group|user|...] [flags]
  op-safe item  list [flags]
  op-safe run   [flags] -- command ...
USAGE
  exit 1
}

(( $# > 0 )) || die "no command given"

for a in "$@"; do
  case "$a" in
    --debug) die "--debug is not allowed" ;;
  esac
done

cmd=$1
shift

case "$cmd" in
  vault)
    exec op vault "$@"
    ;;

  item)
    sub="${1:-}"
    case "$sub" in
      list|ls) exec op item "$@" ;;
      "")      die "'item' requires the 'list' subcommand" ;;
      *)       die "'item $sub' is not allowed (only 'item list')" ;;
    esac
    ;;

  run)
    exec op run "$@"
    ;;

  *)
    die "command '$cmd' is not allowed"
    ;;
esac
