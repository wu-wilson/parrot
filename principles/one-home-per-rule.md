# One home per rule

Every rule, like how a discount is worked out or who can edit a post, should live in one place, so a change can't miss a copy.

Before you add another `if`, or a flag that has to match something else, find where that rule already lives and change it there. If it doesn't have a home yet, give it one. When two places need the same rule, like a form and the server behind it, have them share it where you can.

Code that only looks alike isn't the same rule. If the two could change for different reasons, keep them apart.
