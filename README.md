# Reproducing the simulator run

Build commit `ef1888e97b5e19915098105d86362ace3d5910b7` following the repository setup instructions. Run `pnpm build`, build the iOS XCTest runner and install the matching replay plugin if needed. Use a clean daemon and a dedicated iOS 27 simulator named `VoiceOver PR 3a` to match the recorded context. This example assumes an Apple silicon Mac with Xcode 27. The fixture is in this archive only.

From the repository root, set `PROOF` to this extracted evidence directory and `UDID` to your dedicated simulator. Turn on VoiceOver under Settings > Accessibility using the Control and Option modifier. Dismiss the introductory prompt if it appears.

```sh
zsh "$PROOF/fixture/build.zsh"
xcrun simctl install "$UDID" "$PROOF/fixture/VoiceOverFixture.app"
export AGENT_DEVICE_STATE_DIR="$(mktemp -d)"
function reviewDevice { node bin/agent-device.mjs "$@" --session nav-proof-sim --json; }
reviewDevice open com.whitneyland.agentdevice.voiceoverfixture --platform ios --udid "$UDID" --save-script "$AGENT_DEVICE_STATE_DIR/nav.ad"
reviewDevice voiceover status
reviewDevice voiceover speech
reviewDevice voiceover next
reviewDevice voiceover speech
reviewDevice voiceover previous
reviewDevice voiceover speech
reviewDevice wait 'label="First stop"' 6000
reviewDevice session save-script "$AGENT_DEVICE_STATE_DIR/nav.ad"
reviewDevice replay "$AGENT_DEVICE_STATE_DIR/nav.ad"
reviewDevice close --platform ios --udid "$UDID"
node bin/agent-device.mjs daemon stop --state-dir "$AGENT_DEVICE_STATE_DIR" --clean
```

Observe the counter and focus outline before and after each move. Compare them with the screenshots. For a prompt, move to Request notifications and double-tap it. For the background case, bring Settings forward without changing the CLI session. The final wait records a stable landmark required by the script writer. It does not test VoiceOver focus.

For a physical device, build and sign the Swift source for iOS with your development profile and use the matching application identifier. Run `voiceover activate` with Second stop focused and verify exactly one activation. The simulator build script does not provision devices. Return VoiceOver to its initial state and uninstall the fixture when finished.

## Files

The simulator folder includes the original script, direct CLI responses, structured MCP results and screenshots. The iPad and iPhone folders include the CLI responses and original captures in the device's native orientation. The iPad activation script excerpt excludes screenshot paths and the private device name. Error JSON retains the code, message, hint and relevant details. Host logs, request IDs, unrelated session data, signing files and device identifiers are omitted. The receipt extract preserves the commit, the list of checks and reported results. Counts for related and unit tests overlap.
