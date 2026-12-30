# Working on Bloodwire

Read the Blood skill from the 0.0.26 toolchain before editing. For a standard install, it lives at `~/.blood/toolchains/v0.0.26/share/skill/SKILL.md`. The package manifest selects the compiler version.

Keep all runtime, UI and simulation code in Blood. Preserve MIT provenance. Use local project requirements and original tests for behavior. Do not consult Logisim source, binaries, assets or documentation.

Run `blood test`, `pnpm lint` and `blood build -o out/Bloodwire` after changes. Use `--render` and the headless scene tests to check interaction changes. Include a compact viewport in visual checks.
