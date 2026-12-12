# The Microship Protocol

MSP 0.1.2 · Public beta

Copyright © 2026 Lucas Nicolás Masiero. All rights reserved.

<style>
  .sigil-chapter p > .sigil-svg:only-child {
    display: block;
    width: fit-content;
    margin-inline: auto;
  }
</style>

## 1. The engineering bridge

Electrical engineers can reason about an integrated circuit through its pinout and the conditions under which its pins operate. Those boundary definitions determine how the circuit can join a larger system. A design captures the intended connections before assembly makes them operational.

The Microship Protocol (MSP) applies this method to software engineering. A **microship**, or **mship**, exposes explicit interface contracts. Engineers can use those contracts to design a connection, check that the participants agree on the interaction, and assemble a system whose behavior follows those agreements.

![Electrical and software engineering follow parallel paths from design to assembly.](assets/engineering-bridge.svg)

| Electrical circuit engineering | Microservice engineering |
| --- | --- |
| A component's pinout identifies its connection points. | An mship's boundary identifies the interfaces it provides and requires. |
| Electrical characteristics define the conditions for a compatible connection. | Contracts define operations, inputs, outputs, failures and any guarantees needed for a compatible interaction. |
| Circuit design establishes the intended connections. | Software design establishes which parts communicate and the direction in which each interaction begins. |
| Assembly realizes the design as an operating circuit. | Assembly supplies the required implementations and establishes the runtime bindings before the service accepts traffic. |

The correspondence concerns structure and engineering practice. Software connections exchange information according to contracts. Those contracts let independently built services compose through known boundaries.

## 2. The mship boundary

An mship is a unit of software with a boundary and an internal core. Its **I/Os** are the interfaces across that boundary. Each I/O has a contract that describes the interactions it supports and the parties allowed to initiate them.

Let an mship $m$ have an entry set $I_m$, a core $C_m$, and an outro set $O_m$.

$$
m = (I_m, C_m, O_m)
$$

- **Entry I/Os ($I_m$)** are interfaces the mship provides to its callers.
- **Core ($C_m$)** contains the behavior that fulfills the mship's purpose.
- **Outro I/Os ($O_m$)** are interfaces the mship requires from its suppliers.

The two sets of I/Os have independent cardinalities. An mship can expose several entries and can have an empty outro set. Each I/O can carry information in either direction as specified by its contract.

### 2.1 Entry, outro, and the direction of initiation

To classify an interaction, start from the mship whose boundary you are examining and follow the **initiating call**.

| Role at the mship boundary | Who initiates | Directed incidence at the mship |
| --- | --- | --- |
| **Entry** | A caller invokes an interface the mship provides. | The interaction enters the mship and contributes one to its **in-degree**. |
| **Outro** | The mship invokes a supplier through an interface it requires. | The interaction leaves the mship and contributes one to its **out-degree**. |

If mship $u$ initiates an interaction with mship $v$, the architecture represents that initiation as $u \to v$. The same interaction is outgoing at $u$ through its outro and incoming at $v$ through its entry. Formally, it adds one to $d^+(u)$ and one to $d^-(v)$.

In the chain $A \to B \to C$, the middle mship $B$ receives the call from $A$ through an entry and initiates its call to $C$ through an outro. Its in-degree and out-degree in this example are each one. When $C$ returns a result to $B$, it does so on the interaction initiated by $B$. The return belongs to the same exchange and leaves the degree counts of the initiation graph unchanged. A separate call initiated in the reverse direction has its own incidence when the relevant contracts allow it.

Degree counts the directed interactions represented in the architecture. Several interactions can use a single I/O, so each mship also publishes its inventory of provided and required interfaces.

### 2.2 Connecting mships

A caller's outro can be bound to a supplier's entry when the supplier satisfies the required contract. The contract is the point of composition. Each side can develop its own internals while preserving the agreed behavior at the boundary.

The architecture records the intended interactions. Assembly makes those connections available, and traffic consists of the exchanges that occur after startup. A connection can be ready while there are no calls in progress.

## 3. Design and assembly

![MSP's two phases produce an architecture and an assembled mship.](assets/phases.svg)

### 3.1 Design

Start with what the mship provides and what it needs from others. Define the boundary contracts, map each interface to its contract, and describe how the core and the boundaries interact. The design records who initiates each interaction and what each participant can expect.

The result is an architecture that can be reviewed before assembly. See the [Microship Schematic Notation specification](https://studio.microships.org/msn/) for the design notation.

### 3.2 Assembly

Start from the architecture and its contracts. Supply a compatible implementation for each required interface, bind the mship to its suppliers, and prepare its entries to accept traffic. An assembled mship can serve its provided interfaces with the required bindings in place. If startup fails, the assembly releases what it acquired during that attempt.

MSA will specify the assembly workflow separately. See the current [MSA tool documentation](https://microships.org/sdk/msa/).

## 4. Beta conformance

An mship claiming conformance with this edition must meet four requirements.

1. **Publish the contracts.** Identify the mship release and MSP edition. Name the provided and required interfaces. Document their operations or messages, inputs, outputs, and failures. Specify synchronous or asynchronous interactions, any delivery, ordering, or timing guarantees, and the transport mappings callers use.
2. **Show the architecture.** Map each architectural interface to its contract. Show interactions through IN, CORE, and OUT. The core uses interfaces defined by the mship to access infrastructure.
3. **Bind before serving.** Supply a compatible implementation for every required interface before the mship accepts traffic through its entries.
4. **Clean up failed startup.** If assembly fails, stop before the entries accept traffic and release resources acquired during that attempt, including resources from partial construction.
