---
name: readme
description: The user's README format. Use when writing, editing or reviewing a README.
argument-hint: <what to write or change>
---

# README

Use these headings in this order, and leave out any that don't apply. Follow the `wstack:humanize` skill for the wording.

| Heading | What goes in it |
| --- | --- |
| `## ⚡ Overview` | What it is and what it does in one short paragraph, starting with its name in bold, linked to the live app if there is one |
| `## 🔭 Architecture` | A small box diagram of the parts and how they connect |
| `## 🚀 Stack` | A short list for each part |
| `## 🛠️ Local Setup` | Numbered steps, from cloning the repo to a running app |
| `## ☁️ Deployment` | Where each part runs, in a sentence or two |
| `## ⚙️ Configuration` | A table of variables for each part, with their defaults |

There's no title above them. Anything else the project needs gets a short heading with its own emoji.

Only include what someone needs to understand the project and run it, and check every command, port and variable against the code.

Unless it's part of a PR, leave the README uncommitted so the user can read it first.
