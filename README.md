# DE0 digital system homework

VHDL projects for the Terasic DE0 (Cyclone III EP3C16F484C6), pins from the course pin sheet. Each project folder contains the source, a Quartus II 13.1 project (`.qpf`), and the compiled `output_files/*.sof`.

To run on the board: Quartus **Tools > Programmer**, Hardware Setup = USB-Blaster, Mode = JTAG, Add File = the `.sof`, tick Program/Configure, Start. To rebuild, open the `.qpf` and press Start Compilation.

| Folder | Project | Description |
|---|---|---|
| `HW5/BCDcnt` | 4-digit BCD up/down counter | 0000 ~ 9999, 100 Hz. BUTTON0 = reset, SW0 = up/down |
| `HW6/PingPong` | Table tennis on 10 LEDs | 3 points per game, best of 3 games, the winner stays. BUTTON2 = player A (left), BUTTON0 = player B (right), SW0 = reset |
| `HW7/SumSW` | 1 + 2 + ... + n | n = SW9 ~ SW0 (0 ~ 1023). BUTTON0 = show the result at once, BUTTON1 = single step, hold BUTTON2 = digits above the thousands |
| `HW8/twoboard` | Two-board table tennis, no scoring | Same program on both boards. SW9 down = left (BUTTON2), up = right (BUTTON0), SW0 = reset. GPIO 1: pin 4 <-> other pin 2, pin 16 <-> other pin 6 (both directions), pin 12 <-> pin 12 (GND) |
| `HW9/MIPS_count` | MIPS: count each digit of the student ID | Counts 0~9 of 01381046 into data memory Mem[10]~Mem[19]. SW3~SW0 = digit d, HEX3~2 = d, HEX1~0 = count. SW9 up = run, down = step with BUTTON2, BUTTON0 = reset |
| `HW10/MIPS_light` | MIPS traffic light with new `outtoled` instruction | Green (LEDG2~0) 5 s, yellow (LEDG6~3) blinks 3 times, red (LEDG9~7) 5 s; HEX shows the countdown. `outtoled rt` (opcode 111011) writes rt(9~0) to LEDG. SW9 up = run, down = step with BUTTON2, BUTTON0 = reset |

Each project has a self-checking ModelSim testbench in `sim/`.
