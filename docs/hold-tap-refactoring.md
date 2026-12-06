# Jaan hold-tap refactoring notebook

Last updated: 2026-12-06.

## Objective and current status

Organize thumb hold-taps by functional purpose so each can be tuned independently without duplicating behaviors unnecessarily across macOS and Windows.

Phase 1 and its binding-grid formatting follow-up were committed as `d1f7d4d` with user approval. Phases 2 and 3 are complete; on 2026-12-06, the user approved their local commit with this notebook update: `tmb_num` uses `quick-tap-ms = <175>`, and `tmb_gui` omits both quick-tap and prior-idle properties. Phases 4 through 7 remain planned only and have not been authorized for implementation. The current configuration is authoritative; the Phase 1 property table below is a historical snapshot, and subsequent phase sections record later changes. Check the active keymap before future edits.

Permanent project constraints and the build workflow are recorded in [AGENTS.md](../AGENTS.md).

## Rollback reference

- Branch: `keymap-editor`.
- Local annotated tag: `pre-hold-tap-refactor-2026-12-05`.
- Tagged commit: `8dcf729466263c77ee3b694f26d81bc86f64a7a0` (`Test shorter quick-tap-ms for tmb_mrph_del`).
- The tag points to the committed state before Phase 1. It does not include the subsequent refactor, formatting, project documentation, or untracked files. It has not been pushed.

The tag can be inspected without changing files:

```sh
git show --no-patch pre-hold-tap-refactor-2026-12-05
git diff pre-hold-tap-refactor-2026-12-05 -- config/jaan.keymap
```

Do not discard working changes or restore the tagged configuration without an explicit user request. Do not commit, push, or flash without approval.

## Phase 1: structural refactoring — complete

All six definitions remain inside `config/jaan.keymap`. Every behavior property was copied exactly from its active source definition.

| Function-specific behavior | Original behavior    | Tap / hold purpose  |
| -------------------------- | -------------------- | ------------------- |
| `tmb_num`                  | `tmb_mrph_del`       | Backspace / Numbers |
| `tmb_cur`                  | `tmb_hold_preferred` | Escape / Cursor     |
| `tmb_sym`                  | `tmb_hold_preferred` | Delete / Symbols    |
| `tmb_gui`                  | `modtap`             | Tab / GUI           |
| `tmb_mac`                  | `tmb`                | Space / Macros      |
| `tmb_sht`                  | `ltl`                | Space / Shortcuts   |

### Preserved properties

All six have `compatible = "zmk,behavior-hold-tap"` and `#binding-cells = <2>`.

| Behavior  | Child bindings, hold then tap | Flavor           | Tapping term (ms) | Quick-tap (ms) | Prior-idle (ms) | `retro-tap` | Hold-trigger positions |
| --------- | ----------------------------- | ---------------- | ----------------- | -------------- | --------------- | ----------- | ---------------------- |
| `tmb_num` | `<&mo>, <&shft_bspc>`         | `hold-preferred` | 170               | 240            | Not specified   | Present     | N below                |
| `tmb_cur` | `<&mo>, <&kp>`                | `hold-preferred` | 170               | 240            | Not specified   | Present     | Not specified          |
| `tmb_sym` | `<&mo>, <&kp>`                | `hold-preferred` | 170               | 240            | Not specified   | Present     | Not specified          |
| `tmb_gui` | `<&kp>, <&kp>`                | `hold-preferred` | 170               | 240            | 170             | Absent      | Not specified          |
| `tmb_mac` | `<&mo>, <&kp>`                | `balanced`       | 170               | 240            | Not specified   | Present     | Not specified          |
| `tmb_sht` | `<&mo>, <&kp>`                | `balanced`       | 170               | 210            | 150             | Absent      | S below                |

"Not specified" means the property is absent from the definition; it does not assert a numerical default. None of the six enables `global-quick-tap` or `hold-trigger-on-release`.

Exact `hold-trigger-key-positions`, preserving order:

```text
N (tmb_num): 30 31 32 33 34 23 11 3 4 5 12 13 14 15 16 17 24 25 26 27 28 29 35 36 37 38 39 41 46 47 18 19 21 22
S (tmb_sht): 36 37 38 27 26 25 13 14 15
```

### Binding changes and retained behavior

- Updated the corresponding macOS and Windows thumb bindings to the new labels, preserving their physical positions and arguments.
- Numbers remains `&tmb_num 5 0`. Its tap child is the zero-parameter `shft_bspc` mod-morph, which sends Backspace normally and Delete with Shift; the `0` argument is intentional.
- Cursor remains layer 6, Symbols layer 4, Macros layer 8, and Shortcuts layer 10. GUI remains `LEFT_GUI` with `TAB`. Existing keycode spellings, including `ESCAPE` versus `ESC`, are preserved.
- Windows retains `&trans` at Delete/Symbols and inherits the existing macOS binding. No explicit replacement was added there.
- `tmb_mrph_del` and `modtap` were renamed in the active keymap after their references were checked. Older definitions in the inactive `custom-behaviors.dtsi` were left untouched. A commented historical macro in `jaan.keymap` still mentions `tmb_mrph_del`; it is not an active reference.
- `tmb` remains for gaming's Comma/Macros, Enter/layer 16, and Space/layer 3 bindings. `tmb_hold_preferred` remains for gaming's Delete/Symbols. They are separate from the six new behaviors so later tuning does not alter gaming.
- `hl`, `hr`, `ltl`, and `mmt` remain for other active bindings. `ltl` still serves non-thumb layer taps and the `z_shrt_gr` mod-morph. `ltr` is retained unchanged despite having no active keymap references; cleanup is deferred to Phase 7.
- The overlay, all `fake_*` definitions, `build.yaml`, `Justfile`, and external behavior implementations were unchanged. The unrelated untracked `todo.txt` was preserved.

### Verification completed on 2026-12-05

- Inspected Git status, the active keymap, the include chain, and repository references before editing. The branch was one commit ahead of `origin/keymap-editor`; the only pre-existing working-tree item was untracked `todo.txt`.
- Compared each new behavior's full property body with its original: all six matched exactly.
- Reversed the label/definition changes in memory and reconstructed the original keymap byte-for-byte.
- Reviewed the Git diff and passed `git diff --check`.
- Built both `nice_nano_v2` targets with shields `jaan_left nice_view_adapter nice_view_gem` and `jaan_right nice_view_adapter nice_view_gem` using the existing container and cached Nix environment. Both generated UF2 files successfully under `.build/`.
- Compared the baseline and rebuilt devicetrees after resolving behavior references and accounting for the refactor: all 17 layers and 816 positions were equivalent on each half; all six compiled behavior property sets, real module replacements, and Kconfig were unchanged.
- Checked file hashes: only `config/jaan.keymap` changed during Phase 1; protected files and `todo.txt` were intact.

The initial Nix environment setup reported a dependency download failure; sourcing the cached environment allowed the builds to succeed. Build warnings concerned deprecated `config/boards` and `NRF_STORE_REBOOT_TYPE_GPREGRET`; no build-configuration changes were made to address them.

These checks establish configuration equivalence and successful compilation. Hardware behavior and online-editor round-tripping have not been tested. During that validation, no commit, push, or firmware flash was performed. Creating these documentation files does not change the keymap or require a new firmware build.

## Binding-grid formatting follow-up — complete

The user requires each modified layer's complete binding grid to stay left-aligned and arranged like the physical keyboard. The permanent rule is recorded in `AGENTS.md` under "Keymap binding-grid formatting" and applies to future phases.

- Realigned all six binding rows in the affected `mac` and `windows` layers using per-layer column widths. Kept missing-key offsets, the split between halves, and thumb positions aligned with `key_location_codes.md`.
- Changed only whitespace in the keymap during this follow-up. All behavior definitions, timings, keycodes, binding arguments, binding order, and other layers remain unchanged.
- Verified all 48 binding cells per affected layer, their row membership, and shared column starts. Verified that removing whitespace from the before and after keymaps produces identical content, and reviewed the resulting diff with `git diff --check`.
- The earlier Phase 1 builds remain the firmware validation baseline; no new build is needed for this whitespace-only keymap follow-up. No commit, push, or flash was performed during that follow-up.

## Phase 2: Backspace/Numbers quick-tap — complete

Authorized and implemented on 2026-12-05. In `config/jaan.keymap`, changed only `tmb_num`'s `quick-tap-ms` from 240 to 175 ms. This shortens the tap-then-hold window by 65 ms. The tapping term remains 170 ms; `retro-tap`, flavor, hold-trigger positions, and the `shft_bspc` mod-morph are unchanged.

The shared macOS and Windows Numbers bindings use this updated behavior. No binding cells changed, so the aligned layer grids remain byte-for-byte unchanged. All other hold-taps, the gaming layer, protected files, and unrelated `todo.txt` are unchanged.

### Verification completed on 2026-12-05

- Reviewed the diff and passed `git diff --check`; the keymap diff contains exactly the one authorized property change.
- Successfully ran `devcontainer-insiders exec -- direnv exec . just build all` from the repository root. Both configured keyboard halves produced UF2 firmware files in `.build/` and the standard `firmware/` output directory.
- Compared all generated devicetree nodes and properties with the pre-change build snapshots: only `tmb_num`'s `quick-tap-ms` changed, from 240 to 175, on each half. Kconfig remained identical.
- The builds reported the same deprecation warnings for `config/boards` and `NRF_STORE_REBOOT_TYPE_GPREGRET` seen in Phase 1. The standard command used the cached dev shell successfully; the earlier Nix download workaround was not needed.
- Hardware repetition and typing feel have not been tested. When hardware testing is authorized, evaluate tap-then-hold Backspace repetition, the shorter repeat window, and Shift+Backspace producing Delete.

No commit, push, firmware flash, or later-phase tuning was performed for Phase 2.

## Phase 3: Tab/GUI restrictions — complete

Authorized and implemented on 2026-12-06. Removed `quick-tap-ms = <240>` and `require-prior-idle-ms = <170>` from `tmb_gui` in `config/jaan.keymap`. The local ZMK hold-tap schema defaults both omitted properties to `-1`, disabling their tap-forcing windows. The generated build headers confirm those effective values.

Tab/GUI keeps `flavor = "hold-preferred"`, `tapping-term-ms = <170>`, `bindings = <&kp>, <&kp>`, and `#binding-cells = <2>`. Its macOS and Windows bindings remain `&tmb_gui LEFT_GUI TAB`. A recent tap or other recent typing no longer forces this behavior into a tap through those two restrictions; ordinary hold-preferred decisions still apply.

All binding grids remain byte-for-byte unchanged. Phase 2's 175 ms Numbers quick-tap, gaming behavior, all other behaviors, protected files, `scripts/full_clean_build.sh` (including its existing logging code), and unrelated changes are preserved.

### Verification completed on 2026-12-06

- Compared the keymap with the pre-Phase 3 snapshot: exactly the two authorized property lines were removed. Reviewed the diff and passed `git diff --check`.
- Successfully ran `devcontainer-insiders exec -- direnv exec . just build all`; both configured halves produced UF2 firmware files in `.build/` and `firmware/`. The full-clean script was not run.
- Compared generated devicetrees against the pre-change build snapshots: only the two removed `tmb_gui` properties differ on each half; all other nodes and properties and both Kconfig files are unchanged.
- Verified each half's generated header resolves `quick-tap-ms` and `require-prior-idle-ms` for `tmb_gui` to `-1` and retains the 170 ms tapping term.
- Builds emitted deprecation warnings for `config/boards` and `NRF_STORE_REBOOT_TYPE_GPREGRET`, plus unused `ssd1306_driver_api` and `ssd1306_init` warnings from the SSD1306 display driver. No display or build-configuration code was changed.
- Hardware typing and modifier behavior remain untested. When hardware testing is authorized, check Tab taps and GUI holds immediately after typing and after repeated Tab taps.

No commit, push, firmware flash, logging-code changes, or Phase 4–7 tuning was performed for Phase 3.

## Remaining phases — not implemented

| Phase | Planned work                                                        | Decision still required                                                                             |
| ----- | ------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| 4     | Disable quick-tap and retro-tap for Escape/Cursor                   | Confirm the exact property changes; current quick-tap remains 240 ms and retro-tap remains enabled. |
| 5     | Independently tune Delete/Symbols repetition and retro-tap          | Timing and flag choices are not yet decided.                                                        |
| 6     | Independently tune Space/Macros and Space/Shortcuts                 | Timing and flag choices are not yet decided.                                                        |
| 7     | Final cleanup and review of gaming behaviors and unused definitions | Recheck all references and gaming requirements before any removal.                                  |

At each authorized phase, inspect the current working tree and active configuration, make the scoped change, review the diff, verify appropriately, and update this notebook. Keep parameter proposals distinct from implemented values.

## Standard build workflow

From the repository root, use the user's command:

```sh
devcontainer-insiders exec -- direnv exec . just build all
```

This preferred command was supplied after the Phase 1 builds and successfully executed for Phases 2 and 3. Continue using it for future firmware validation rather than reproducing the temporary cached-environment workaround.
