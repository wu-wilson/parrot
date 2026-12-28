# Check at the edges

Anything from outside the program can be wrong, whether it comes from a person, an API or a file. Check it once, right where it comes in, and reject what doesn't fit. A server has its own edge, so it still checks what your own client sends.

Past that point, trust the data. Checking it again deeper in the code adds clutter and can hide a real bug.
