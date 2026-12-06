# Jaan ZMK project instructions

## Before making changes

- Inspect Git status and the relevant configuration and repository references. Preserve unrelated tracked and untracked changes.
- Treat the current repository configuration as authoritative. Do not substitute timing values from earlier conversations or planned future phases.
- Read `docs/hold-tap-refactoring.md` before hold-tap work. Implement only the phase the user has authorized; later phases require a new instruction.
- Do not commit, push, or flash firmware without explicit user approval for that action. A build request does not authorize any of these actions.

## Keymap editor and build architecture

- Keep custom hold-tap definitions in `config/jaan.keymap` for compatibility with the online keymap editor.
- The editor cannot edit external module behaviors such as tri-state and auto-layer. The `fake_*` definitions in `jaan.keymap` are intentional editor placeholders.
- At build time, `config/real-behaviors.overlay` replaces selected placeholders with real module behaviors using the same labels. Preserve this mechanism and its build integration.
- Unless the user explicitly authorizes changes to them, do not modify `config/real-behaviors.overlay`, any `fake_*` definitions, `build.yaml`, `Justfile`, or external module behavior implementations.
- `config/custom-behaviors.dtsi` contains older definitions, but its include in `jaan.keymap` is commented out. Verify the active include chain before using any external definition as a source of truth.

## Hold-tap changes

- Separate behaviors by functional purpose so they can be tuned independently. Reuse the same function-specific behavior across operating-system layers when its purpose and settings match.
- For structural refactoring, copy every source behavior property exactly, including child bindings, boolean flags, timing parameters, prior-idle restrictions, and hold-trigger positions.
- Preserve physical key positions, layer indices, keycodes, transparent-layer inheritance, mod-morph behavior, and gaming behavior unless the user explicitly requests a functional change.
- Check all repository references before removing a definition. Retain shared behaviors wherever they are still needed; defer unrelated cleanup to the authorized cleanup phase.

## Keymap binding-grid formatting

- Whenever a layer's bindings change, realign its entire `bindings = < ... >;` section, not just the edited line. Apply this to every affected layer, including future phases.
- Keep binding cells left-aligned within columns and keep the grid itself left-aligned at column zero, matching the existing keymap style. Use spaces, not tabs.
- Preserve the six physical rows and their missing-key offsets. The following grid gives the key-position indices; blanks represent physical gaps, not extra bindings:

```text
          0   1   2        3   4   5
  6   7   8   9  10  11   12  13  14  15  16  17
 18  19  20  21  22  23   24  25  26  27  28  29
     30  31  32  33  34   35  36  37  38  39
                     40   41
             42  43  44   45  46  47
```

- Compute each column's width from its longest full binding in that layer, including the behavior label and all arguments. Align every occupied cell in a column to the same starting character. Use two spaces between columns and four between the keyboard halves.
- Preserve binding order, keycodes, layer arguments, row membership, and transparent bindings. Verify that formatting changes only whitespace. Leave unaffected layers alone to keep Git history readable.

## Build and verification

Run the user's standard build command from the repository root when firmware validation is appropriate:

```sh
devcontainer-insiders exec -- direnv exec . just build all
```

- Prefer this existing devcontainer workflow over setting up a new toolchain or changing the build configuration.
- Review the final diff and run `git diff --check`. For structural changes, verify that behavior properties and binding arguments are equivalent and that protected files and unrelated changes are intact.
- Build both configured keyboard halves when practical. Distinguish successful compilation from hardware testing and online-editor round-trip testing.
- Report verification results and material warnings or limitations. After each completed phase, update `docs/hold-tap-refactoring.md` with changes, parameter decisions, checks, and remaining work.
