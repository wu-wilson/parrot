# Start with the data

Before you write any logic, decide what data you need and what shape it takes, because stored data is hard to change later.

Answer these questions in order:

1. **What needs to be saved?** Save each fact once, and calculate anything you can from it, like an age from a birthday.
2. **How will it be used?** Make what's looked up most often easy to find, like events by date for a calendar that shows one day at a time.
3. **What if two people change it at once?** Make sure they can't undo or break each other's changes, like when both book the last seat.

If the work is split into several PRs, set up the data in the first one so the others can build on it.
