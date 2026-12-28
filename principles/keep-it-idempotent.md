# Keep it idempotent

If something can stop halfway or run twice, make it idempotent, so that running it again ends up in the same place as one clean run, no matter where the last one stopped.

Begin each run by checking what's already done, including anything a crashed run left behind, like a lock or a temporary file. Save changes that belong together all at once, so a crash never leaves half of them behind. If something must only happen once, like a payment or an email, give it an ID so a repeat can be recognized and skipped.

To prove it works, run it twice, then stop it partway and run it again.
