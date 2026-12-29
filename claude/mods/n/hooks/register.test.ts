import { expect, mock, test } from 'claude-code/testing'

test('/n 은 /clear 를 실행한다', async ($, on) => {
  const clock = mock.clock(on)
  const ran: string[] = []
  on('command.run', { command: 'clear' }, (_, e) => {
    ran.push(e.command)
    return { text: '' }
  })

  await $.command.run({
    command: 'n',
    args: '',
    origin: { kind: 'composer' },
    presentation: { isFullscreen: false, columns: 80 },
  })
  await clock.advance(1000)

  expect(ran).toEqual(['clear'])
})
