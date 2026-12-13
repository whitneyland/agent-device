# VoiceOver verification at `ef1888e`

Tested `ef1888e97b5e19915098105d86362ace3d5910b7` against `1aa45bdb483388ffb33d49f7bd15e5aa6589baba`. All runs used the CLI built from the checkout, the matching Apple runner and separate local sessions. The fixture counts actual accessibility focus events and button handlers independently. Its counters are visible on screen and hidden from VoiceOver.

I enabled VoiceOver in Settings with Control and Option as the modifier. Each transcript uses the checkout’s CLI in one isolated session. For readability, commands below use the name `agent-device` and omit the shared session and state directory options. The JSON responses are verbatim.

## Physical iPhone 16 Pro Max, iOS 27.2.1

```text
$ agent-device voiceover status --json
{"success":true,"data":{"action":"status","enabled":true,"dispatched":false}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"VoiceOver Fixture First stop Button"}}
$ agent-device voiceover next --json
{"success":true,"data":{"action":"next","enabled":true,"dispatched":true,"speechBefore":"VoiceOver Fixture First stop Button","speechAfter":"Second stop Button"}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"Second stop Button"}}
$ agent-device voiceover activate --json
{"success":true,"data":{"action":"activate","enabled":true,"dispatched":true,"speechBefore":"Second stop Button","speechAfter":"Second stop"}}
$ agent-device voiceover previous --json
{"success":true,"data":{"action":"previous","enabled":true,"dispatched":true,"speechBefore":"Second stop","speechAfter":"First stop Button"}}
```

The fixture showed `Focus 2: Second stop` before and after activation. Its counter advanced from `Activations 0: none` to `Activations 1: Second stop`. Moving back showed `Focus 3: First stop` with one activation. The original screenshots are in the iPhone folder.

## Physical iPad, 10th generation, iPadOS 27.2.1

```text
$ agent-device voiceover status --json
{"success":true,"data":{"action":"status","enabled":true,"dispatched":false}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"VoiceOver Fixture First stop Button"}}
$ agent-device voiceover next --json
{"success":true,"data":{"action":"next","enabled":true,"dispatched":true,"speechBefore":"VoiceOver Fixture First stop Button","speechAfter":"Second stop Button"}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"Second stop Button"}}
$ agent-device voiceover activate --json
{"success":true,"data":{"action":"activate","enabled":true,"dispatched":true,"speechBefore":"Second stop Button","speechAfter":"Second stop"}}
$ agent-device voiceover previous --json
{"success":true,"data":{"action":"previous","enabled":true,"dispatched":true,"speechBefore":"Second stop","speechAfter":"First stop Button"}}
```

The app showed `Focus 2: Second stop` with `Activations 0: none` immediately before activation. The focus counter stayed at 2 and the app showed `Activations 1: Second stop` afterward. Moving back showed `Focus 3: First stop` with the activation count still at 1. See the before, after and returned screenshots in the iPad folder.

I then moved to Request notifications and ran `voiceover activate`. The system prompt appeared. The result included `"dispatched":true` and omitted `speechAfter`. With the prompt still visible, `speech`, `next`, `previous` and `activate` each returned the following fields. The prompt remained open.

```json
{"code":"COMMAND_FAILED","details":{"reason":"voiceover_app_not_foreground","dispatched":"no"}}
```

I dismissed the prompt. Navigation worked again. Bringing Settings to the front outside the app session reproduced all four refusals. Device status still reported `enabled: true`.

## iPhone 17 Pro simulator, iOS 27.0

```text
$ agent-device voiceover status --json
{"success":true,"data":{"action":"status","enabled":true,"dispatched":false}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"First stop Button"}}
$ agent-device voiceover next --json
{"success":true,"data":{"action":"next","enabled":true,"dispatched":true,"speechBefore":"First stop Button","speechAfter":"Second stop Button"}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"Second stop Button"}}
$ agent-device voiceover previous --json
{"success":true,"data":{"action":"previous","enabled":true,"dispatched":true,"speechBefore":"Second stop Button","speechAfter":"First stop Button"}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"First stop Button"}}
```

The app's focus labels changed from `1: First stop` to `2: Second stop` to `3: First stop`. I saved the session with `session save-script` after waiting for the First stop landmark. The following lines are verbatim from the saved script, excluding the context, app launch and final wait.

```text
voiceover "status"
voiceover "speech"
voiceover "next"
voiceover "speech"
voiceover "previous"
voiceover "speech"
```

`agent-device replay navigation-live.ad --json` returned `{"replayed":8,"healed":0}` in the result data. Focus advanced from event 3 to event 5 and ended on First stop. The script checksum stayed unchanged. The structured MCP tool also returned First stop, Second stop, First stop for the speech, next and previous calls. The app reached focus event 7.

With VoiceOver off, `next` returned `voiceover_disabled`. On the simulator, `activate` returned `UNSUPPORTED_OPERATION` with `unsupported-device-kind`. Both had `dispatched: no`. A double tap on the fixture's notification button presented the iOS permission prompt. Speech and both directions refused with the same reason as the iPad. The same three refusals held with Settings in front. The app stayed in the background. VoiceOver was restored to its original off setting on all three devices.

## Coverage and limits

At `ef1888e`, all 43 runnable `pnpm check:affected` checks passed with `exactCommit: true`. 25,970 unit tests and 359 provider tests passed. The unit suite skipped 10 tests. The 13 selected simulator XCTest cases passed, including blocked and unreadable prompts, full-screen frame validation and keyboard regressions. The macOS runner built with unit tests enabled. The provider transport was tested with a fake, with no live remote iOS lease. No live windowed iPad test or older compiler build was run.

Speech is Apple's latest device utterance. It has no app identifier and can predate the current screen. Successful dispatch alone cannot establish focus or prove an activation. This is why the screenshots show app counters.
