#!/usr/bin/env bash
input=$(cat)

field() {
  jq -r "$1 // empty" <<<"$input"
}

block() {
  echo "$1" >&2
  exit 2
}

cwd=$(field .cwd) || block "parrot can't check commands without jq. Ask the user to install it."
command=$(field .tool_input.command)
agent=$(field .agent_type)

runs() {
  [[ $command =~ $1 ]]
}

from_agent() {
  [[ $agent == parrot:* || $(field .agent_id) ]]
}

script_contents() {
  grep -oE "$runs_sh_file" <<<"$command" | grep -oE "$sh_file\$" | (cd "$cwd"; cd "$folder"; xargs cat) 2>/dev/null
}

repo='(-(R|-repo)[ =]+[^ ]+ +)?'
merges="gh +${repo}pr +${repo}merge|/pulls/[^/ ]+/merge|mergePullRequest"
approves="approve\.sh[\"']? +[\"\$0-9]|repos/[^ ]+/statuses/"
word="(\"(\\\\.|[^\"\\])*\"|'[^']*'|\\\\.|[^[:space:]\"'\\;&|])+"
pushes="git +(-[cC] +$word +|-[^ ]+ +)*push"
rest=$'(\\\\\n|[^;&|\n])*'
protected='(master|main|head)'
name='[[:lower:]0-9][[:lower:]0-9._/-]*'
named="(( +-([dfqu]+|-delete))* +((HEAD|$name):)?$name){2,}( +2>&1)? *(\$|;|&&|[|)])"
moves="^ *(cd|git +-C) +($word) *(&&.*|push$rest)\$"
elsewhere='[^a-z0-9](cd|pushd)[^a-z0-9]|git +(-|checkout|switch)|[^&>]&[^&>]'
run_script="(npm|pnpm|yarn|bun)( +(run(-script)?|workspaces? +$word|-$word( +$word)?))* +[\"']?"
flags="( +(-$word( +$word)?|\\\\.))*"
command_ends=$'( *([;&|)>"\'`\\\\\n]|[0-9]>|$)| +(-[^ ]|[./]))'
deploys="(${run_script}deploy|gh-pages[^[:space:]]*$flags +-(d|-dist))([^[:lower:]./]|\$)|railway(/cli[^ ]*)?( +(config|service|deployment))?$flags +(up|down|(re)?deploy|restart|apply)$command_ends"
sh_file="[^[:space:]\"';&|()]+\.sh"
runs_sh_file="(^|[;&|(])( *(if|do|then|time|timeout|[0-9]+[a-z]?|[[:alnum:]_]+=$word|[^ .]*(sh|env)|source|\.|-([^ n]+|-$word)) )* *[\"']?$sh_file"

runs "$merges|$approves|$pushes" || { runs "$deploys|$sh_file" && from_agent; } || exit 0
[[ $agent == parrot:* ]] || grep -Eqs '": ?"(<command-(message|name)>/?|Launching skill: )parrot:ship[<"]' "$(field .transcript_path)" || exit 0

folder=.
if runs "$moves"; then
  folder=$(tr -d "\"'\\\\" <<<"${BASH_REMATCH[2]}")
  [[ ${BASH_REMATCH[5]} =~ $elsewhere ]] && folder=.
fi

if runs "$merges"; then
  block "PRs are only merged with parrot's merge.sh."
fi

if runs "$approves" && [ "$agent" != parrot:reviewer ]; then
  block "Only a parrot:reviewer can approve a PR."
fi

if from_agent && [[ $command$'\n'$(script_contents) =~ $deploys ]]; then
  block "Only the main session can deploy. Test the parts that are safe, like the build, and say in your reply that the deploy wasn't run. If your task asks for one, reply that it's ready, so the main session can run it. If you only meant to mention a deploy or search for one, say \"deploy\" without the full command, or save the text with Write."
fi

runs "$pushes" || exit 0

unnamed=$(sed -E "s#(git( +-C +[^ \\\\]+)?) +push$named#\1#g" <<<"$command") || unnamed=$command

branch=$(git -C "$cwd" -C "$folder" branch --show-current 2>/dev/null || git -C "$cwd" branch --show-current)

if runs "$pushes$rest([ :+/\"']$protected|--all|--mirror)(\$|[[:space:];&|)>\"'])" || [[ $unnamed =~ $pushes && $branch =~ ^$protected$ ]]; then
  from_agent && block "Push your own branch instead of master or main, like this: cd <its folder> && git push origin HEAD:<branch>. Then open a PR if it needs one."
  jq -n '{hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "ask",
    permissionDecisionReason: "This may push straight to the default branch without a PR."
  }}'
fi
