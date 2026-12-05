#!/usr/bin/env bash
# Stop hook: Vim設定(goda-pmのcheck_files)が変わっていればstateを作り直す。
# 失敗したらexit 2でエラーをClaudeに返し、修正させる。
set -u

input=$(cat)
# Stop hookの連鎖ループ防止
if [ "$(jq -r '.stop_hook_active // false' <<<"$input")" = "true" ]; then
  exit 0
fi

base="$HOME/.cache/goda-pm"
log=$(mktemp)
trap 'rm -f "$log"' EXIT

nvim --headless \
  -c "if goda_pm#check_files('$base')->empty() | qa! | endif" \
  -c "let v:errmsg = '' | call goda_pm#make_state_sync('$base')" \
  -c "if v:errmsg !=# '' | cquit 1 | endif" \
  -c 'qa!' >"$log" 2>&1
status=$?

if [ $status -ne 0 ]; then
  {
    echo "goda-pm make_state failed after editing the Vim config:"
    cat "$log"
  } >&2
  exit 2
fi
exit 0
