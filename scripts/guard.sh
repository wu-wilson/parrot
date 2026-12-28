#!/usr/bin/env bash
input=$(cat)

field() {
  jq -r "$1 // empty" <<<"$input"
}

block() {
  echo "$1" >&2
  exit 2
}

cwd=$(field .cwd) || block "wstack can't check commands without jq. Ask the user to install it."
command=$(field .tool_input.command)
agent=$(field .agent_type)

runs() {
  [[ $command =~ $1 ]]
}

repo='(-(R|-repo)[ =]+[^ ]+ +)?'
merges="gh +${repo}pr +${repo}merge|/pulls/[^/ ]+/merge|mergePullRequest"
approves="approve\.sh[\"']? +[\"\$0-9]|repos/[^ ]+/statuses/"
word="(\"(\\\\.|[^\"\\])*\"|'[^']*'|\\\\.|[^[:space:]\"'\\;&|])+"
pushes="git +(-[cC] +$word +|-[^ ]+ +)*push"
rest=$'(\\\\\n|[^;&|\n])*'
protected='(master|main)'
name='[[:lower:]0-9][[:lower:]0-9._/-]*'
named="(( +-([dfqu]+|-delete))* +((HEAD|$name):)?$name){2,}( +2>&1)? *(\$|;|&&|[|)])"
moves="^ *(cd|git +-C) +($word) *(&&.*|push$rest)\$"
elsewhere='[^a-z0-9](cd|pushd)[^a-z0-9]|git +(-|checkout|switch)|[^&>]&[^&>]'

runs "$merges|$approves|$pushes" || exit 0
[[ $agent == wstack:* ]] || grep -Eqs '": ?"(<command-(message|name)>/?|Launching skill: )wstack:ship[<"]' "$(field .transcript_path)" || exit 0

if runs "$merges"; then
  block "PRs are only merged with wstack's merge.sh."
fi

if runs "$approves" && [ "$agent" != wstack:reviewer ]; then
  block "Only a wstack:reviewer can approve a PR."
fi

runs "$pushes" || exit 0

# On a Mac, git takes head to mean HEAD.
unnamed=$(sed -E "s#head([^:a-z]|\$)#HEAD\1#g; s#(git( +-C +[^ \\\\]+)?) +push$named#\1#g" <<<"$command") || unnamed=$command

folder=.
if runs "$moves"; then
  folder=$(tr -d "\"'\\\\" <<<"${BASH_REMATCH[2]}")
  [[ ${BASH_REMATCH[5]} =~ $elsewhere ]] && folder=.
fi
branch=$(git -C "$cwd" -C "$folder" branch --show-current 2>/dev/null || git -C "$cwd" branch --show-current)

if runs "$pushes$rest([ :+/\"']$protected|--all|--mirror)(\$|[[:space:];&|)>\"'])" || [[ $unnamed =~ $pushes && $branch =~ ^$protected$ ]]; then
  [[ $agent == wstack:* || $(field .agent_id) ]] && block "Push your own branch instead of master or main, like this: cd <its folder> && git push origin HEAD:<branch>. Then open a PR if it needs one."
  jq -n '{hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "ask",
    permissionDecisionReason: "This may push straight to the default branch without a PR."
  }}'
fi
