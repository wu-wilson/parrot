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
unquoted=$'(^|\n|["\'] *[;&|]|\\$\\(|[^\\]`|sh +-l?c +["\'])("(\\\\.|[^"\\\n])*"|\'[^\'\n]*\'|\\\\.|[^"\'\\\n])*'
arg='[^[:space:];&|]+'
flags="( +(-|workspaces? +)$arg( +$arg)?)*"
npm="(npm|pnpm|yarn|bun)$flags( +run(-script)?$flags)? +[\"']?"
picked="$npm\\$"
option='(^|[^[:alnum:]-])deploy([^[:alnum:]-]|$)'
deploys="$unquoted(${npm}deploy|gh-pages$rest +-(d|-dist)|railway$rest +(up|down|(re)?deploy|restart|apply))([^[:lower:]./]|\$)|$picked.*$option|$option.*$picked"
file="[^[:space:]\"';&|()]+\.sh"
starts="(^|[;&|(]|[[:upper:]]=[^ ]*|sh|do|then|time|timeout +[^ ]+)( +-[^ n]+)* *[\"']?$file"

folder=.
if runs "$moves"; then
  folder=$(tr -d "\"'\\\\" <<<"${BASH_REMATCH[2]}")
  [[ ${BASH_REMATCH[5]} =~ $elsewhere ]] && folder=.
fi

scripts() {
  grep -oE "$starts" <<<"$command" | grep -oE "$file\$" | (cd "$cwd"; cd "$folder"; xargs cat) 2>/dev/null
}

deploying() {
  runs "$deploys|$file" && from_agent && [[ $command$'\n'$(scripts) =~ $deploys ]]
}

runs "$merges|$approves|$pushes" || deploying || exit 0
[[ $agent == parrot:* ]] || grep -Eqs '": ?"(<command-(message|name)>/?|Launching skill: )parrot:ship[<"]' "$(field .transcript_path)" || exit 0

if runs "$merges"; then
  block "PRs are only merged with parrot's merge.sh."
fi

if runs "$approves" && [ "$agent" != parrot:reviewer ]; then
  block "Only a parrot:reviewer can approve a PR."
fi

if deploying; then
  block "Only the main session can deploy. Test the parts that are safe, like the build, and say in your reply that the deploy wasn't run. If your task asks for one, reply that it's ready, so the main session can run it. If this only mentions a deploy, like in a commit message, put the text in a file and pass that."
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
