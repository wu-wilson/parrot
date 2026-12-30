# parrot

## What This Is

A Claude Code plugin made mostly of instructions, so changing the wording changes what Claude does.

## Standards

Before opening or approving a PR, read the whole plugin, not only what changed, and check that it's:

- **Consistent:** no two files ask for different things, and the scripts do what the skills say.
- **Lean:** each rule lives in one place, unless it's needed somewhere that can't see it. Cut anything that doesn't change what Claude does.
- **Humanized:** everything follows `parrot:humanize`, down to pop-ups and script messages.
- **Logical:** it works when followed word for word, from the start of a run to the end.

## Commands

- `claude plugin validate .` shouldn't show a warning that `master` doesn't.
- `claude --plugin-dir <folder>` tries your branch in a new session, since this one is running another copy. Start it in a new test folder, and when you're done, run `claude purge --yes <test folder>` so its history isn't left behind.

## Key Decisions

- Ship runs in the main session, which doesn't load the principles skill, so it repeats some of those rules.
- Ship and reflect both have the pop-up rules, because each loads without the other.
- The principles skill says how to list environment variables and running programs, and to leave anything live alone, because agents don't always open a principle for a quick check.
- The comment cutter is meant to sound fierce.
- The comment cutter has its own copy of the cleanup, `ps`, environment variable and live app rules, because loading the principles skill makes it review commit messages too.
- `scripts/guard.sh` reads a command's whole text, so even an `echo` that names a merge or deploy command gets blocked. Test it with examples in a file outside the repo.
- The guard blocks deploys from agents, because smaller models sometimes ran one even with the rule against it. It also checks most `.sh` files a command starts, but not the scripts those call. The main session isn't blocked, because ship deploys from there.

## Do NOT

- Write test files or install testing libraries.
- Add GitHub CI.
- Hide a real push, merge, approval or deploy from the guard, like in your own script.
