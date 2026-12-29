import type { Register } from 'claude-code'

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({ name: 'n', description: '새 대화 시작 (/clear)' })
    return next(e)
  })

  on('command.run', { command: 'n' }, $ => {
    // 훅이 끝나야 다음 명령이 실행되므로 /clear 를 훅 밖으로 미룬다.
    $.clock.after(0, () => $.command.run({ command: 'clear' }))
    return { text: '' }
  })
}
