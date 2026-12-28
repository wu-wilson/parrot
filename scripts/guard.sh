#!/usr/bin/env bash
input=$(cat)

field() {
  jq -r "$1 // empty" <<<"$input"
}

block() {
  echo "$1" >&2
  exit 2
}

cwd=$(field .cwd) || block "wstack needs jq to check this command."
command=$(field .tool_input.command)
agent=$(field .agent_type)

[[ $agent == wstack:* ]] || grep -Eqs '": ?"<command-(message|name)>/?wstack:ship<' "$(field .transcript_path)" || exit 0

runs() {
  [[ $command =~ $1 ]]
}

merges='gh +(-R +[^ ]+ +)?pr +merge|/pulls/[^/ ]+/merge|mergePullRequest'
approves='approve\.sh"? +["$0-9]|repos/[^ ]+/statuses/'
word=$'((\\\\.|"[^"]*"|\'[^\']*\'|[^[:space:];&|()<>"\'\\\\])+)'
pushes="git +(-[cC] +($word|[^ ]+) +|-[^ ]+ +)*push"
moves=$'(^|[;&|(\n])[[:space:]]*cd +'$word'(.*)'
subshell='(.*)\([^()]*\)(.*)'
rest=$'[^;&|\n]*'
protected='(master|main)'

pushes_from_protected() {
  local before=$command push steps folder path branch
  while [[ $before =~ (.*)($pushes) ]]; do
    before=${BASH_REMATCH[1]}
    push=${BASH_REMATCH[2]}

    steps=$before
    while [[ $steps =~ $subshell ]]; do
      steps=${BASH_REMATCH[1]}${BASH_REMATCH[2]}
    done
    steps+=${push// -C /;cd }

    folder=$cwd
    while [[ $steps =~ $moves ]]; do
      path=${BASH_REMATCH[2]//[\"\'\\]/}
      steps=${BASH_REMATCH[4]}
      path=${path/#\~/$HOME}
      [[ $path == /* ]] || path=$folder/$path
      [ -d "$path" ] && folder=$path || folder=$cwd
    done

    branch=$(git -C "$folder" branch --show-current 2>/dev/null || git -C "$cwd" branch --show-current)
    [[ $branch =~ ^$protected$ ]] && return
  done
  return 1
}

if runs "$merges"; then
  block "PRs are only merged with wstack's merge.sh."
fi

if runs "$approves" && [ "$agent" != wstack:reviewer ]; then
  block "Only a wstack:reviewer can approve a PR."
fi

if runs "$pushes$rest[ :+/\"']$protected(\$|[[:space:];&|)\"'])" ||
  pushes_from_protected; then
  [[ $agent == wstack:* ]] && block "Push to your own branch and open a PR instead."
  jq -n '{hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "ask",
    permissionDecisionReason: "This pushes straight to the default branch without a PR."
  }}'
fi
