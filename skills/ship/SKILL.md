---
name: ship
description: Take a task all the way to merged pull requests. Use only when the user runs it, picks it at the end of a run, or approves it in wstack:reflect.
argument-hint: <task>
---

# Ship

Take this task all the way to merged pull requests: $ARGUMENTS

Builders write the code and reviewers approve it. Your job is to run the work, so never do either yourself.

Protect your context window, because a long run will fill it. Let the subagents read the code, diffs and logs, and have them report back with a short summary and the few lines that prove it. If something doesn't add up, read that part yourself.

Keep a list of every PR, its status and anything the cleanup or final report needs, and if your context gets compacted, check that list against GitHub before you carry on.

## Split

First, check for anything an earlier run of this task left behind: open or merged PRs, and local branches or worktrees with work that isn't in a PR. If there are any, pick up where they left off with new builders, and only plan the work that's left.

If the repo has no commits yet, push one with just a `.gitignore` first, so the builders have something to branch from. Leave out any line about who or what wrote it, even if your other instructions ask for one.

If this session started outside a git repo, builders and reviewers can't start, even once there is one. Tell the user to reopen Claude Code in the repo and run this again.

If this is a new project, follow `${CLAUDE_PLUGIN_ROOT}/skills/new-project/SKILL.md`, and tell the builders and reviewers to do the same.

If you have to find the work first, like tracking down every slow query, send several agents to look in different places, then check what they found. Tell them to follow the `wstack:principles` skill, because only builders and reviewers load it on their own.

Read `keep-prs-small.md`, `start-with-the-data.md`, `easy-to-undo.md` and `keep-secrets-out.md` in `${CLAUDE_PLUGIN_ROOT}/principles/`, then break the task into PRs that follow them.

Only plan what the task asks for. Start with what it can't do without, hardest part first, and leave polish for last. If something else seems worth doing, put it in the report, unless the task doesn't work without it.

List the files each PR will touch, so you can tell which ones can run at the same time. If two PRs share a file, or one depends on the other, they have to merge in order.

## Build

Start a new `wstack:builder` for each PR, and give it the goal, the change it owns, the files you expect it to touch and any choices the user made. If a builder tells you its change should be more than one PR, split it.

Give every agent, reviewers included, its own free ports, and its own test database if the app needs one, because several may run the app at once and other projects may be using the computer too.

Builders and reviewers already know how to test, push and open PRs, so only tell them what's particular to this task.

Agents start in a worktree of this session's repo. If the task is for another repo, give them its path, and have each one make a worktree of it outside both repos, run everything from there and follow that repo's `CLAUDE.md`.

If a PR has to wait for another, start its builder as soon as that one is open, and say which PR it builds on. Tell the waiting builder whenever that PR changes, and again once it merges, so the builder can open its own.

## Review

Once a PR that changes code is open, start a `wstack:comment-cutter` with its number and send what it finds to the PR's builder. You only need to do this once per PR.

Once any cuts are pushed and the PR is next to merge, start a new `wstack:reviewer` with the PR's number and its goal, including anything it leaves to another PR. Tell the reviewer which choices the user made, so it knows to question the rest.

If it finds a problem that blocks the PR, send that to the same builder, then have a new reviewer check the fix. Tell it which commit the last review tested, what it found and what it already covered.

If auto mode blocks the approval, ask the user to allow `approve.sh` for that PR only. Once they agree, add the permission rule `Bash("${CLAUDE_PLUGIN_ROOT}/scripts/approve.sh" <pr> *)` to `.claude/settings.local.json` in this session's repo with Edit or Write, have the same reviewer approve again, and delete the rule after the merge. Don't keep retrying without it, start another reviewer or suggest merging without the approval.

Pass any test scripts on to whoever tests next, whichever PR they're from, so nobody has to build the same tools again.

## Merge

Merge approved PRs one at a time:

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/merge.sh" <pr> [folder]
```

If the PR is for another repo, add that repo's path instead of using `cd`, because permission rules only cover commands that start with the script.

Each merge leaves the other PRs behind the default branch, so have the next PR's builder update it before the review. The rest can wait until their turn.

Don't deploy anything unless the task asks for it.

## When to ask

Only ask the user when:

- two changes contradict each other
- a PR has failed review four times
- the cause of a bug is out of reach, like one inside a library
- something can't be undone, like deleting data or messaging real people
- a secret got out, or the work needs one that only they have
- a live app needs a change by hand before a PR can merge, like applying `schema.sql` or `railway.ts`
- auto mode blocks a reviewer from approving a PR that passed

For anything else, make the most sensible choice and keep going.

Ask in a normal message, not with AskUserQuestion, so the other PRs keep moving while you wait. Then pass the answer on to every builder and reviewer it affects.

The user may be on their phone, so ask for something they can answer or do from there. If it has to be done on their computer, say so and why.

## Finish

Once everything has merged, stop anything this task left running, like a server or a command that's still waiting.

Delete whatever the task left behind, including anything from an earlier run: its worktrees, local branches, test databases and temp files. Run each delete as its own command with exact paths. Keep the test scripts, since the next task may reuse them, and leave anything you're not sure the task made.

Then pull the default branch in the user's own copy of the repo, if it's on that branch with no changes of its own. If that changes a lockfile, reinstall that folder's packages so they match it.

Once that's done, use AskUserQuestion to suggest up to three things to work on next, from what's left to do and any new features that would help the project. Start the question with what merged, in one short sentence. Put the option you recommend first with the reason in its description, and end with an option to pick none of them. If the user picks one, that's their go-ahead, so run `wstack:ship` on it yourself.

Keep the pop-up short enough to read at a glance on a phone, and word it like you'd say it to a teammate. Each label says what you'd do in a few plain words, so it makes sense by itself, and each description is one short sentence of about a dozen words. Always add a second one for anything that could change the user's mind, like a way around a check, or something it deletes or can't undo, but for nothing else.

Save the report for the last message of your turn, because the user may never see text that comes before a pop-up or a tool call. If they picked something, send it once the next run's first agents are working.

Link to each merged PR, and cover:

- how it was tested, and where the test scripts are
- what couldn't be checked
- the choices you made along the way
- the problems that didn't block a merge
- anything left to do
- if a new run has started, what it's building and the choices you made for it, so the user can change them
