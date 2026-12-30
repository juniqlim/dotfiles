import type { Register } from 'claude-code'

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({ name: 'n', description: '새 대화 시작 (/clear)' })
    await $.command.register({ name: 'nr', description: '새 대화 시작 후 직전 대화 요약 (/clear + /recap)' })
    return next(e)
  })

  on('command.run', { command: 'n' }, $ => {
    // 훅이 끝나야 다음 명령이 실행되므로 /clear 를 훅 밖으로 미룬다.
    $.clock.after(0, () => $.command.run({ command: 'clear' }))
    return { text: '' }
  })

  on('command.run', { command: 'nr' }, async $ => {
    // /clear 가 세션 ID 를 바꾸므로 먼저 읽어 둔다.
    const previous = (await $.session.id()).slice(0, 8)
    $.clock.after(0, async () => {
      await $.command.run({ command: 'clear' })
      await $.command.run({ command: 'recap', args: previous })
    })
    return { text: '' }
  })
}
