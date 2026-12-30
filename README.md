# Fully Adaptive Minimal Routing Network-on-Chip (NoC)

A parameterized 4×4 mesh Network-on-Chip designed in Verilog HDL,
featuring fully adaptive minimal routing, dual virtual channels,
XY escape routing, credit-based flow control, round-robin arbitration,
and crossbar switching.

## Overview

This project implements a scalable packet-switched on-chip communication
network for multicore processors, GPUs, AI accelerators, and
System-on-Chip (SoC) architectures.

The network consists of 16 interconnected routers arranged in a 2D mesh
topology. Each router dynamically selects eligible minimal routing
directions based on downstream virtual channel availability.

A dedicated escape virtual channel using deterministic XY routing
provides a mechanism for avoiding cyclic routing dependencies.

## Key Features

- Parameterized 2D mesh topology
- 16 interconnected routers in the default configuration
- Five-port router architecture
- Fully adaptive minimal routing
- Deterministic XY escape routing
- Wormhole packet switching
- Two virtual channels per physical port
- Per-VC input FIFO buffering
- Credit-based flow control
- Round-robin virtual channel allocation
- Two-stage round-robin switch allocation
- 10-input, 5-output crossbar switch
- Packet-level virtual channel reservation
- Flit-level switch arbitration
- Adaptive-to-escape virtual channel transition
- Synthesizable modular RTL architecture
- Self-checking functional testbench

## Architecture Specifications

| Parameter | Configuration |
|---|---|
| HDL | Verilog |
| Network topology | 2D Mesh |
| Mesh dimensions | 4 × 4 |
| Number of routers | 16 |
| Physical ports per router | 5 |
| Virtual channels per port | 2 |
| Input FIFOs per router | 10 |
| FIFO depth | 4 flits |
| Flit width | 32 bits |
| Routing algorithm | Fully Adaptive Minimal |
| Escape routing | XY Routing |
| Switching technique | Wormhole Switching |
| Flow control | Credit-Based |
| Arbitration | Round-Robin |
| Crossbar configuration | 10 × 5 |
| Clocking | Synchronous |

## Network Topology

```text
 R00 <---> R10 <---> R20 <---> R30
  ^         ^         ^         ^
  |         |         |         |
  v         v         v         v
 R01 <---> R11 <---> R21 <---> R31
  ^         ^         ^         ^
  |         |         |         |
  v         v         v         v
 R02 <---> R12 <---> R22 <---> R32
  ^         ^         ^         ^
  |         |         |         |
  v         v         v         v
 R03 <---> R13 <---> R23 <---> R33
```

Each router contains five physical ports:

| Port | Encoding |
|---|---|
| NORTH | 0 |
| SOUTH | 1 |
| EAST | 2 |
| WEST | 3 |
| LOCAL | 4 |

The LOCAL port connects the router to an external processing element.

## Router Microarchitecture

```mermaid
flowchart LR
    A[Incoming Flits] --> B[Input Ports]
    B --> C[VC FIFOs]
    C --> D[Routing Computation]
    D --> E[VC Allocator]
    E --> F[VC Controllers]
    F --> G[Switch Allocator]
    G --> H[Crossbar Switch]
    C --> H
    H --> I[Output Ports]
    I --> J[Downstream Routers]
    I --> K[Credit Counters]
    K --> E
    K --> G
```

The router architecture consists of five major functional components:

1. Input buffering and routing computation
2. Virtual channel allocation
3. Switch allocation
4. Crossbar switching
5. Output credit management

## Routing Algorithm

### Fully Adaptive Minimal Routing

The adaptive routing module determines all directions that reduce
the Manhattan distance between the current router and the destination.

For example, if the current router is at (1,1) and the destination
is at (3,0), both NORTH and EAST are valid minimal directions.

The routing logic evaluates:

- Valid minimal directions
- Downstream adaptive VC availability
- Available credits
- Deterministic tie-breaking between equally eligible directions

Only minimal routing paths are permitted.

### XY Escape Routing

Each physical port contains two virtual channels:

| Virtual Channel | Function |
|---|---|
| VC0 | Deterministic XY escape channel |
| VC1 | Fully adaptive minimal channel |

VC1 packets can transition to VC0 when no eligible adaptive
virtual channel is available.

Once a packet enters VC0, it cannot transition back to VC1.

```text
Adaptive VC1 -----> Adaptive VC1
      |
      v
Escape VC0 -------> Escape VC0
```

This separation is intended to provide a deadlock-avoidance mechanism
through an acyclic escape routing path.

## Flit Structure

Each flit is 32 bits wide.

| Bit Range | Field |
|---|---|
| [31:30] | Flit type |
| [29:28] | Destination X coordinate |
| [27:26] | Destination Y coordinate |
| [25:24] | Source X coordinate |
| [23:22] | Source Y coordinate |
| [21:0] | Payload |

### Flit Types

| Encoding | Type | Description |
|---|---|---|
| 00 | HEAD | First flit of a packet |
| 01 | BODY | Intermediate payload flit |
| 10 | TAIL | Final flit of a packet |
| 11 | HEAD_TAIL | Single-flit packet |

The HEAD flit initiates virtual channel allocation.
Subsequent BODY and TAIL flits follow the allocated virtual channel.

The downstream virtual channel becomes available again after
the TAIL or HEAD_TAIL flit is consumed by its receiving buffer.

## Virtual Channel Allocation

The VC allocator assigns an available downstream virtual channel
to each requesting input VC.

Its operations include:

- Evaluating valid minimal directions
- Checking downstream VC availability
- Checking available buffer credits
- Selecting an adaptive or escape virtual channel
- Resolving competing VC requests through round-robin arbitration
- Maintaining downstream VC reservation state
- Processing VC release signals

Each downstream virtual channel has a dedicated round-robin arbiter.

## Switch Allocation

Switch allocation is performed independently for individual flits
using a two-stage arbitration mechanism.

### Stage 1: Input Arbitration

Each physical input port selects one of its two eligible virtual
channels through round-robin arbitration.

### Stage 2: Output Arbitration

Each physical output port selects one requesting physical input.

This ensures that:

- At most one VC transmits from each physical input per cycle.
- At most one flit is delivered to each physical output per cycle.
- A flit cannot be transmitted without downstream buffer credit.

The switch allocator generates the final switch grants and
crossbar selection signals.

## Credit-Based Flow Control

Each downstream virtual channel has an independent credit counter.

The credit counter represents the number of available buffer entries
in the corresponding downstream input FIFO.

- Initial credit count equals FIFO depth.
- Credit count decreases when a flit is transmitted.
- Credit count increases when a downstream credit is returned.
- Transmission is blocked when the credit count reaches zero.

This mechanism prevents downstream FIFO overflow under the
assumed credit protocol.

## RTL Module Hierarchy

```text
mesh_top
└── noc_router × 16
    ├── input_port × 5
    │   ├── sync_fifo × 2
    │   ├── vc_controller × 2
    │   ├── xy_routing × 2
    │   └── adaptive_routing
    │
    ├── vc_allocator
    │   ├── congestion_selector × 5
    │   └── round_robin_arbiter × 10
    │
    ├── switch_allocator
    │   ├── Input round_robin_arbiter × 5
    │   └── Output round_robin_arbiter × 5
    │
    ├── crossbar_switch
    │
    └── output_port × 5
        └── credit_counter × 2
```

## RTL Modules

| Module | Function |
|---|---|
| `sync_fifo.v` | Virtual channel input buffering |
| `round_robin_arbiter.v` | Fair request arbitration |
| `xy_routing.v` | Deterministic escape routing |
| `adaptive_routing.v` | Minimal direction computation |
| `congestion_selector.v` | Eligible adaptive direction selection |
| `credit_counter.v` | Downstream buffer credit management |
| `vc_controller.v` | Packet-level VC state management |
| `vc_allocator.v` | Downstream VC allocation and reservation |
| `switch_allocator.v` | Flit-level crossbar arbitration |
| `input_port.v` | Input buffering and routing integration |
| `output_port.v` | Output forwarding and credit management |
| `crossbar_switch.v` | Flit switching between router ports |
| `noc_router.v` | Single-router integration |
| `mesh_top.v` | Complete mesh network integration |

## Repository Structure

Suggested repository organization:

```text
Adaptive-NoC/
├── RTL/
│   ├── sync_fifo.v
│   ├── round_robin_arbiter.v
│   ├── xy_routing.v
│   ├── adaptive_routing.v
│   ├── congestion_selector.v
│   ├── credit_counter.v
│   ├── vc_controller.v
│   ├── vc_allocator.v
│   ├── switch_allocator.v
│   ├── input_port.v
│   ├── output_port.v
│   ├── crossbar_switch.v
│   ├── noc_router.v
│   └── mesh_top.v
├── Testbench/
│   └── noc_router_tb.v
└── README.md
```

## Functional Verification

A self-checking testbench is provided for individual router
verification.

The testbench automatically checks:

- Flit data integrity
- Correct output direction
- Correct downstream virtual channel
- Packet ordering
- Duplicate and missing flits
- Credit return accuracy
- Virtual channel release accuracy
- Transmission timeouts

### Directed Test Cases

| Test | Description |
|---|---|
| 1 | Local packet delivery |
| 2 | NORTH routing |
| 3 | SOUTH routing |
| 4 | EAST routing |
| 5 | WEST routing |
| 6 | Fully adaptive minimal routing |
| 7 | Multi-flit packet transmission and ordering |
| 8 | Multiple inputs competing for the same output |
| 9 | Independent output-port transmissions |
| 10 | Credit exhaustion and recovery |
| 11 | Virtual channel reservation and release |
| 12 | Adaptive routing with an occupied downstream VC |
| 13 | Adaptive-to-escape VC fallback |

Each test independently reports PASSED or FAILED, followed by
an overall verification summary.

## Simulation Instructions

### Using AMD Xilinx Vivado

1. Create a new RTL project.
2. Add all Verilog RTL files to Design Sources.
3. Add `noc_router_tb.v` to Simulation Sources.
4. Set `noc_router_tb` as the simulation top module.
5. Run Behavioral Simulation.
6. Execute the following command in the Tcl console:

```tcl
run all
```

The testbench automatically terminates after completing all
directed test cases.

For synthesis of the complete network, set `mesh_top` as the
design top module.

## Design Trade-offs

The current architecture prioritizes modularity, deterministic
behavior, and low-complexity arbitration.

- Adaptive routing decisions primarily depend on downstream VC
  availability.
- Deterministic tie-breaking is used when multiple minimal
  directions have equal credits.
- Aggregate buffer occupancy estimation is intentionally omitted
  to avoid additional congestion estimation hardware.
- Two-stage input-first switch arbitration simplifies the
  allocator architecture, although it may not achieve maximum
  crossbar utilization under every traffic pattern.

## Future Enhancements

- Network-wide self-checking mesh verification
- Randomized traffic generation
- Uniform random, hotspot, and transpose traffic patterns
- Average and maximum packet latency measurement
- Network throughput and saturation analysis
- Aggregate credit-based congestion estimation
- Formal deadlock and starvation verification
- Pipelined router architecture
- FPGA synthesis and timing optimization
- Comparison with deterministic XY routing
- Performance, power, and area analysis

## Applications

- Multicore processor interconnects
- GPU communication architectures
- AI and machine learning accelerators
- Many-core computing systems
- System-on-Chip communication networks
- Hardware accelerator interconnects

## Tools and Technologies

- Verilog HDL
- AMD Xilinx Vivado
- RTL Design
- Functional Verification
- Computer Architecture
- Digital VLSI Design

## Author

**Pulkit Indoriya**

B.Tech, Electronics and Communication Engineering  
Indian Institute of Technology Guwahati

Interests: RTL Design, Digital VLSI, Computer Architecture,
and Hardware Accelerators.
