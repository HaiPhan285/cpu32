# CPU32 command line guide

Run the commands from the repository root. Reuse the same Bash session so the variables below stay set.

```bash
cd ~/design_semi
CPU=projects/cpu32
OUT="$PWD/build/cpu32"
mkdir -p "$OUT"
rtl=("$CPU"/rtl/*/*.v)
rtl_list="${rtl[*]}"
```

## 1. Compile, simulate, and view waveforms

Create a small demo testbench in the build folder. The CPU reset is active low. The demo ROM executes NOPs until address 5, where it issues HALT.

```bash
cat > "$OUT/cpu32_tb.v" <<'VERILOG'
`timescale 1ns/1ps
module cpu32_tb;
    reg clk = 0;
    reg rst = 0;
    wire [7:0] pc;
    wire halted;

    cpu32 dut(.clk(clk), .rst(rst), .pc(pc), .halted(halted));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("cpu32.vcd");
        $dumpvars(0, cpu32_tb);
        $monitor("%0t pc=%0d halted=%b", $time, pc, halted);
        @(negedge clk);
        rst = 1;
        repeat (8) @(negedge clk);
        $finish;
    end
endmodule
VERILOG

iverilog -s cpu32_tb -o "$OUT/cpu32_sim" "${rtl[@]}" "$OUT/cpu32_tb.v" &&
(cd "$OUT" && vvp ./cpu32_sim) &&
gtkwave "$OUT/cpu32.vcd"
```

In GTKWave, add `clk`, `rst`, `pc`, and `halted`. Look for `halted = 1` and `pc = 5` for the final cycles.

## 2. Lint with Verilator

```bash
verilator --lint-only --top-module cpu32 "${rtl[@]}"
```

## 3. Draw the CPU block diagram with Yosys and Graphviz

```bash
yosys -p "read_verilog $rtl_list; hierarchy -check -top cpu32; show -format svg -prefix \"$OUT/cpu32-blocks\" cpu32"
```

Open the SVG from WSL in Windows.

```bash
explorer.exe "$(wslpath -w "$OUT/cpu32-blocks.svg")"
```

For the interactive Xdot viewer, use `show cpu32` in place of `show -format svg -prefix ... cpu32`.

## 4. Draw gate symbols with NetlistSVG

Render the CPU32 instruction decoder on its own. NetlistSVG hit a stack limit on the flattened CPU, which had more than 11,000 cells.

```bash
yosys -p "read_verilog $CPU/rtl/control/decoder.v; synth -top decoder -noabc; write_json \"$OUT/cpu32-decoder.json\"" &&
netlistsvg "$OUT/cpu32-decoder.json" -o "$OUT/cpu32-decoder.svg" &&
explorer.exe "$(wslpath -w "$OUT/cpu32-decoder.svg")"
```

For AND, OR, and XOR symbols from the project's full adder, run the following.

```bash
yosys -p "read_verilog $CPU/rtl/arithmetic/half_adder.v $CPU/rtl/arithmetic/full_adder.v; synth -top full_adder -flatten -noabc; select -module full_adder; delete t:\$scopeinfo; write_json \"$OUT/full-adder.json\"" &&
netlistsvg "$OUT/full-adder.json" -o "$OUT/full-adder.svg" &&
explorer.exe "$(wslpath -w "$OUT/full-adder.svg")"
```

## 5. Set up the SKY130 PDK and find transistor models

Set `PDK_ROOT` to the directory containing `sky130A` if your installation uses a different path.

```bash
export PDK_ROOT="${PDK_ROOT:-$HOME/.volare}"
export PDK=sky130A
PDK_PATH="$PDK_ROOT/$PDK"
ls "$PDK_PATH"
find "$PDK_PATH/libs.ref/sky130_fd_sc_hd" -name '*.spice'
```

## 6. Map CPU32 to SKY130 standard cells

```bash
LIB="$PDK_PATH/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

yosys -p "
read_verilog $rtl_list;
synth -top cpu32 -flatten -noabc;
dfflibmap -liberty \"$LIB\";
abc -liberty \"$LIB\";
clean;
write_verilog -noattr \"$OUT/cpu32_mapped.v\";
write_json \"$OUT/cpu32_mapped.json\";
stat -liberty \"$LIB\"
"

less "$OUT/cpu32_mapped.v"
```

## 7. Run OpenLane on CPU32

Generate an OpenLane config in the build folder. The 20 ns clock period is a starting target. Check the resulting timing reports to see whether it is met.

```bash
python3 - "$OUT/config.json" "${rtl[@]}" <<'PYTHON'
import json
import sys
from pathlib import Path

config_path = Path(sys.argv[1])
config = {
    "DESIGN_NAME": "cpu32",
    "VERILOG_FILES": [str(Path(file).resolve()) for file in sys.argv[2:]],
    "CLOCK_PORT": "clk",
    "CLOCK_PERIOD": 20
}
config_path.write_text(json.dumps(config, indent=4) + "\n")
PYTHON

nix develop ./tools/openlane2 --command openlane \
  "$OUT/config.json" --pdk-root "$PDK_ROOT" --pdk "$PDK"
```

To enter the Nix environment for multiple commands, run `nix develop ./tools/openlane2`. Run `exit` to leave it.

## 8. Find and view the physical layout

After a successful CPU32 OpenLane run, list the final output files.

```bash
find "$OUT/runs" -type f -path '*/final/*' | sort
```

Open the latest available CPU32 GDS in KLayout.

```bash
GDS=$(find "$OUT/runs" -path '*/final/*' -name 'cpu32.gds' | sort | tail -n 1)
[ -n "$GDS" ] && nix develop ./tools/openlane2 --command klayout "$GDS"
```

Open the OpenDB database in OpenROAD to inspect placement and routing.

```bash
ODB=$(find "$OUT/runs" -path '*/final/*' -name 'cpu32.odb' | sort | tail -n 1)
if [ -n "$ODB" ]; then
    printf 'read_db {%s}\n' "$ODB" > "$OUT/view_layout.tcl"
    nix develop ./tools/openlane2 --command openroad -gui "$OUT/view_layout.tcl"
fi
```

To open the bundled `spm` layout from an earlier run, use this command.

```bash
GDS=$(find spm/runs -path '*/final/*' -name 'spm.gds' | sort | tail -n 1)
[ -n "$GDS" ] && nix develop ./tools/openlane2 --command klayout "$GDS"
```

## 9. Open the transistor tools

**Magic** opens the SKY130 layout editor.

```bash
magic -rcfile "$PDK_PATH/libs.tech/magic/sky130A.magicrc"
```

**Netgen** opens the layout versus schematic tool.

```bash
netgen-lvs
# Or use the binary in the OpenLane environment:
nix develop ./tools/openlane2 --command netgen
```

**Xschem** opens the transistor schematic editor.

```bash
xschem --rcfile "$PDK_PATH/libs.tech/xschem/xschemrc"
```

**Ngspice** opens the circuit simulator. To load a SPICE deck, pass its path as the first argument.

```bash
ngspice
```

**Schemdraw** draws circuit illustrations in Python. Check that the package imports.

```bash
python3 -c 'import schemdraw; print(schemdraw.__version__)'
```
