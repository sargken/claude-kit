# savvy-flow

An orchestrated delivery flow for Claude Code. Run `/savvy-flow <task>` (`/savvy-flow:savvy-flow` when installed as a plugin): the session model plans, owns design, delegates implementation to tiered worker subagents and adversarially reviews what they return.

## What ships

- **Skill** `savvy-flow`: the orchestrator's playbook.
- **Agents** by tier, cheapest that gets the task right first time:

  | Agent | Model / effort | For |
  | --- | --- | --- |
  | `savvy-fable` | Fable 5.2 / high | last resort when max falls short; design features on request |
  | `savvy-max` | Opus 5.6 / max | hard problems heavy did not solve; costly-to-undo work |
  | `savvy-heavy` | Opus 5.6 / xhigh | unfamiliar code, unclear root cause |
  | `savvy-careful` | Opus 5.6 / high | delicate but well-understood changes |
  | `savvy-medium` | Opus 5.6 / medium | standard feature work |
  | `savvy-steady` | Sonnet 5.6 / high | fully specified features, tests, data and docs that follow a pattern |
  | `savvy-light` | Sonnet 5.6 / medium | mechanical edits, builds, tests |
  | `savvy-research` | Sonnet 5.6 / high | web and document research, cited, read-only |
  | `savvy-audit` | Opus 5.6 / high, read-only | reviews of finished work |
  | `savvy-chores` | Haiku 5.5 / medium | push, PRs, issues, running named checks |

  `savvy-fable` runs on the Fable 5.2 model; without access to it, change `model:` in `agents/savvy-fable.md` (say, to `opus`).

## With savvy-progress

The skill and the agents run fine alone. With the [savvy-progress](../savvy-progress) mod installed, the orchestrator reports the plan and accepted tasks to a progress bar above the prompt, and each worker reports its own steps to the agents panel. Without the mod those calls are skipped.

Install from this fork in one step (Claude Code 2.1.275 or later):

```
/plugin install savvy-flow --marketplace sargken/claude-kit
```

Other ways to install are in the [repository README](../../README.md).
