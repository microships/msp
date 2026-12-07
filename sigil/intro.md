# The Microship Protocol

MSP 0.1.1 · Public beta

Copyright © 2026 Lucas Nicolás Masiero. All rights reserved.

<style>
  .sigil-chapter p > .sigil-svg:only-child {
    display: block;
    width: fit-content;
    margin-inline: auto;
  }
</style>

## What is MSP?

The Microship Protocol (MSP) defines how to design and implement software components called **mships**, drawing a structural analogy between electrical and software engineering.

- **Electrical engineering:** compose electronic components into circuits and integrated circuits.
- **Software engineering:** compose software components into microservices and connect their interfaces into larger systems.
- **MSP:** apply the discipline of circuit design and assembly to software, with explicit contracts, recognizable component roles, and configurable infrastructure bindings.

### The engineering bridge

![Electrical engineering and software engineering connected through MSP: circuit design corresponds to software architecture, and circuit assembly corresponds to implementation and binding.](assets/engineering-bridge.svg)

| Electrical engineering | Software engineering |
| --- | --- |
| Integrated circuit and pinout | Mship and its provided/required ports |
| Circuit components | Software components with explicit roles |
| Electrical traces | Information exchanges |
| Circuit schematic | Software architecture schematic |
| Assembly of a circuit | Implementation and binding of components |

The analogy is structural: software exchanges information through contracts rather than transmitting electrical signals.

### Two engineering phases

| Phase | Starting point | Result |
| --- | --- | --- |
| **1. Design** | Capability and boundary contracts | Component schematic and interaction model |
| **2. Assembly** | Architecture and implementation choices | Configured, bound, executable mship |

$$
\text{Contracts}
\xrightarrow{\text{design}}
\text{Architecture}
\xrightarrow{\text{assembly}}
\text{Mship}
$$

- **Design:** identify ports, place components in a two-dimensional layout, and describe exchanges as graph edges.
- **Assembly:** implement components, organize their code, select OUT bindings through configuration, and wire the mship before accepting traffic.

The architecture guides implementation; it is not a claim that a schematic can automatically be compiled into a complete service.

### The mship boundary

Every boundary port is an **I/O interface**: it can carry information in either direction, as permitted by its contract. IN and OUT distinguish architectural roles, not one-way channels.

| Role | I/O interface | Default initiation |
| --- | --- | --- |
| **IN** | Entry ($I$) — provided to callers | Caller → mship |
| **OUT** | Outro ($O$) — required from suppliers | Mship → supplier |

- **Default flow:** a caller initiates through the entry I/O; the mship invokes its dependencies through outro I/Os.
- **Return flow:** results, errors and other contract-defined messages can travel in the opposite direction on either interface.
- A bidirectional exchange does not imply that both endpoints may initiate every operation; the contract determines this.

![Mship pinout with entry I/O (I) on IN and outro I/O (O) on OUT. Adapter arrows denote binding, not information direction.](assets/boundary.svg)

The pinout shows what to connect. Its arrows point from adapters to the interfaces they bind. Schematic traces show runtime interactions. A directed synchronous trace already includes its return; the headless trace has the distinct meaning that either endpoint can initiate.

#### Interface multiplicity

An mship may expose several entry I/Os in parallel and depend on several outro I/Os. The cardinalities need not match; an mship may have no required external interfaces.

$$
\begin{aligned}
m&=(I_m,C_m,O_m),\\
I_m&=\{I_1,\ldots,I_p\},\\
O_m&=\{O_1,\ldots,O_q\}.
\end{aligned}
$$

- **Entries:** for example, an HTTP API, a gRPC service or a WebSocket endpoint, potentially on different network ports.
- **Outros:** for example, persistence, messaging or another API.
- An architectural port is an interface contract, not necessarily a TCP port; several contracts may share a listener.
- This edition's proposed IN assembly covers HTTP and gRPC. WebSocket is an illustrative extension, not an additional conformance requirement.

![A general mship with multiple entry and outro I/Os. Each interface is bidirectional according to its contract; arrows show default initiation.](assets/multiplicity.svg)

### Composition across boundaries · conceptual

![One entry I/O and three outro I/Os. Arrows show the usual direction of initiation; information may return through each interface as permitted by its contract.](assets/composition-overview.svg)

For this conceptual model, consider one entry I/O, $I$, and $n$ outro I/Os, $O_1,\ldots,O_n$, connected to the core $C_m$.

$$
\begin{aligned}
m&=(I_m,C_m,O_m),\\
I_m&=\{I\},\\
O_m&=\{O_1,\ldots,O_n\},\quad n\ge 0.
\end{aligned}
$$

- **IN:** one entry I/O in this simplified model, through which callers invoke the mship and receive results.
- **CORE:** the flows and domain rules that fulfill its purpose.
- **OUT:** zero or more outro I/Os for external dependencies, such as persistence, queues or other APIs.
- The one-entry model is an illustrative abstraction, not an additional beta conformance restriction.

An outro I/O $o\in O_m$ may be bound to a compatible entry I/O $i\in I_k$ of another mship $k$, directly or through an adapter.

$$
o \leadsto i
$$

The contract is the point of composition; consumers need not depend on the supplier's internal circuitry. Cross-mship composition rules remain an open decision in this edition.

### Wiring and traffic · conceptual

A schematic describes the possible paths of interaction, not the traffic present at every instant.

- In electrical engineering, conductive paths exist whether or not current is flowing. Electrons are quantum particles described by quantum states, not tiny classical marbles traveling along a wire; electromagnetic fields govern electrical behavior.
- In software engineering, a trace represents a structural relation along which discrete information units may be exchanged.
- Call arguments, results, errors, events and network messages are examples of these units. A logical unit need not correspond to exactly one physical network packet.

Let $\tau$ denote a logical transfer unit and $N_e([t,t+\Delta t))$ the number of such units crossing a connection in one selected direction $e$ during a window of duration $\Delta t>0$.

$$
\begin{aligned}
G&=(V,E),\\
N_e([t,t+\Delta t))&\in\mathbb{N}_0,\\
\lambda_e(t;\Delta t)&=\frac{N_e([t,t+\Delta t))}{\Delta t}
\end{aligned}
$$

The observed rate $\lambda_e$ is measured in units of $\tau$ per unit time; an existing connection can have rate zero. Measure the two directions separately, including the return of a synchronous call, without treating them as two independently initiated schematic traces.

#### Capacity and hotspots

![The same structural trace can be idle or carry discrete transfers. A slower consumer causes queued units to accumulate upstream when arrival rate exceeds capacity.](assets/traffic.svg)

Let $\lambda$ be the offered arrival rate and $\mu$ the sustainable consumption capacity of a component, measured using the same transfer unit.

$$
\rho=\frac{\lambda}{\mu},\qquad \mu>0
$$

- $\rho<1$: capacity exceeds average offered load, though bursts may still queue.
- $\rho\approx1$: little spare capacity; latency may increase.
- $\rho>1$: sustained offered load exceeds capacity; buffering, backpressure, rejection or loss must account for the excess.

For an ideal lossless fluid approximation, when all offered work is admitted and a nonempty queue $Q$ is served at capacity:

$$
\frac{dQ}{dt}=\lambda-\mu
$$

A **hotspot** is a component or connection where demand approaches or exceeds its available capacity, for example a slow database, limited connection pool or rate-limited API. The analogy with electrical resistance is qualitative, not Ohm's law applied to software.

This is a conceptual model for observing a running schematic, not a new conformance requirement.

## How does MSP work?

![Mship Design produces interface contracts and an SVG schematic. Mship Assembly supplies implementations and starts the mship.](assets/phases.svg)

### 1. Mship Design

Define what the mship provides and requires, then draw its components and the traces between them.

#### Grid space · proposed

![Empty mship package with IN, CORE, and OUT grids. Nested grid G in CORE spans two rows and two columns.](assets/placement.svg)

| Area | Responsibility |
| --- | --- |
| **IN** | Provided ports, transport dispatch, and handlers |
| **CORE** | Flows and domain logic |
| **OUT** | Required interfaces, their implementations, and adapters |

An area is a grid with an architectural role, and each child occupies a rectangle in its parent grid. Here $G$ starts at $(0,1)$ and spans $2 \times 2$ cells.

#### Component toolkit

![MSP symbols. Circle i is an interface or port, square c is a concrete implementation, triangle a is an adapter, and diamond ct is a controller. The concrete roles show implementation c, factory f, and builder b as squares. The toolkit also shows controller policies, flow traces, and an example wrapper chain.](assets/toolkit.svg)

- **Adapters.** Like an outlet adapter, $a$ presents the interface $i_1$ the caller expects and translates calls and results between it and an existing interface $i_2$ or concrete implementation $c$.
- **Flow.** A solid trace is a synchronous call, including its result. A dotted trace hands off work that can finish later, even if the sender waits for an acknowledgement. An arrowhead points to the receiver. A headless trace means either endpoint can initiate the interaction.
- **Wrappers.** $T[L[c]]$ places the timeout outside the rate limiter around $c$.

A direction $u\to v$ adds one to the out-degree of $u$ and the in-degree of $v$. A headless trace contributes both directed edges.

#### Layout multiplicities · proposed

![Grid containment with endpoint counts. A grid can have child grids and nodes, and each node belongs to one grid.](assets/relationships.svg)

Read each endpoint from the opposite entity. In crow’s-foot notation, a circle means zero, a bar means one, and a fork means many.

The root grid has zero parents. Every other grid and every node has exactly one parent.

#### Example · mship

![Example mship schematic. HTTP handler h reaches flow fl through provided interface I and timeout T. The flow calls core cr and persistence interface O. Adapter a translates calls from O to SQL client interface S. Dotted traces carry events through E to RabbitMQ adapter R.](assets/ports.svg)

| Area | Components |
| --- | --- |
| **IN** | `h` HTTP handler, $I$ records interface |
| **CORE** | $T$ timeout, `fl` flow, `cr` domain rules |
| **OUT** | $O$ `Persistence` interface, $a$ SQL adapter, $S$ SQL client interface, $E$ event interface, $R$ RabbitMQ adapter |

For a read, `fl` calls `Find` through $O$, and $a$ translates that call into a query on $S$. `Find` returns matching records, an empty collection when nothing matches, or a storage error. The flow applies `cr` to the returned records and propagates storage errors. A write can also hand off an event through $E$.

<details>
<summary>Geometry and validation · proposed</summary>

For a parent with $R$ rows and $C$ columns, a child starts at $(r,c)$ and spans $(h,w)$ cells.

$$
0\le r<r+h\le R,\qquad 0\le c<c+w\le C
$$

- Keep sibling allocations disjoint. Every component outline and label fits its allocation.
- Use a $32 \times 32$ node bounding box in SVG units before stroke. Labels use one or two characters.
- Route traces between node outlines and around unrelated nodes. A crossing alone carries no connection.
- Keep controller nesting explicit and acyclic.

![Root grid R passes stroke width 2 to Y. Grid H overrides the width to 3 for its child X.](assets/inheritance.svg)

For child $v$ with parent $a$, local position $q(v)$ adds to the parent’s absolute position. Drawing properties inherit through SVG groups unless overridden.

$$
p(v)=p(a)+q(v)
$$

</details>

MSP defines the schematic model. MSN is planned as a declarative way to author it. Its status as a normative interchange format is open.

### 2. Mship Assembly

In this proposed assembly, startup supplies the OUT interfaces, wires the CORE flows and IN handlers, then starts accepting traffic.

#### Binding at the boundary · design intent

- Like fitting a chip into a compatible socket, assembly connects the entry and outro I/Os to their environment without requiring changes to the internal domain circuitry.
- **Entry adaptation:** handlers and transport bindings expose provided contracts, for example over HTTP. Listener settings may be configurable; replacing a transport requires a compatible, implemented binding.
- **Outro adaptation:** factories, builders and adapters supply required contracts, for example through a SQL-backed persistence implementation.
- **Configuration:** selects and parameterizes available compatible bindings. The current proposed profile format configures OUT; a common configuration model for IN and OUT is a design direction, not a released requirement.
- The same core can be reused when boundary contracts and behavior are preserved; configuration cannot supply an adapter that has not been implemented.

![Mship assembly relationships. Multiplexer m registers routes r, each paired with an entry flow fl through handler h. The flow can use domain rules cr and the required port i at the edge of OUT. Crow’s feet show how i relates to factories f and their concrete choices c.](assets/assembly-relations.svg)

#### IN · Provided interfaces

In this proposed assembly, each IN interface declares one fixed transport, HTTP or gRPC. Multiplexer `m` dispatches by method and path for HTTP or by service method for gRPC. Each route entry `r` is paired one-to-one with an entry flow `fl`. Handler `h` translates the request into the flow’s input and maps its result back to the transport.

#### CORE · Flows and domain rules

Each entry flow `fl` runs a use case. It calls `cr` for domain rules and uses OUT interfaces `i` for infrastructure. Flows can share domain rules and OUT implementations. The read flow, for example, obtains records through `Persistence` and passes them to `cr`.

#### OUT · Required interfaces

Required ports `i` sit at the CORE-facing edge of OUT, with factories, implementations, and adapters farther inside. An mship can bind a port directly or supply it through a factory. Each factory supplies one port and registers one or more concrete choices scoped to that factory.

At startup, factory `f` reads the selection and parameters for its key in the active profile. It selects one registered concrete implementation `c`, delegates construction to builder `b`, and returns the result as `i` for the flow.

For `Persistence`, the in-memory choice implements `i` directly. The SQLite choice builds an adapter that presents `i` and calls the SQL client interface.

$$
\begin{aligned}
\texttt{cfg} &= \texttt{map[fKey]fValue}\\
\texttt{fValue} &= (\texttt{cKey},\ \texttt{cParams})
\end{aligned}
$$

<details>
<summary>Example profile and startup</summary>

The loader uses `.config/init.toml` to select a profile and rejects duplicate factory entries. Each factory looks up its settings by `fKey`.

**`.config/init.toml`**

```toml
profile = "local"
```

**`.config/profiles/local.toml`**

```toml
[out.store]
cKey = "sqlite"

[out.store.cParams]
file = "records.db"

[out.events]
cKey = "rabbit"

[out.events.cParams]
exchange = "mship.events"
urlEnv = "MSHIP_AMQP_URL"
```

In the Go-style pseudocode, `try` propagates an error. `f` switches on `cKey` and passes the decoded `cParams` to the selected builder `b`.

```go
func (fl ReadFlow) Run(q Query) (Result, error) {
    records := try fl.store.Find(q.Filter)
    return fl.cr.Evaluate(q, records), nil
}

type fValue struct {
    cKey    string
    cParams Raw
}

type Config map[string]fValue

func f(cfg Config, fKey string) (Persistence, Close, error) {
    choice := try cfg.Require(fKey)

    switch choice.cKey {
    case "sqlite":
        p := try Decode[SQLiteParams](choice.cParams)
        return bSQLite(p)
    case "memory":
        p := try Decode[MemoryParams](choice.cParams)
        return bMemory(p)
    default:
        return nil, nil, UnknownImplementation(fKey, choice.cKey)
    }
}

func Run() error {
    cfg := try sdk.LoadConfig(".config")
    store, closeStore := try f(cfg, "out.store")
    defer closeStore()

    events, closeEvents := try BindEvents(cfg, "out.events")
    defer closeEvents()

    cr := NewRules()
    read := NewReadFlow(cr, store)
    write := NewWriteFlow(cr, store, events)
    m := NewMux()
    m.GET("/records", ReadHandler(read))
    m.POST("/records", WriteHandler(write))
    return ServeUntilShutdown(m)
}
```

Each builder cleans up its own partial resources on failure. If a later binding fails, `Run` closes the bindings it already constructed.

</details>

<details>
<summary>Assembly notation and Go scaffold</summary>

| Symbol | Meaning |
| --- | --- |
| `i` | Interface (port) |
| `c` | Concrete implementation |
| `f` | Factory that selects and builds one `c` to supply `i` |
| `a` | Adapter that exposes an interface by translating calls to another interface or concrete implementation |
| `b` | Builder for a concrete implementation |
| `m` | Multiplexer |
| `r` | Route entry |
| `h` | Handler |
| `fl` | Entry flow |
| `cr` | Core domain rules |
| `ct` | Controller |

| Role | Path | Owns |
| --- | --- | --- |
| — | `design/` | Schematic and port contracts |
| — | `bin/entry` | Profile loading, construction, and startup |
| `in` | `in/` | Transport dispatch and handlers for HTTP or gRPC |
| `fl` · flow | `internal/flow/` | Use-case orchestration across core and OUT |
| `cr` · core | `internal/core/` | Domain rules |
| `out` | `out/<capability>/` | Required interfaces, concrete implementations, and adapters |
| — | `.config/` | Profile selection and binding parameters |

</details>

## Beta conformance

An mship claiming conformance with this edition must meet four requirements.

1. **Publish the contracts.** Identify the mship release and MSP edition. Name the provided and required interfaces. Document their operations or messages, inputs, outputs, and failures. Specify synchronous or asynchronous interactions, any delivery, ordering, or timing guarantees, and the transport mappings callers use.
2. **Show the architecture.** Map schematic interfaces to their contracts. Show interactions through IN, CORE, and OUT. CORE uses interfaces defined by the mship to access infrastructure.
3. **Bind before serving.** Supply a compatible implementation for every required interface before IN accepts traffic.
4. **Clean up failed startup.** If assembly fails, stop before IN accepts traffic and release resources acquired during that attempt, including resources from partial construction.

## Checks for the first implementation · proposed

| Exercise | Expected behavior |
| --- | --- |
| Run the same reads through the SQLite and in-memory implementations with matching data, no matches, and a storage failure. | Equivalent cases give the same result or documented failure through the provided interface. |
| Start with missing factory settings, a duplicate factory entry, an unknown choice, or invalid parameters. | Startup fails before IN accepts traffic. |
| Fail event adapter construction after opening storage. | Startup fails before IN accepts traffic and cleans up storage and any partially acquired event resources. |

## Open decisions

- Composition across mships, controller guarantees, cross-area grouping, and mapper symbols.
- Portable profile schema and MSN interchange.

<details>
<summary>Glossary and schematic labels</summary>

| Term | Meaning |
| --- | --- |
| **MSP** | Microship Protocol |
| **mship** | Microship, a software component with explicit provided and required ports |
| **MSN** | Microship Schematic Notation |
| **SVG** | Scalable Vector Graphics, the schematic output format |
| **IN / CORE / OUT** | Entry I/Os and transport / flows and domain / outro I/Os and infrastructure |
| **Entry I/O / outro I/O** | Provided / required interface role; both may exchange information in either direction according to their contracts |
| **Logical transfer unit** | A discrete information exchange counted at a selected observation boundary; not necessarily a network packet |
| **Interface / port** | Contract an mship provides or requires |
| **Adapter** | Component that exposes one interface by translating calls to another interface or concrete implementation |
| **Controller / wrapper** | Operational policy applied around a component, such as a timeout |
| **Binding / profile** | Supplying a required interface with an implementation / a named collection of implementation selections and settings |
| **Multiplicity** | The number of instances allowed at one end of a relationship for one instance at the other end |
| **TOML** | Tom’s Obvious, Minimal Language, the example profile format |
| **HTTP / RPC / gRPC** | Hypertext Transfer Protocol / remote procedure call / the gRPC framework for RPC |
| **AMQP** | Advanced Message Queuing Protocol |
| **SQL / SQLite / RabbitMQ** | Structured Query Language / an embedded SQL database / a message broker |
| **CLI / SDK** | Command-line interface / software development kit |

| Symbol | Meaning |
| --- | --- |
| $I,\ O,\ S,\ E,\ R,\ T$ | Provided interface, storage interface, SQL client interface, event interface, RabbitMQ adapter, timeout wrapper |
| $G,\ (r,c),\ (h,w)$ | Grid, origin, row and column spans |
| `cfg`, `fKey` | Loaded configuration map, key for a factory entry |
| `fValue` | Profile settings for one factory entry |
| `cKey`, `cParams` | Concrete implementation key and its parameters |
| `Close`, `Raw` | Cleanup function, undecoded adapter settings |

</details>
