# The Microship Protocol

MSP 0.2.1 · Design, Assembly, Distribution

Copyright © 2026 Lucas Nicolás Masiero. All rights reserved.

<style>
  .sigil-chapter p > .sigil-svg:only-child {
    display: block;
    width: fit-content;
    margin-inline: auto;
  }
  @media screen and (max-width:600px) {
    .sigil-chapter :is(td,th) {padding:.5em .27em;overflow-wrap:anywhere}
  }
  @media print {
    .sigil-ui {display:none}
    .sigil-chapter {font-size:11.5px;line-height:1.5}
    .sigil-chapter :is(h1,h2) {margin-top:0}
    .sigil-chapter :is(h2,h3) {break-after:avoid}
    .sigil-chapter :is(table,.sigil-svg) {break-inside:avoid}
    .sigil-chapter :is(td,th) {padding:.35em .6em}
    .sigil-chapter h2:not(:first-of-type) {break-before:page}
  }
</style>

## 1. The engineering bridge

An electrical engineer can select a microchip from its data sheet. Its pinout shows where to connect it. Its operating conditions tell the engineer whether the connection will work.

The **Microship Protocol (MSP)** brings that practice to microservices. A **microship** is a software component whose public contracts describe what it provides and what it needs. Another team can evaluate the component before looking inside it.

This edition defines the engineering model and its three phases. MSP 0.1.2 section 4 remains the reference for beta conformance. Each phase has its own specifications.

![Engineering bridge from circuit schematics and physical assembly to software design and implementation.](assets/engineering-bridge.svg)

| Electrical engineering | Software engineering |
| --- | --- |
| Microchip | Microservice designed as a microship |
| Package pins | Entry and exit I/O pins |
| Electrical operating conditions | Contract guarantees, timing and failures |
| Circuit schematic | Components and their connections |
| Assembled circuit | Implementations bound to compatible interfaces |
| Part number and data sheet | Identifiable release and its public contracts |

Consider a calendar that computes free time. A client asks for a window. The calendar queries storage and returns the gaps. Its pinout tells the integrator where to ask and which supplier to provide. Its contracts explain exactly what counts as a gap.

## 2. Design, Assembly, Distribution

MSP organizes the work into three phases, abbreviated **DAD**. Each phase gives the next engineer something to inspect.

![Design yields a schematic, Assembly a working microship and Distribution a typed release.](assets/phases.svg)

### 2.1 Design

**What connects to what?** Microship Schematic Notation (MSN) describes the circuit. The Microship Structural Model (MSM) organizes it into Entry, Core and Exit.

Draw the calendar’s query, gap calculation and storage read. The reader must return every booking that overlaps the requested window, including one that started earlier.

### 2.2 Assembly

**Which implementations satisfy the contracts?** Microship Assembly (MSA) describes ports, adapters and the bindings selected for each environment.

Connect a reader and test a window from 09:00 to 11:00 against a booking from 08:30 to 09:30. A compatible assembly returns 09:30 to 11:00 as free. Repeat that check when replacing the reader.

### 2.3 Distribution

**Which release fits another system?** Microship Types (MST) identifies the component class, size and structural complexity. A standard **M** chip serves a reusable purpose. A custom **X** chip serves a particular integration.

The companion `index.toml` links to the GitHub repositories for MSN, MSM, MSA and MST. Follow the reference for the question at hand. Select a stable release and record its tag before relying on a protocol rule.

A team looking for a reusable calendar can inspect the release, its pinout and the storage contract. Selecting that component starts another design.
