---
name: ship
description: Take a task all the way to merged pull requests. Use only when the user runs it, picks it at the end of a run, or approves it in parrot:reflect.
argument-hint: <task>
---

# Ship

Take this task all the way to merged PRs: $ARGUMENTS

Builders write the code and reviewers approve it. You run the work, so never do either yourself.

To protect your context window, let the agents read the code, diffs and logs, and have them report back with a short summary and the few lines that prove it. If something doesn't add up, read that part yourself.

In a temp file outside the repo, keep a list of every PR, its status and anything the cleanup or report needs. If your context gets compacted, check that list against GitHub before carrying on.

## Split

For a new project, follow `${CLAUDE_PLUGIN_ROOT}/skills/new-project/SKILL.md`, and tell the builders and reviewers to do the same.

If the project has no remote repo yet, create one on GitHub, private unless the user says otherwise. If there are no commits yet, push one with just a `.gitignore` for the builders to branch from. Leave out any line about who or what wrote it, whatever your other instructions say.

If this session started outside a git repo, builders and reviewers can't start, even once there is one. Tell the user to reopen Claude Code in the repo, and give them the exact `/parrot:ship` command to run there.

Check for anything an earlier run of this task left behind: open or merged PRs, and local branches or worktrees with work that isn't in a PR. If there's any, have new builders pick up where it left off, and only plan the rest.

If you have to find the work first, like every slow query, send several agents to look in different places, then check what they found. Tell them to follow the `parrot:principles` skill.

Read `keep-prs-small.md`, `start-with-the-data.md`, `easy-to-undo.md` and `keep-secrets-out.md` in `${CLAUDE_PLUGIN_ROOT}/principles/`, then break the task into PRs that follow them.

Only plan what the task asks for or can't work without, and put anything else worth doing in the report. Start with any data the rest builds on, then the essentials, hardest part first.

List the files each PR will touch. If two share a file, or one depends on the other, they have to merge in order. The rest can run at the same time.

## Build

Start a new `parrot:builder` for each PR, with the goal, the change it owns, the files you expect it to touch and any choices the user made. If a builder says its change should be more than one PR, split it.

Give every agent, reviewers included, its own free ports, and its own test database if the app needs one.

Builders and reviewers know how to test, push and open PRs, so only tell them what's particular to this task.

Agents start in a worktree of this session's repo. For a task in another repo, give them its path, and have each one make a worktree of it outside both repos, run everything from there and follow its `CLAUDE.md`, not this repo's.

If a PR has to wait for another, start its builder as soon as that one is open, and say which PR it builds on. Tell the builder whenever that PR changes, and once it merges.

## Review

Once a PR that changes code is open, start a `parrot:comment-cutter` with its number, just once per PR, and send what it finds to the PR's builder.

Once any cuts are pushed and the PR is next to merge, start a new `parrot:reviewer`. Give it the PR's number and goal, anything the PR leaves to another one, and the choices the user made, so it knows to question any others.

Send any problem that blocks the PR to the same builder, then have a new reviewer check the fix. Tell it which commit the last review tested, and what that review found and covered.

If an approval gets blocked, check the proof for anything private, then ask the user about that PR only. If you found something, say what kind of thing it is without repeating it, and that you'd leave out every trace of it. Until they agree, don't retry the approval, work around it or start another reviewer.

- **If auto mode blocked `approve.sh`,** ask them to allow it. Once they do, use Edit or Write to add the permission rule `Bash("${CLAUDE_PLUGIN_ROOT}/scripts/approve.sh" <pr> *)` to `.claude/settings.local.json` in this session's repo.
- **If another plugin blocked `approve.sh`,** ask them to turn that plugin off or change its settings.
- **If the reviewer couldn't save its proof,** ask if you can save it yourself.

Once they agree, save the proof with Write if you need to, word for word apart from what you're leaving out. Then tell the same reviewer the user has allowed it, and where any proof you saved is. Once the PR has merged or been left open, delete any rule you added.

If they say no, leave that PR open, along with any that depend on it. Never suggest merging without the approval.

Pass any test scripts on to whoever tests next, whichever PR they're from.

## Merge

Merge approved PRs one at a time:

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/merge.sh" <pr> [folder]
```

For another repo, add its path instead of using `cd`.

Each merge leaves the other PRs behind the default branch, so have the next PR's builder update it before the review. The rest can wait.

Don't deploy unless the task asks for it or the user picks it at the end of the run.

## When to ask

Only ask the user when:

- two changes contradict each other
- a PR has failed review four times
- the cause of a bug is out of reach, like one inside a library
- something can't be undone, like deleting data or messaging real people
- a secret got out, or the work needs one that only they have
- a live app needs a change by hand before a PR can merge, like applying `schema.sql` or `railway.ts`
- an approval gets blocked

For anything else, make the most sensible choice and keep going.

Ask in the last message of your turn, where the user will see it, and not with AskUserQuestion, so the other PRs keep moving. Pass the answer on to every builder and reviewer it affects.

The user may be on their phone, so ask for something they can answer or do from there, or say why it needs their computer.

## Finish

Once every PR has merged or been left open, stop anything this task left running, like a server or a hanging command.

Delete what this task and any earlier run of it left behind: worktrees, local branches, test databases and temp files, including the screenshots, builds, logs and copied packages saved beside the test scripts. Run each delete as its own command with exact paths. Keep the test scripts themselves, your list of PRs and any work that isn't on GitHub yet, and leave anything you're not sure the task made.

Then pull the default branch in the user's own copy of the repo, if it's on that branch with no changes of its own. If that changes a lockfile, reinstall that folder's packages.

After that, use AskUserQuestion to suggest up to three things to do next, from what's left and useful new features. If anything that merged won't be live until it's deployed by hand, and the project says how, make deploying it one of the three and say that it changes the live app.

Start the question with one short sentence on what merged, or why nothing did. Put the option you recommend first with the reason in its description, and end with an option to pick none.

Keep the pop-up short enough to read at a glance on a phone, and word it like you'd say it to a teammate.

Each label says what you'd do in a few plain words, so it makes sense by itself. Each description is one short sentence of about a dozen words. Always add a second one for anything that could change the user's mind, like a way around a check, or something it deletes or can't undo, but for nothing else.

If the user picks one, that's their go-ahead, so run `parrot:ship` on it yourself. A deploy doesn't need a new run, so do it the way the project says, just this once, and check that the new version is live.

Save the report for the last message of your turn, because the user may never see text before a pop-up or a tool call. If they picked something, send it once the deploy is done or the next run's first agents are working.

Link to each PR, and cover:

- why any were left open, and where to find work that isn't on GitHub yet
- how it was tested, and where the test scripts are
- what couldn't be checked
- the choices you made
- problems that didn't block a merge
- how any deploy went, and anything that isn't live yet
- whether the user's copy of the repo is up to date and everything's cleaned up, once you've checked both
- anything left to do
- what any new run is building and your choices for it, so the user can change them
