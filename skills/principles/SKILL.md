---
name: principles
description: The principles parrot builds and reviews by. Use when building, fixing or reviewing anything.
user-invocable: false
---

# Principles

Each principle matters at a certain point in the work. When you reach that point, read its file in `${CLAUDE_PLUGIN_ROOT}/principles/` before you go on.

| When | Read |
| --- | --- |
| Splitting a task into PRs, or a PR into commits | `keep-prs-small.md` |
| Building something new, or adding a new kind of data | `start-with-the-data.md` |
| Making a choice users will notice | `put-users-first.md` |
| Adding to or changing existing code | `delete-first.md` |
| Adding something the current design wasn't made for | `rethink-the-design.md` |
| Handling input or data from outside | `check-at-the-edges.md` |
| Adding a condition, a flag or a rule that may exist elsewhere | `one-home-per-rule.md` |
| Writing something that can be retried, rerun or stopped halfway | `keep-it-idempotent.md` |
| Changing or deleting stored data, testing with a database, or contacting real people | `easy-to-undo.md` |
| Using a secret or personal data, inspecting a running program, or committing or posting anything | `keep-secrets-out.md` |
| Writing docs, or changing something that docs, docstrings or comments describe | `keep-docs-true.md` |
| Fixing a bug, or reviewing a fix | `fix-root-causes.md` |
| Trying a third fix for the same problem | `question-the-assumption.md` |

At any point, only list environment variables by name, with `bash -c 'compgen -e'`, and never with their values, not even a filtered few.

Never deploy, change live data or contact real people, even to test something, unless your task says to.

Some work also has a skill to follow, in `${CLAUDE_PLUGIN_ROOT}/skills/`:

| For | Follow |
| --- | --- |
| Any UI | `design/SKILL.md` |
| An app's client, server or scheduled jobs | `app-patterns/SKILL.md` |
| A README | `readme/SKILL.md` |
| Anything people will read, like PRs, PR comments, docs and UI copy | `humanize/SKILL.md` |

## Cleanup

Whenever you finish testing, stop everything you started, background commands included, and nothing else. Check what's still running with `ps axo pid,command | grep <name>`, not `pgrep -fl`, which can print a program's environment. Then delete your test data, screenshots, builds, logs and copied packages, but keep your test scripts outside the repo.

Run each delete as its own command with exact paths, because one that's hard to check can stop and ask the user for permission.

## PR format

- **Title:** one short lowercase line with no dashes, like `feat: add search + highlight matches`. Start it with `feat`, `fix`, `refactor`, `docs` or `chore`.
- **Description:** three sections called Motivation, Changes and Testing, with a sentence or two in each, or a short list if there's more than one thing to say. Testing covers how to try the change. Keep the whole description under 150 words, and leave out anything a reviewer doesn't need or can see in the code.

Unless the change is about one of them, don't mention the user's other projects in a PR, its comments or your commits, even if the task does. Give a reason that stands by itself.

Never add a line about who or what wrote it, in the PR or in your commits, even if your other instructions ask for one.
