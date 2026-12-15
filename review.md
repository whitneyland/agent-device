# Review answers for 6525b4f

## Why VoiceOver

This comes from my own work testing an ebook reader on local Apple devices. After a page turn, a snapshot can still list paragraphs from the previous page. I need an agent to follow the actual reading order, check what VoiceOver announces for links and headings, and confirm that activating a link reaches the intended destination. The app's own state is the check for activation.

## Could keyboard shortcuts do this?

Yes, for this example. On the same iPhone, with VoiceOver enabled and the app in front, I repeated the sequence using the existing shortcuts. The fixture had already counted two activations after the first run and replay.

| Command | Separate speech read | App state |
|---|---|---|
| [`keyboard press right --modifiers control,option`](iphone/key-next.json) | [Second stop Button](iphone/key-next-speech.json) | [Second stop, count 2](iphone/key-next.png) |
| [`keyboard press space --modifiers control,option`](iphone/key-activate.json) | [Second stop](iphone/key-activate-speech.json) | [Second stop, count 3](iphone/key-activate.png) |
| [`keyboard press left --modifiers control,option`](iphone/key-back.json) | [First stop Button](iphone/key-back-speech.json) | [First stop, count 3](iphone/key-back.png) |

Both paths send the same keys. A read-only command plus those shortcuts covers the basic workflow. The reason to keep dedicated actions is to check that VoiceOver is enabled, verify the session app still owns the screen and sample speech around dispatch in one runner request. [Activation with VoiceOver off](iphone/disabled.json) returned `voiceover_disabled` before dispatch. The [prompt and background results](README.md#system-prompt-and-app-ownership) also show when input is refused. A speech sample is the latest device utterance and can lag. Reread it before moving again if needed.

## Runtime and coverage

- VoiceOver now has its own [runtime contract](https://github.com/whitneyland/agent-device/blob/6525b4f364f2463d1cd04c3254d67b686fe911ab/packages/contracts/src/voiceover-runtime.ts), operation facts, bindings, refusal reasons and daemon handler. It shares the existing hardware key dispatch.
- Limrun support is based on the iOS 27 simulator runner and provider tests with a fake SDK. Live Limrun verification remains open. The [release workflow](https://github.com/whitneyland/agent-device/blob/6525b4f364f2463d1cd04c3254d67b686fe911ab/.github/workflows/release-ios-runner.yml#L39-L41) uses the macOS 27 image with Xcode 27. [Packaging](https://github.com/whitneyland/agent-device/blob/6525b4f364f2463d1cd04c3254d67b686fe911ab/scripts/package-ios-simulator-runner.sh#L110-L115) rejects runners with embedded XCTest.
- The CLI help example ran on the iPhone. Its [batch result](iphone/batch.json) shows one step executed, with speech changing from First stop Button to Second stop Button. The [screen](iphone/batch.png) and [separate speech read](iphone/batch-speech.json) confirm it.

```sh
agent-device batch --steps '[{"command":"voiceover","input":{"action":"next"}}]'
```

## Changes by review thread

| Thread | Area | Disposition |
|---|---|---|
| [1](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705381) | Version coverage | Supported iPhone and iPad fixtures now declare version 27 or later. Added missing, empty, malformed and newer version cases alongside the existing pre-27 test. |
| [2](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705386) | Capability matrix | The local simulator and Limrun iOS columns now identify status, speech and navigation as supported. Activation requires physical hardware. |
| [3](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705390) | CLI help | The accessibility workflow now tells agents to reread missing or stale speech before moving focus. The standalone VoiceOver help already mentioned lag. |
| [4](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705399) | Provider test setup | Reproduced a refusal in the test provider with only an interactor. Removed the optional resolver requirement. Both provider paths now exercise speech and status. This was a test fixture defect. |
| [5](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705402) | Activation | Simulator activation now fails before the runtime inspects or binds the device. The test verifies neither step runs. |
| [6](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705405) | App targeting | The navigation test verifies that the bound app’s bundle identifier reaches the operation. |
| [7](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705411) | Display size | VoiceOver clears the cached display size before each command. A native test seeds stale dimensions and checks the reset. |
| [8](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705413) | OS eligibility | Missing and malformed OS versions no longer pass the 27+ check. Preserved the SDK-reported version when opening Limrun iPhone sessions and tested it with the fake SDK. |
| [9](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705418) | Error messages | VoiceOver reads and actions now use their own availability reasons. Android, Vega, WebDriver and Revyl no longer give keyboard-specific explanations. |
| [10](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705420) | Client docs | Added the iOS and iPadOS version, runner and physical activation requirements. |
| [11](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705422) | Client coverage | Added a client invocation to the system command table to check the command name and arguments. |
| [12](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705423) | Speech timing | The command reference now tells agents to reread speech without moving focus when a result is missing or stale. |
| [13](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705427) | Read-only classification | Added previous and activate to the shared fixture. Both are mutations. The underlying classifications were already correct. |
| [14](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705429) | Module ownership | Separated the VoiceOver operations and bindings from the keyboard contract. The keyboard contract and its tests now match the upstream base. |
| [15](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705431) | XCTest diagnostics | Compiler-dependent test declarations now report the platform and the identifiers unique to each compiler path. |
| [16](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705436) | XCTest selection | Shared method bodies are checked under both Swift compiler variants. A missing variant gets a specific error when a compiler condition requires one. |
| [17](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705440) | Swift conditions | Version arguments on noncompiler predicates now throw an error. Added cases for os, canImport and targetEnvironment. |
| [18](https://github.com/callstack/agent-device/pull/5587#discussion_r4905705445) | Copyable example | Changed the short speech example to `agent-device voiceover speech` in the same edit as the speech timing guidance. |
