# VoiceOver on Limrun and a physical iPhone

[Jump to physical iPhone activation](#physical-iphone-activation)

On a live Limrun iPhone 16 Pro simulator running iOS 27.2, Control+Option+Right moved focus to Second stop and Control+Option+Left returned it to First stop. At the page boundary, a single Right shortcut produced two successive speech samples. The first read returned `End of page one`. The next returned `Page two start Button` without another keypress.

<p>
<img width="215" src="limrun/before.png" alt="Page 1 of 2, Second stop focused">
<img width="215" src="limrun/changed.png" alt="Page 2 of 2, Page two start focused">
</p>

[First stop](limrun/first.png) · [Second stop](limrun/second.png) · [Back to First stop](limrun/returned.png) · [Build and runtime](limrun/build.json)

## Setup

I built the CLI, Limrun plugin and iOS simulator runner from `1cc69208709387e1c4024f2ddf5f61faf6450d6e` with Xcode 27. I requested iOS 27 with the Limrun SDK and attached with the instance URL and token. I set `AGENT_DEVICE_LIMRUN_IOS_RUNNER_APP` to the checkout’s `Debug-iphonesimulator/AgentDeviceRunnerUITests-Runner.app` and used one isolated session. Setup and snapshot output below includes only the relevant fields. Paths are relative.

The [UIKit fixture](fixture/VoiceOverFixture.swift) changes pages when VoiceOver focus reaches the end marker. It posts a screen change targeting the first button on page two. Its visible focus counter is hidden from the accessibility tree. Build it with [build.zsh](fixture/build.zsh) and [Info.plist](fixture/Info.plist).

```text
$ agent-device plugins add ./agent-device-limrun-0.22.5-dev.tgz --json
$ agent-device connect limrun --platform ios --json
{"connected":true,"leaseProvider":"limrun","leaseBackend":"ios-instance","platform":"ios"}
$ agent-device devices --json
{"kind":"simulator","platform":"ios","osVersion":"27.2"}
$ agent-device install com.whitneyland.agentdevice.voiceoverfixture ./VoiceOverFixture.app --json
$ agent-device open com.whitneyland.agentdevice.voiceoverfixture --json
$ agent-device voiceover --json
{"success":true,"data":{"enabled":false}}
$ agent-device open com.apple.Preferences --json
$ agent-device snapshot -i --json
{"identifier":"com.apple.settings.accessibility","type":"Cell","rect":{"x":16,"y":432.3333333333333,"width":370,"height":52}}
$ agent-device press 201 458 --json
$ agent-device snapshot -i --json
{"identifier":"VOICEOVER_TITLE","type":"Cell","rect":{"x":16,"y":411.6666717529297,"width":370,"height":53}}
$ agent-device press 201 438 --json
$ agent-device snapshot -i --json
{"identifier":"VoiceOverTouchEnabled","type":"Cell","rect":{"x":16,"y":133.6666660308838,"width":370,"height":53}}
$ agent-device press 364 160 --json
$ agent-device alert get --json
{"message":"VoiceOver Gestures","items":["OK"]}
$ agent-device voiceover --json
{"code":"COMMAND_FAILED","details":{"reason":"voiceover_app_not_foreground"}}
```

The first-use VoiceOver Gestures notice stayed open after a simulated double tap. I dismissed its OK button with Limrun’s SDK using `tapElement({AXLabel: 'OK', type: 'Button'}, {activate: 'ax'})`. The runner refused the read while that notice was blocking Settings.

```text
$ agent-device alert get --json
{"status":"none","message":"No alert visible"}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Settings Accessibility Back button"}}
```

## Navigation transcript

In the first fixture build, the end marker received focus but a second focus check prevented the page turn. I removed that extra check in the fixture and installed the [updated source](fixture/VoiceOverFixture.swift) on the same simulator. The runner and CLI stayed the same. The transcript below includes every navigation key and speech read after relaunch. I used the Limrun SDK for screenshots because the CLI screenshot download returned HTTP 404.

```text
$ agent-device install com.whitneyland.agentdevice.voiceoverfixture ./VoiceOverFixture.app --json
{"platform":"ios","bundleId":"com.whitneyland.agentdevice.voiceoverfixture"}
$ agent-device open com.whitneyland.agentdevice.voiceoverfixture --relaunch --json
{"appBundleId":"com.whitneyland.agentdevice.voiceoverfixture","platform":"ios","kind":"simulator","osVersion":"27.2"}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"First stop Button"}}
$ agent-device keyboard press right --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"right","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Second stop Button"}}
$ agent-device keyboard press left --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"left","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"First stop Button"}}
$ agent-device keyboard press right --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"right","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Second stop Button"}}
$ agent-device keyboard press right --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"right","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"End of page one"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Page two start Button"}}
$ agent-device snapshot -i --json
[{"type":"Application","label":"VoiceOver Fixture"},{"type":"Button","label":"Page two start"}]
```

The session closed, disconnected and released the temporary instance.

## Physical iPhone activation

I ran the same fixture and CLI at `1cc6920` on an iPhone 16 Pro Max running iOS 27.2.1. With Second stop focused, I sent Control+Option+Space once. The app’s activation counter went from 0 to 1. The focus counter stayed at 4 and the focus ring stayed on Second stop. After the page turn the activation count was still 1.

<p>
<img width="215" src="iphone/before.png" alt="Second stop focused, zero activations">
<img width="215" src="iphone/after.png" alt="Second stop still focused, one activation on Second stop">
<img width="215" src="iphone/changed.png" alt="Page two start focused, still one activation">
</p>

The transcript includes every shortcut and speech read in the fixture. I restored VoiceOver to its original off setting after the run.

```text
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"VoiceOver Fixture First stop Button"}}
$ agent-device keyboard press right --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"right","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Second stop Button"}}
$ agent-device keyboard press left --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"left","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"First stop Button"}}
$ agent-device keyboard press right --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"right","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Second stop Button"}}
$ agent-device keyboard press space --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"space","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Second stop"}}
$ agent-device keyboard press right --modifiers control,option --json
{"success":true,"data":{"platform":"ios","action":"press","key":"right","modifiers":["control","option"],"message":"Keyboard key pressed"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"End of page one"}}
$ agent-device voiceover --json
{"success":true,"data":{"enabled":true,"speech":"Page two start Button"}}
```

## Validation checks

All 43 runnable checks passed on the [tested commit](checks/receipt.json). Four native VoiceOver tests passed on iOS 27.0.
