import type { On } from 'claude-code'
import { expect, mock, test } from 'claude-code/testing'
import type { Engine } from 'claude-code/testing'

// Claude Code runs subagents in the background: the Agent call returns when the worker starts,
// and the worker's turn completes later. The band must count it as running until then.
const band = { hasSurvey: false, isWorking: false, maxRows: 4, bodyColumns: 100, scroll: { offset: 0, bodyRows: 4 }, view: {} }

const setup = (on: On) => {
  mock.clock(on)
  mock.env(on, { LANG: 'en_US.UTF-8' })
  on('settings.read', async () => ({ value: {} }) as never)
  on('tool.call', () => ({ result: 'started in the background' }) as never)
  on('agent.spawn', () => ({ model: 'claude-sonnet-5-5', agentId: 'a1' }))
  on('ui.open', () => ({ value: { isPlaced: true } }))
  on('turn.complete', () => ({ text: '' }) as never)
}

const launch = async ($: Engine) => {
  await $.tool.call({ tool: 'Agent', subagent_type: 'savvy-flow:savvy-light', description: 'Rename it', prompt: 'p', run_in_background: true } as never)
  await $.agent.spawn({ tool_use_id: 't1', prompt: 'p', description: 'Rename it', subagentType: 'savvy-flow:savvy-light', provider: 'engine', parentModel: 'claude-opus-5-5', background: true, fork: false } as never)
}

// How many Text elements read exactly `text` on the terminal band.
const shows = async ($: Engine, text: string) => {
  const ui = await $.ui.mount({ plugin: 'savvy-progress', surface: 'terminal', component: 'AbovePrompt', props: band as never })
  const found = await ui.findAll({ type: 'Text', text: new RegExp(`^${text}$`) })
  await ui.unmount()
  return found.length
}

test('a background worker counts as running after the Agent call returns', async ($, on) => {
  setup(on)
  await launch($)
  expect(await shows($, 'Tasks 0/1')).toBe(1)
  await ($.turn.complete as (e: unknown) => Promise<unknown>)({ agentId: 'a1', reason: 'answer', answer: 'ok' })
  expect(await shows($, 'Tasks 1/1')).toBe(1)
})

test('a reported plan keeps its own count while a background worker runs', async ($, on) => {
  setup(on)
  await $.tool.call({ tool: 'mcp__savvy-progress__progress', title: 'Ship it', total: 3, done: 1, phase: 'delegate' } as never)
  await launch($)
  expect(await shows($, 'Tasks 1/3')).toBe(1)
})
