<div align="center">

# 🖥️ VGA Controller — 800×600 @ 60 Hz

**A VESA SVGA timing controller in SystemVerilog, built as an explicit FSM + datapath and hardened to GDSII on SkyWater sky130.**

![HDL](https://img.shields.io/badge/HDL-SystemVerilog-0f4c5c?style=for-the-badge)
![Resolution](https://img.shields.io/badge/Resolution-800%C3%97600%20%4060Hz-00e5ff?style=for-the-badge)
![PDK](https://img.shields.io/badge/PDK-sky130-333?style=for-the-badge)
![Flow](https://img.shields.io/badge/Flow-RTL%E2%86%92GDSII-0d1117?style=for-the-badge)

[**🧊 View the layout in 3D**](https://gds-viewer.tinytapeout.com/?model=https://raw.githubusercontent.com/fahim-islam15/VGA_Controller/master/VGA_TOP.gds) · [**🔎 Tiny Tapeout Explorer**](https://gds-explorer.tinytapeout.com/viewer.html?gds=https://raw.githubusercontent.com/fahim-islam15/VGA_Controller/master/VGA_TOP.gds)

</div>

---

## 📖 What this is

A VGA **timing sequencer**. It walks the horizontal and vertical scan of an 800×600 @ 60 Hz display, region by region, and raises a strobe as each region ends — display, front porch, sync pulse, back porch — for both axes.

The point of the design is the *methodology*, not the pixel count: all sequencing lives in the FSM, all state lives in the datapath, and the two talk only through single-bit control and status lines. No counter is ever written from inside the state machine, and no output is left implicitly assigned.

```
            ┌──────────────────────────┐
            │         VGA_TOP          │
            │                          │
 SYS_CLOCK ─┤  ┌────────┐  ┌────────┐  ├─► DISPLAY_LOAD
VGA_ARESET ─┤  │VGA_FSM │  │ VGA_DP │  ├─► F_PORCH_LOAD
            │  │        │  │        │  ├─► SYNC_P_LOAD
            │  │ 17-st  ├─►│ H: 11b │  ├─► B_PORCH_LOAD
            │  │ Moore  │  │ V: 10b │  │
            │  │        │◄─┤ 8 cmps │  │
            │  └────────┘  └────────┘  │
            └──────────────────────────┘
               control ►      ◄ status
```

---

## 🧮 The timing numbers

Standard VESA 800×600 @ 60 Hz, 40 MHz pixel clock. Each boundary gets its own comparator in the datapath.

### Horizontal — 1056 total

| Region | Pixels | Counter hits |
|---|---|---|
| 🟩 Display | 800 | `H_EQ_800` |
| ⬜ Front porch | 40 | `H_EQ_840` |
| 🟦 Sync pulse | 128 | `H_EQ_968` |
| ⬜ Back porch | 88 | `H_EQ_1056` |

### Vertical — 628 total

| Region | Lines | Counter hits |
|---|---|---|
| 🟩 Display | 600 | `V_EQ_600` |
| ⬜ Front porch | 1 | `V_EQ_601` |
| 🟦 Sync pulse | 4 | `V_EQ_605` |
| ⬜ Back porch | 23 | `V_EQ_628` |

---

## 🔌 Top-level ports

`VGA_TOP`

| Port | Dir | Width | Description |
|---|---|---|---|
| `SYS_CLOCK` | input | 1 | Pixel clock |
| `VGA_ARESET` | input | 1 | Asynchronous reset, active high |
| `DISPLAY_LOAD` | output | 1 | Strobe at the end of a display region |
| `F_PORCH_LOAD` | output | 1 | Strobe at the end of a front porch |
| `SYNC_P_LOAD` | output | 1 | Strobe at the end of a sync pulse |
| `B_PORCH_LOAD` | output | 1 | Strobe at the end of a back porch |

`VGA_TOP` is declared with `extern module` and wired with `.*`, so the port list lives in exactly one place.

---

## 🧱 Architecture

### `VGA_PKG` — parameters

| Parameter | Value | Why |
|---|---|---|
| `H_COUNTER_WIDTH` | 11 | counts to 1056 |
| `V_COUNTER_WIDTH` | 10 | counts to 628 |
| `STATE_WIDTH` | 5 | 17 states (0–16) |

### `VGA_FSM` — control

A **Moore** machine in the three-block form: next-state logic, output logic, state register, each in its own `always` block.

- `NEXT_STATE_LOGIC` — `always_comb`, defaults to `N_STATE = P_STATE`
- `OUTPUT_LOGIC` — `always_comb`, **every output assigned a default before the case**, so there are no latches and no implicit holds
- `PRESENT_STATE_REGISTER` — `always_ff` with asynchronous reset

The 17 states alternate between *counting* states (hold while a counter runs) and *load* states (one cycle, pulse a strobe). States 1–8 run the horizontal line; 9–16 check the vertical boundaries and route back to state 1 for the next line.

Control out: `INC_H`, `INC_V`, `SCLR_H`, `SCLR_V`
Status in: the eight comparator flags

### `VGA_DP` — datapath

Two synchronous counters and eight equality comparators. Nothing else.

- `H_COUNT` — 11-bit, cleared by `SCLR_H`, advanced by `INC_H`
- `V_COUNT` — 10-bit, cleared by `SCLR_V`, advanced by `INC_V`
- Comparators are continuous `assign`s, so each boundary is a named flag feeding the FSM rather than an inline expression buried in next-state logic

---

## 📁 Repository layout

```
RTL/
  VGA_PKG.v        parameters
  VGA_FSM.v        17-state Moore control
  VGA_DATAPATH.v   counters + comparators (module VGA_DP)
  VGA_TOP.v        structural top
TB/
  VGA_TOP_TB.v     testbench
VGA_TOP.gds        final sky130 layout
```

---

## ▶️ Simulating

The design uses SystemVerilog `package`, `extern module`, `.*` and labelled blocks, so it needs a full SystemVerilog front end.

**Icarus Verilog** (12.0 or newer):

```bash
iverilog -g2012 -o vga_sim RTL/VGA_PKG.v RTL/VGA_FSM.v RTL/VGA_DATAPATH.v RTL/VGA_TOP.v TB/VGA_TOP_TB.v
vvp vga_sim
```

**Verilator** (lint only):

```bash
verilator --lint-only -sv RTL/VGA_PKG.v RTL/VGA_FSM.v RTL/VGA_DATAPATH.v RTL/VGA_TOP.v
```

The testbench reaches into the DUT with hierarchical references (`UUT.FSM.P_STATE`, `UUT.DP.H_COUNT`) so state, counters and every control and status line are visible in one waveform.

---

## 🏭 Silicon

Taken through the full RTL-to-GDSII flow on **SkyWater sky130**; `VGA_TOP.gds` is the result. Open it with either viewer link at the top of this page.

---

<div align="center">

Built by [**Fahim Islam**](https://github.com/fahim-islam15) · EEE @ AIUB
*ASM chart → RTL → testbench → GDSII*

</div>
