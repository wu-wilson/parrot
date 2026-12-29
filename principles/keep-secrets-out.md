# Keep secrets out

Passwords, keys and people's personal data should never end up in code, commits, logs or PRs. Once something is pushed, assume it's been seen, because deleting it later doesn't remove it from the history.

Read secrets from the environment, and use fake data when you test.

Never list environment variables with their values, yours or another program's, because even a filtered list can catch a secret, like this session's messaging token. List just the names with `bash -c 'compgen -e'`, and only print a value if you know it isn't secret.

To see what's running, use `ps axo pid,command | grep <name>`, because `pgrep -fl` and `ps -E` can print a program's environment.

Before you commit or post anything, read it through for secrets, including command output and screenshots.

If you need a secret you don't have, test what you can without it and say what you couldn't check. If the work can't go on, stop and report which one is missing, so the user can add it to `.env` in their own copy of the repo instead of pasting it in the chat. Then load it from there, without printing it.

If one does get out, stop and report where it is without repeating it, so it can be replaced.
