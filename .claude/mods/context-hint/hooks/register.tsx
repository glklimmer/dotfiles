import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

const percent = atom({ plugin: 'context-hint', key: 'percent' } as const, null)

/**
 * Copies the live context usage into the atom the hint line reads, so the line
 * redraws whenever the figure changes. Never throws, so a failed lookup cannot
 * block the tool call or turn it runs after.
 */
async function refresh($: EngineInterface) {
  try {
    const usage = await $.session.usage()
    const value = usage.context.percent ?? null
    await update($, percent, () => value)
  } catch {
    await update($, percent, () => null)
  }
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const result = await next(e)
    await refresh($)
    return result
  })

  on('tool.call', async ($, e, next) => {
    const result = await next(e)
    refresh($).catch(() => undefined)
    return result
  })

  on('turn.complete', async ($, e, next) => {
    const result = await next(e)
    await refresh($)
    return result
  })

  /** Puts the usage before whatever other plugins add to the hint line, whichever hook runs first. */
  on('ui.render', { component: 'PromptHint' }, async ($, e, next) => {
    const value = await read($, percent)
    if (!value) return next(e)
    const text = `ctx ${value}%`
    const tail = e.props.tail ? `${text} · ${e.props.tail}` : text
    return next({ ...e, props: { ...e.props, tail } })
  })
}
