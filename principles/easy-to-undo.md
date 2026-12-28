# Easy to undo

Reverting a PR brings back the old code, but it can't restore deleted data or unsend a message.

When stored data has to change, move to the new version in one PR and leave the old data where it is. Delete it later in a PR of its own, once the new version has proven itself.

While you're building and testing, use test data and don't contact anyone real. Before you run a test that changes or deletes data, make sure it's connected to a test database. If you can't tell, don't run it.

If something can't be undone, stop and report it before you do it, unless you've been told the user already approved it.
