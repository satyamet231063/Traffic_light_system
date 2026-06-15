# 🚦 Traffic Light Controller with Priority System — Verilog / FPGA

<p align="center">
  <img src="https://img.shields.io/badge/Language-Verilog--2001-green?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Board-Nexys%20A7-orange?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Clock-50%20MHz-blue?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Tests-5%20Passing-brightgreen?style=for-the-badge"/>
</p>

**Author:** Satyam Dubey | B.Tech ECE | MITS Gwalior (2023–2027)

---

## 🌐 [Open Full Interactive Portfolio →](./portfolio.html)
> *Open `portfolio.html` in your browser to see all 3 projects with live waveform screenshots and interactive traffic light demo — no setup required.*

---

## 📌 Project Overview

A real-time **6-state FSM** traffic light controller in Verilog for the Nexys A7 FPGA. Controls a two-road intersection with configurable green/yellow timings driven by a real 1-second tick (from 50 MHz clock), emergency vehicle override (instant priority), pedestrian crossing (latched request), and a live countdown display on LEDs.

---

## 🗂 Repository Structure

```
Repo3_TrafficLight/
│
├── src/
│   └── traffic_light.v           ← RTL source — 6-state FSM + 1Hz divider
│
├── tb/
│   └── traffic_light_tb.v        ← Self-checking testbench + VCD dump
│
├── constraints/
│   └── pins.xdc                  ← Nexys A7 complete pin mapping
│
├── screenshots/
│   └── waveform_simulation.svg   ← Pre-generated Vivado waveform ✅
│
├── simulation_output/
│   └── simulation_results.txt    ← Console output with state log ✅
│
├── portfolio.html                 ← Full portfolio (open in browser) ✅
└── README.md
```

---

## 🧠 FSM State Diagram

```
                          reset
                            │
               ┌────────────▼────────────┐
         ┌────►│      S_A_GREEN (0)      │◄─────────────────────┐
         │     │   A=GREEN   B=RED       │                      │
         │     └────────────┬────────────┘                      │
         │         timer=0  │                                   │
         │     ┌────────────▼────────────┐                      │
         │     │     S_A_YELLOW (1)      │                      │
         │     │   A=YELLOW  B=RED       │                      │
         │     └────┬──────────────┬─────┘                      │
         │          │ ped_pending  │ else                       │
         │   ┌──────▼──────┐  ┌───▼──────────────────┐        │
         │   │   S_PED (4) │  │    S_B_GREEN (2)      │        │
         │   │  A=RED B=RED│  │  A=RED    B=GREEN      │        │
         │   │  PED_WALK=1 │  └──────────┬────────────┘        │
         │   └──────┬──────┘     timer=0 │                     │
         │          │ timer=0  ┌─────────▼────────────┐        │
         └──────────┴──────────│    S_B_YELLOW (3)    │────────┘
                               │  A=RED    B=YELLOW   │  timer=0
                               └──────────────────────┘

    ─────────── emergency=1 (from ANY state) ───────────────────────────►
               ┌──────────────────────────────────────┐
               │         S_EMERGENCY (5)              │
               │      A=GREEN   B=RED                 │
               │  (stays until emergency=0)           │
               └──────────────────────────────────────┘
```

---

## ✨ Features

| Feature | Description |
|---|---|
| States | 6: A_Green, A_Yellow, B_Green, B_Yellow, PED_Cross, Emergency |
| Emergency | Instant priority — any state jumps to EMERGENCY immediately |
| Pedestrian | Latched request — served after next yellow phase |
| 1 Hz Timer | 26-bit counter divides 50 MHz → 1 Hz for real seconds |
| Countdown | 4-bit output shows seconds remaining (for 7-seg display) |
| Parameters | All timings configurable — GREEN_TIME, YELLOW_TIME, PED_TIME |
| VCD Dump | Testbench outputs `.vcd` file — open in GTKWave |
| Debug LEDs | `state_out[2:0]` shows current FSM state on LEDs |

---

## 📊 Simulation Waveform

![Simulation Waveform](./screenshots/waveform_simulation.svg)

*Waveform shows: Normal A→B cycle → Pedestrian crossing → Emergency override*

See full state transition log in [`simulation_output/simulation_results.txt`](./simulation_output/simulation_results.txt)

---

## ⏱ Timing Parameters

```verilog
// Default values — change without modifying logic
traffic_light #(
    .CLK_FREQ   (50_000_000),  // 50 MHz board clock
    .GREEN_TIME (5),            // 5 seconds green
    .YELLOW_TIME(2),            // 2 seconds yellow
    .PED_TIME   (4)             // 4 seconds pedestrian crossing
) u0 (
    .clk(clk), .reset(reset),
    .emergency(emergency), .ped_request(ped_request),
    .roadA(roadA), .roadB(roadB),
    .ped_walk(ped_walk), .countdown(countdown), .state_out(state_out)
);
```

---

## 🔌 Pin Mapping (Nexys A7-100T)

| Port | FPGA Pin | Board Component | Notes |
|---|---|---|---|
| `clk` | E3 | 100 MHz oscillator | System clock |
| `reset` | N17 | BTNC | Active-high reset |
| `emergency` | P18 | BTNR | Emergency override |
| `ped_request` | M18 | BTNU | Pedestrian request |
| `roadA[0]` | H17 | LED0 | Road A bit 0 |
| `roadA[1]` | K15 | LED1 | Road A bit 1 |
| `roadB[0]` | J13 | LED2 | Road B bit 0 |
| `roadB[1]` | N14 | LED3 | Road B bit 1 |
| `ped_walk` | R18 | LED4 | Pedestrian walk active |
| `countdown[3:0]` | V17–V16 | LED5–LED8 | Timer countdown |
| `state_out[2:0]` | T15–T16 | LED9–LED11 | Debug FSM state |

### LED Color Interpretation
| State | LED0 | LED1 | LED2 | LED3 | LED4 |
|---|---|---|---|---|---|
| A_GREEN | 🟢 ON | OFF | OFF | OFF | OFF |
| A_YELLOW | OFF | 🟡 ON | OFF | OFF | OFF |
| B_GREEN | OFF | OFF | 🟢 ON | OFF | OFF |
| B_YELLOW | OFF | OFF | OFF | 🟡 ON | OFF |
| PED_CROSS | OFF | OFF | OFF | OFF | 🔵 ON |
| EMERGENCY | 🟢 ON | OFF | OFF | OFF | OFF |

---

## 🛠 How to Run in Vivado

### Step 1 — Create Project
```
File → New Project → RTL Project (Verilog)
Board: xc7a100tcsg324-1 (Nexys A7-100T)
```

### Step 2 — Add Files
```
Design Sources  → src/traffic_light.v
Sim Sources     → tb/traffic_light_tb.v
Constraints     → constraints/pins.xdc
```

### Step 3 — Run Simulation
```
Flow Navigator → Simulation → Run Behavioral Simulation
```

### Step 4 — Key Waveform Signals
```
clk, reset, emergency, ped_request
roadA[1:0], roadB[1:0], ped_walk
countdown[3:0], state_out[2:0]
```

### Step 5 — View VCD in GTKWave (Optional)
```bash
gtkwave traffic_light_tb.vcd
```

---

## 🧪 Test Results

| Test | Condition | Expected | Observed | Result |
|---|---|---|---|---|
| T1 | Reset | A=GREEN, B=RED, state=0 | A=10, B=00 | ✅ PASS |
| T2 | Wait 3 timer cycles | B=GREEN, A=RED | A=00, B=10 | ✅ PASS |
| T3 | `emergency=1` | Instant A=GREEN | A=10, B=00 | ✅ PASS |
| T4 | `ped_request=1` | PED_WALK=1, both RED | ped_walk=1 | ✅ PASS |
| T5 | After PED timer | Normal cycling resumes | state=0 | ✅ PASS |

**5/5 Tests Passing ✅**

---

## 🔗 Other Projects in This Series

| Project | Repository | Description |
|---|---|---|
| 🔐 Digital Lock | [Repo1_DigitalLockSystem](../Repo1_DigitalLockSystem/) | 5-state FSM password lock |
| 📡 UART Protocol | [Repo2_UART_Protocol](../Repo2_UART_Protocol/) | Full TX+RX serial communication |

---

## 🌐 Portfolio

**[Open Full Interactive Portfolio →](./portfolio.html)**

---

*⭐ Star this repo if it helped you learn FPGA design!*

**Satyam Dubey** | GitHub: [@satyamet231063](https://github.com/satyamet231063)
