# Claude-pipeline

A pipeline for Claude Code: from ticket to reviewed code, in two commands.

- **`/spec <ticket>`** (in an Opus session): fetches the ticket, creates a branch from the latest base branch, has the `spec-writer` research the code and the backends, goes through the points to discuss with you (grilling), and writes the spec and the plan for your approval.
- **`/build <ticket>`** (in a new session, Sonnet is enough): builds the tasks from the plan, does a short browser test, tests, reviews, tests everything that was built by hand in the browser, and closes with a retrospective. In the desktop app, `/spec` puts a card with a start button ready after your approval; in a terminal you start the session yourself.

You decide: on the points to discuss, on the spec and on every commit.

## Installing

Give this to your agent in Claude Code:

> Read https://github.com/gloopernook/claude-pipeline/blob/main/INSTALL.md and help me with the installation.

Your agent first asks which language you want to use. Then it installs the files and sets up your project with you. It finds out how your project works and only asks what it cannot see.

**Connecting your backlog.** `/spec PROJ-123` only works when Claude can read your tickets. That takes a connection: a connector, an MCP server or a command line tool such as `gh`. Your agent looks at what you already have, helps you add what is missing and tests it with a real ticket. It does not matter whether you use Jira, Linear, GitHub Issues, Azure DevOps or something else. The pipeline only reads and changes nothing in your backlog. Without a connection you paste the text of the ticket.

## The commands

| Command | When |
| --- | --- |
| `/pipeline-setup` | Once per project, and when something changes |
| `/spec <ticket>` | At the start of every ticket |
| `/build <ticket>` | After you approved the spec, in a new session |
| `/pipeline-improve` | Every one or two weeks |

Start with a small ticket. Problems with the environment then show up early.

## Retrospectives: do not change something after every run

Every `/build` closes with a retrospective: what went well, what cost extra rounds and what could be better. The proposals go into `~/.claude/pipeline-retros.md`. **You do not have to act on them right away.** One run says little: often it was just that ticket. If you change something after every run, the rules pile up and are followed less well.

So run `/pipeline-improve` every one or two weeks. It compares the retrospectives, looks for what keeps coming back and proposes at most five improvements. You choose which ones to take. What you reject does not come back without a new reason.

## Per project

The agents are generic. Everything that differs per project is in the project notes of that project: `CLAUDE.md`, or `CLAUDE.local.md` when it has to stay out of git. `/pipeline-setup` writes them for you. The pipeline reads from them:

- **Language** of the discussion and reports, and of the spec
- **Tracker**, and how Claude reads it
- **Sources to check** during the research
- **Commands** for lint, test and build, and how much to test locally
- **Git rules**: base branch and branch name
- **Spec and plan**: location, file names and format
- **Running the app** for the browser test, with launch configs in `.claude/launch.json`
- **Environment per machine**: versions, Docker, known pitfalls

Those notes do not belong in this repository: they differ per project and often per machine.

## Files in a project

- `.work/<ticket>/`: the working files of a run (story, status, logs, reports, retrospective). `/spec` adds that folder to `.git/info/exclude`.
- `~/.claude/pipeline-retros.md`: the numbers and proposals of each run. Stays on your own machine.

If you work in worktree sessions, put `CLAUDE.local.md` and `.claude/launch.json` in a `.worktreeinclude` in the root of the project, so they are copied to every new worktree.

## What is in this repository

| Path | What |
| --- | --- |
| `agents/` | `spec-writer` (Opus high), `builder` and `tester` (Haiku high, moving up to Sonnet from fix round 3), `quality-reviewer` (Opus high, on two axes: Spec and Standards), `pipeline-retro` (Opus medium) |
| `commands/` | The four commands |
| `skills/` | `grill-me`, `grilling` and `diagnosing-bugs`, from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT, see `THIRD_PARTY_LICENSES.md`) |
| `sync.sh` | Keeps this repository and `~/.claude/` in step |

## Updating and making changes

With `sync.sh`, on macOS, Linux or in Git Bash on Windows:

| Command | What |
| --- | --- |
| `./sync.sh status` | Shows which files differ |
| `./sync.sh install` | Copies the repository to `~/.claude/`. A file that differs is first kept in `~/.claude/.pipeline-backup/<time>/` |
| `./sync.sh collect` | Brings your changes in `~/.claude/` back to the repository |

Get a new version with `git pull` and `./sync.sh install`. To make your own changes to the pipeline, work in a fork: otherwise the next installation replaces them.

## License

MIT, see `LICENSE`.
