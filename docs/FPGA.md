# FPGA projects

Open **Full adder**. Choose **Project → FPGA export** and pick a board. Each row connects one bit to a physical pin. Use the arrows to move a signal. Choosing an occupied pad swaps the two assignments. Changing boards rebuilds the mapping. Save the ZIP and extract it into an empty directory.

![Full adder with three mapped input bits and two mapped outputs](images/fpga.png)

The project includes the selected sheet and its dependencies in `source.bloodwire`, a hierarchical Verilog description in `design.v`, physical constraints and a `README.txt` listing the selected pins. Use `board` as the top module. The full adder has three inputs and two outputs. All three inputs high should turn both Sum and Cout on.

## Board selection

- **iCEBreaker** uses the UP5K in SG48, with the button and LED section connected to PMOD2. The preset exposes four buttons and seven lights. The wrapper accounts for active-low onboard LEDs and the user button. The oscillator runs at 12 MHz. Compare your wiring with the [Amaranth board description](https://github.com/amaranth-lang/amaranth-boards/blob/main/amaranth_boards/icebreaker.py) and [LiteX platform definition](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/icebreaker.py).
- **Basys 3** targets revision B. The preset maps 16 switches, five buttons, 16 LEDs and the 100 MHz oscillator. Check your board against the [Digilent master constraints](https://github.com/Digilent/digilent-xdc/blob/master/Basys-3-Master.xdc).

A bus uses consecutive locations starting at bit zero. Every top-level output, indicator and probe consumes pins. If the design is too large, export a smaller sheet or remove debug displays. The exporter rejects unsupported electrical configurations, including internal tri-state switches. For a clocked design, select the simulation rate in the panel. The wrapper divides the oscillator to drive the shared tick input. A default clock completes one period per displayed cycle. A custom period of N ticks completes 2 × that rate divided by N cycles per second.

## Build outside Bloodwire

The app writes files locally. Generating bitstreams requires separate tools. No programming or device access occurs during export.

```sh
./out/Bloodwire --fpga icebreaker --example 1 > adder.zip
unzip adder.zip -d adder
cd adder
yosys -p 'read_verilog design.v; synth_ice40 -top board -json routed.json'
nextpnr-ice40 --up5k --package sg48 --freq 12 --json routed.json --pcf pins.pcf --asc board.asc
icepack board.asc board.bin
```

The iCE40 flow uses [nextpnr](https://github.com/YosysHQ/nextpnr) for placement and routing. For Basys 3, import `design.v` and `pins.xdc` into the matching Vivado board project and select `board` as the top module. Review placement, initialization, I/O voltage, generated clocks and timing before using any device. Physical switches are asynchronous and the wrapper does not debounce or synchronize them.

## Local validation

Yosys, nextpnr-ice40 and icepack produced bitstreams for Half adder, Full adder, Light chaser and Color wheel. The Basys 3 export of Four-bit ALU passed Yosys synthesis for the 7-series family. These checks cover generation and tool acceptance. Vivado implementation, board programming and physical operation have not been tested.
