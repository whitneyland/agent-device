# VoiceOver verification for [6525b4f](https://github.com/callstack/agent-device/pull/5587/commits/6525b4f364f2463d1cd04c3254d67b686fe911ab)

On an iPhone 16 Pro Max running iOS 27.2.1, VoiceOver moved focus from First stop to Second stop, activated Second stop once and returned to First stop. Replaying the saved script produced exactly one more activation on Second stop.

The [keyboard comparison](review.md) shows the same sequence using existing shortcuts and a separate speech read.

## What the app recorded

The [UIKit fixture](fixture/VoiceOverFixture.swift) counts focus events and button actions separately. The counters are visible on screen and hidden from VoiceOver.

| Step | Focus event | Activations |
|---|---|---|
| [Start](iphone/first.png) | 1. First stop | 0 |
| [Next](iphone/before.png) | 2. Second stop | 0 |
| [Activate](iphone/after.png) | 2. Second stop | 1 on Second stop |
| [Previous](iphone/returned.png) | 3. First stop | 1 on Second stop |
| [Replay](iphone/after-replay.png) | 5. First stop | 2 on Second stop |

<p>
<img src="iphone/before.png" width="220" alt="Before activation, focus is on Second stop and the count is zero">
<img src="iphone/after.png" width="220" alt="After activation, focus stays on Second stop and the count is one">
<img src="iphone/after-replay.png" width="220" alt="After replay, focus is on First stop and the count for Second stop is two">
</p>

## Live transcript

I used the CLI and Apple runner built from `6525b4f364f2463d1cd04c3254d67b686fe911ab`. I enabled VoiceOver in Settings. An activation attempt with VoiceOver off returned [`voiceover_disabled`](iphone/disabled.json) with `dispatched: no`. I used Control and Option as the modifier and opened the fixture with `--save-script`. The transcript omits the shared session and state directory options.

```text
$ agent-device voiceover status --json
{"success":true,"data":{"action":"status","enabled":true,"dispatched":false}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"First stop Button"}}
$ agent-device voiceover next --json
{"success":true,"data":{"action":"next","enabled":true,"dispatched":true,"speechBefore":"First stop Button","speechAfter":"Second stop Button"}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"Second stop Button"}}
$ agent-device voiceover activate --json
{"success":true,"data":{"action":"activate","enabled":true,"dispatched":true,"speechBefore":"Second stop Button","speechAfter":"Second stop"}}
$ agent-device voiceover previous --json
{"success":true,"data":{"action":"previous","enabled":true,"dispatched":true,"speechBefore":"Second stop","speechAfter":"First stop Button"}}
$ agent-device voiceover speech --json
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"First stop Button"}}
```

## Replay

The [recorded script](voiceover.ad) uses a placeholder for the device name. For the live run I used the original file. Its checksum matched before and after replay.

```sh
agent-device replay voiceover.ad --platform ios --device "$DEVICE" --json
```

[Replay result](iphone/replay.json) and [speech after replay](iphone/after-replay.json)

```json
{"success":true,"data":{"replayed":9,"healed":0}}
{"success":true,"data":{"action":"speech","enabled":true,"dispatched":false,"speechAfter":"First stop Button"}}
```

## System prompt and app ownership

I moved to Request notifications and ran `voiceover activate`. The [activation response](iphone/prompt-action.json) reported dispatch and omitted the speech sample once the prompt appeared. The [notification prompt](iphone/notice.png) [stayed open](iphone/notice-after.png) through all four commands. I dismissed it and verified [navigation resumed](iphone/valid-again.json). Then I brought Settings forward while the CLI session still targeted the fixture.

| Condition | Speech | Next | Previous | Activate |
|---|---|---|---|---|
| System permission prompt | [Refused](iphone/notice-speech.json) | [Refused](iphone/notice-forward.json) | [Refused](iphone/notice-back.json) | [Refused](iphone/notice-activate.json) |
| App in background | [Refused](iphone/background-speech.json) | [Refused](iphone/background-forward.json) | [Refused](iphone/background-back.json) | [Refused](iphone/background-activate.json) |

All eight returned `voiceover_app_not_foreground` and `dispatched: no`. [Status](iphone/background-state.json) still reported the device setting. VoiceOver was off at [cleanup](iphone/restored.json), matching the [initial setting](iphone/initial.json). I removed the fixture.

## Reproduce

1. Build the CLI, Apple runner and replay plugin at the commit above. Use an isolated state directory.
2. Sign the [fixture source](fixture/VoiceOverFixture.swift) as a development iOS app with the [fixture property list](fixture/Info.plist). Install it on an iPhone running iOS 27 or later.
3. Set the device name and app identifier in a copy of [voiceover.ad](voiceover.ad). Enable VoiceOver. Open the app full screen with focus on First stop.
4. Run the transcript or replay the script. Check the on-screen counts against the table. The final wait records the landmark required by the script writer.
5. Restore the original setting after testing.

## Checks

At `6525b4f`, all 43 runnable checks passed with `exactCommit: true`. The unit suite passed 26,762 tests and skipped 10. The provider suite passed 368 tests.

[Validation receipt extract](checks/receipt.json) · [Keyboard comparison, workflow and review fixes](review.md) · [Checksums](SHA256SUMS)

The error files retain the public error fields and dispatch details. The replay excerpt shows the step counts. The receipt extract lists the selected and skipped checks, commit identifiers, exit codes and reported test counts.
