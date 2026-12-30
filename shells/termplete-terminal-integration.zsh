# Restore the hosting terminal's agent-CLI ACP integration inside TermPlete's
# capture shell. TermPlete execs from the user's rc into a fresh ZDOTDIR and
# replaces `accept-line` with its own completion widget, so terminal integration
# hooks installed via ZDOTDIR or accept-line never reach the shell that actually
# runs the user. Sourced after TermPlete's plugin so its `accept-line` chains
# through TermPlete's widget instead of replacing it.

if [[ -n "${_TERMPLETE_TERMINAL_INTEGRATION:-}" ]] || [[ ! -o interactive ]]; then
  return 0 2>/dev/null || true
fi
typeset -g _TERMPLETE_TERMINAL_INTEGRATION=1

# Tern: `agents.auto_acp` exports TERN_ACP pointing at Tern's executable, and
# installs `tern-acp` next to its shell integration directory. Load `tern-acp`
# directly (not `kitty-integration` or `tern-complete`, which would override
# the prompt or Tab) and provide the same `_ksi_acp` functions Tern's own
# shell integration defines so non-ZLE calls open ACP chats too.
if [[ -n ${TERN_ACP-} ]] && { [[ -x $TERN_ACP ]] || (( $+commands[$TERN_ACP] )); }; then
  if (( ! $+functions[_ksi_preexec] )); then
    _ksi_preexec() { : }
  fi

  # Prefer the cache directory newest by version (v2 before unversioned v1).
  typeset -a _tp_tern_dirs
  _tp_tern_dirs=(
    "${HOME}/Library/Caches/stencil-term/shell-integration/v2/zsh"
    "${HOME}/.cache/stencil-term/shell-integration/v2/zsh"
    "${HOME}/Library/Caches/stencil-term/shell-integration/zsh"
    "${HOME}/.cache/stencil-term/shell-integration/zsh"
  )
  typeset _tp_tern_acp
  for _tp_tern_acp in "${_tp_tern_dirs[@]}/tern-acp"; do
    if [[ -r "$_tp_tern_acp" ]]; then
      source "$_tp_tern_acp"
      break
    fi
  done
  unset _tp_tern_dirs _tp_tern_acp

  _ksi_acp() {
    builtin local cli=$1
    shift
    if [[ -x $TERN_ACP ]] || (( $+commands[$TERN_ACP] )); then
      command "$TERN_ACP" acp "--typed=$cli" "$@"
    else
      command "$cli" "$@"
    fi
  }
  typeset _tp_acp_cli
  for _tp_acp_cli in claude codex copilot agy vibe; do
    (( $+functions[$_tp_acp_cli] || $+aliases[$_tp_acp_cli] )) ||
      functions[$_tp_acp_cli]="_ksi_acp $_tp_acp_cli \"\$@\""
  done
  unset _tp_acp_cli
fi
