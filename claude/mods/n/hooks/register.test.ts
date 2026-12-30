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

test('/nr 은 /clear 후 직전 세션 ID 로 /recap 을 실행한다', async ($, on) => {
  const clock = mock.clock(on)
  const ran: string[] = []
  // /clear 가 세션 ID 를 바꾸는 것을 흉내 낸다.
  let sessionId = 'aaaaaaaa-1111-2222-3333-444444444444'
  on('session.id', () => ({ value: sessionId }))
  on('command.run', { command: 'clear' }, (_, e) => {
    ran.push(e.command)
    sessionId = 'bbbbbbbb-1111-2222-3333-444444444444'
    return { text: '' }
  })
  on('command.run', { command: 'recap' }, (_, e) => {
    ran.push(`${e.command} ${e.args}`)
    return { text: '' }
  })

  await $.command.run({
    command: 'nr',
    args: '',
    origin: { kind: 'composer' },
    presentation: { isFullscreen: false, columns: 80 },
  })
  await clock.advance(1000)

  expect(ran).toEqual(['clear', 'recap aaaaaaaa'])
})
