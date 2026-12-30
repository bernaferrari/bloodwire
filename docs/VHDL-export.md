# Exporting VHDL-2008

Choose **Export VHDL** in the project menu, or send the generated source to a file from the command line. A single file contains the circuit and its chip definitions. The exporter runs in Blood and needs no external compiler.

```sh
out/Bloodwire --vhdl --example 1 > adder.vhd
out/Bloodwire --vhdl design.bloodwire > design.vhd
out/Bloodwire --vhdl --sheet "Half adder" --example 1 > half.vhd
```

The exporter checks the circuit before producing source. Wire every required input, use matching widths at both ends, and name every tunnel. All tunnels with the same name in a sheet must have the same width. An unwired carry or borrow input defaults to zero. A pull or tunnel can have no incoming driver.

## Connecting the design

The entry entity is `top` and its architecture is `rtl`. Each reusable definition becomes a separate entity named `chip_N`. Child entities appear before their parents so the file can be analyzed in order. Repeated instances have independent storage.

- The first part on a sheet is numbered 0. A labeled input at that position might become `p0_A`. Numbers keep ports distinct even when labels are identical. The exporter keeps ASCII letters and digits and replaces runs of punctuation with a single underscore.
- A single-bit port uses `std_logic`. A bus of width W uses `std_logic_vector(W-1 downto 0)`. Bit 0 is the least significant bit.
- Top-level buttons and inputs are input ports. Outputs, probes and displays are output ports carrying the observed words. A nested chip exposes its Input and Output parts. Nested buttons retain the value in the drawing.
- A design with a clock has a shared `tick` input. With default durations, drive it low and toggle it once per step. If any clock has a custom low or high duration, each rising edge of `tick` advances every clock by one step. Initial values and phase offsets are preserved.

## Simulation and synthesis

The exporter covers the built-in catalog, including arithmetic, digital switches, transparent latches, clocked storage, initialized memories and reusable chips. It uses IEEE `std_logic_1164` and `numeric_std`. The generated hardware model omits drawing geometry, display artwork, UI actions and the separate gate-delay analysis.

A released driver produces high impedance. Conflicting drives and invalid arithmetic can produce unknown values. With unknown selector bits, generated selectors can mark more bits unknown than Bloodwire’s interactive simulator. VHDL resolves multiple drivers per bit. Bloodwire also reports circuit-level faults. Check for wiring errors before comparing waveforms.

Register initialization, large memory images, internal tri-state buses, gated clocks and feedback depend on the synthesis target. Verify the resulting timing and resource use in the target toolchain. GHDL can analyze and elaborate a generated design locally.

```sh
ghdl -a --std=08 adder.vhd
ghdl -e --std=08 top
```

Use a separate work library for each exported project, since each defines its own `top`. To rerun the exporter’s Blood tests use `blood test -k VHDL`.
