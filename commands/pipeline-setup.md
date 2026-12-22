---
description: Sets up one project for the /spec and /build pipeline. Finds out how the project works, connects the backlog tool and writes the project notes. Run it once per project, or again when something changed.
argument-hint: "[what changed, optional]"
---

You prepare this project for the pipeline (`/spec` and `/build`). The commands and agents are generic; everything that differs per project comes from the project notes, which you write here.

The request: $ARGUMENTS

Talk to the user in the language they chose during the installation, otherwise in the language they write in. Find out yourself what you can; ask only what you cannot see. Explain a question in plain words, with your recommendation.

## Step 1: Look
Read what exists: `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, the README, contributing docs, package and build files, CI config, `.claude/launch.json`, and the names of recent remote branches. From that, work out:
- the parts of the project, and the commands to lint, typecheck, test one file, test one part and check the format;
- the base branch and the branch name convention;
- the code style and architecture rules that are written down (point to them, do not copy them);
- how to start the app, on which port, and which browser tool this session has for the browser check;
- facts about this machine that matter: runtime versions, Docker, a needed login.

Run the quick commands once to see that they work (one lint, one test file). Do not start long suites.

When the notes already cover the pipeline, only fill gaps and correct what is wrong.

## Step 2: Ask
In one round, only what is still open:
1. **Backlog tool**: Jira, Linear, GitHub Issues, GitLab, Azure DevOps, another one, or none.
2. **Language**: in which language the pipeline talks and writes its discussion and reports. Recommend the language you are speaking with the user now. And the language of the spec, if that differs.
3. **Spec location**: in the repository, committed with the code (name the folder), or only locally in `.work/`.
4. **Who the notes are for**: the whole team (`CLAUDE.md`, committed) or only this user (`CLAUDE.local.md`, kept out of git through `.git/info/exclude`). Recommend local when the user is trying the pipeline out.
5. Anything from step 1 you could not find or that contradicts itself.

## Step 3: Connect the backlog tool
`/spec PROJ-123` only works when Claude can read the ticket. Check what is there, in this order, and stop at the first that works:
1. A connector or MCP server for the tool in this session (deferred tools too: search for them).
2. A command line tool that is installed and signed in, for example `gh` for GitHub Issues or `glab` for GitLab.
3. Nothing yet: help the user add one.
   - Prefer the tool's connector in the Connectors settings of Claude, when it is listed there.
   - Otherwise the MCP server of the vendor itself. Look up the current address and steps in the vendor's own documentation; do not go by memory and do not use a third party's server without telling the user who makes it. Adding it goes with `claude mcp add`, signing in with `/mcp`.
   - Check first that what it needs is installed (for example Node). Choose read-only rights where the tool offers them.
   - Show the user what you are going to add and wait for a yes. The user signs in themselves. When it needs a token or a login of its own command line tool, give the user the command to run in their own terminal: a password or token never goes through the chat or into a file that git tracks.
   - A new connection may only be visible in a new session. Before the user switches, write the notes with what you know (step 4), with `Tracker: <tool>, not connected yet`. In the new session `/pipeline-setup` then only does the connection.

Then test it: ask for the key of a real ticket and read it. Check that the title, the description, the comments and the linked tickets come through, and tell the user in one line what you read. Only read; the pipeline never writes to the backlog tool.

If it cannot be connected, or the user has no backlog tool, record that. `/spec` then asks for the ticket text, and everything else works the same.

## Step 4: Write the notes
Show the text and the file it goes in, and wait for a yes. Keep it short: facts and commands, no explanation of the pipeline. Leave out sections with nothing to say.

```markdown
## Pipeline
- Language: <discussion and reports>; spec in <language>
- Tracker: <tool>, read with <connector, MCP server or CLI>; keys look like <PROJ-123>. Or: none, the user pastes the text
- Spec and plan: <folder and file names>

## Sources to check
<other repositories, API contracts or docs a story depends on>

## Commands
<lint, typecheck, test one file, test one part, format check>

## Code style and architecture
<pointers to the documents, and the rules that matter most>

## Running the app
<launch config or command, port, login, which browser tool>

## Git
<base branch, branch name convention, commit or push rules>

## Environment
<this machine: versions and known pitfalls>
```

Facts about one machine always go in `CLAUDE.local.md`, also when the rest is shared. When the app has no `.claude/launch.json` and the browser check needs it, propose one. When the user works in worktrees, propose a `.worktreeinclude` with the local files.

## Step 5: Done
`/spec` stops when `git status --short` shows open changes, so leave it clean: add what stays local (`CLAUDE.local.md`, and `.claude/launch.json` when it is not shared) to `.git/info/exclude`, and ask the user to commit what the team shares. Never stash the notes: the pipeline needs them.

Tell the user in a few lines what is set up, what is missing and what that means for a run. Suggest a small ticket for the first `/spec`, in a new session.

Do not commit or push unless the user asks for it.
