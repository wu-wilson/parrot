# Fix root causes

Never ship a bandaid that leaves the bug in place, like a check that skips the bad value, a retry that hides a failure or an exception that gets ignored.

Instead, reproduce the bug and work backwards until you find the code that got it wrong. Fix it there, along with anywhere else in the app that has the same bug. Then explain the cause in the PR.

If the cause can't be fixed in the same PR, stop and report it.
