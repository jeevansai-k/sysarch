# Sysarch course: the complete system design curriculum (v3)

Status: **draft for approval** (2026-12-02). v3 replaces the v2 draft, which
covered only the highlights.

**Goal:** a learner who finishes the course knows everything a careful reader
of all four books knows. Every section of every chapter is taught. The app
works like a course: parts, modules and lessons in a set order, with checks,
quizzes, design exercises and exams along the way. It is not a set of short
summaries.

## 1. Sources and the coverage promise

| Key | Book | Chapters | Pages |
|---|---|---|---|
| **DDIA** | *Designing Data-Intensive Applications*, Martin Kleppmann | 12 | ~560 |
| **SDI-1** | *System Design Interview*, Vol. 1, Alex Xu | 16 | ~320 |
| **SDI-2** | *System Design Interview*, Vol. 2, Alex Xu and Sahn Lam | 13 | ~420 |
| **SWE@G** | *Software Engineering at Google*, Winters, Manshreck and Wright | 25 | ~550 |

**Coverage promise.** Every section of every chapter, several hundred in
all, maps to at least one lesson. The map lives in
`content/coverage.yaml`: book → chapter → section → lesson IDs. The content
pipeline **fails the build** if any section is unmapped, so nothing can quietly
drop out. Inside the app, a **Book coverage** screen shows each book's chapters
and how much of each the learner has studied.

**Copyright (hard rule).** The books teach ideas, and ideas can be taught in
new words. Every lesson, diagram, example, card, quiz and exercise is written
from scratch for Sysarch. Nothing is copied or closely paraphrased from the
books. Books are cited as *Go deeper* references (chapter and page). Lesson
titles use our own wording. Book PDFs and any text extracted from them are
never committed. A check flags any lesson that shares 8 or more words in a row
with the books' text, using local extracts only.

**Coverage status (2026-12-04).** `content/coverage.yaml` lists 1,167
sections from the 66 chapters, and every one maps to a lesson or a design
exercise. Sources: DDIA and SWE@G from their contents pages, SDI-1 from its
text headings, and SDI-2 from headings read off the page scans (it has no
text layer). A few lessons have no matching heading: orientation, capstones,
and Vol. 2 topics the scan missed (hotel cross-service consistency, trading
basics, matching engine). They are kept on purpose.

**Overlap is on purpose (spiral learning).** Some ideas appear in more than one
book, for example replication in SDI-1 ch. 1 and DDIA ch. 5. The course first
meets them in practical form, then returns to them in depth, and links the two
lessons together.

## 2. Size

| | Count |
|---|---|
| Parts | 9 (0–8) |
| Book sections mapped | **1,167 of 1,167** across 66 chapters (`content/coverage.yaml`) |
| Modules | 57 |
| Lessons | **337** (10–20 min each, ~1,200–2,000 words) |
| Check-yourself questions (inside lessons) | ~1,000 |
| Recall cards (spaced repetition) | ~1,700 |
| Module quizzes | 57 (10–15 questions each) |
| Guided design exercises | 24 (modules 3.7–3.8, 4.1–4.9, 5.4–5.7, 6.1–6.9) |
| Part exams | 7 |
| Capstone projects | 4 |
| Study time | **~85 h of lessons + ~40 h of practice**, about the same as reading the four books carefully |

## 3. How the course works (learning design)

Every **lesson**:
1. *Before you start*: the lessons it builds on, with links.
2. *You'll learn*: 3–5 outcomes.
3. Teaching sections, each with an original diagram where it helps.
4. **Check yourself**: 2–4 questions placed between sections. You answer before
   reading on (retrieval practice).
5. *Trade-offs*, *Numbers to know* and *Pitfalls* blocks where relevant.
6. *Key takeaways*, then the lesson's **recall cards**, which go into the review
   queue.
7. *Go deeper*: book, chapter, section and page.

Every **module** ends with a **module quiz**, where 70% passes, and a one-page
**module summary** you can print or save to Notes. Design modules also include
a **guided design exercise** in 4 steps (clarify → estimate → high-level →
deep dive → wrap-up), with a model answer and a self-assessment rubric.

Every **part** ends with a **part exam**: mixed questions from all its modules,
so you have to recall which idea applies. Finishing it unlocks a part-complete
summary.

**Pacing.** The learner picks a daily time budget (20 / 40 / 60 min). Today
shows the next lessons plus due reviews, and an estimated finish date. The order
is recommended but never locked: any lesson can be opened. A module quiz below
70% suggests which lessons to revisit.

## 4. The syllabus

Format: `module` → lessons. ★ marks the 189-lesson "interview track" subset,
used by the Interview sprint path. Page numbers are the books' printed pages.

### Part 0 · Orientation (1 module, 3 lessons)

**0.1 How to use this course**: 0.1.1 How to study system design (retrieval, spacing, notes, recall mode) ★ · 0.1.2 What a system designer actually does ★ · 0.1.3 The course map, paths and pacing ★

### Part 1 · Foundations (4 modules, 24 lessons)

**1.1 What makes a system good**: DDIA ch. 1, pp. 3–25
1. Data systems as building blocks ★ · 2. Reliability and hardware faults ★ · 3. Software errors and human errors ★ · 4. Describing load ★ · 5. Describing performance: percentiles, tail latency ★ · 6. Coping with load, and maintainability (operability, simplicity, evolvability) ★

**1.2 From one server to millions of users**: SDI-1 ch. 1
1. A single-server setup and how requests flow ★ · 2. Choosing a database: relational or not ★ · 3. Scaling up vs scaling out ★ · 4. Load balancers ★ · 5. Database replication, first look ★ · 6. Caching tier ★ · 7. Content delivery networks ★ · 8. Stateless vs stateful web tiers ★ · 9. Multiple data centers ★ · 10. Message queues; logging, metrics and automation ★ · 11. Sharding the database, and the full picture ★

**1.3 Back-of-the-envelope estimation**: SDI-1 ch. 2
1. Powers of two and latency numbers ★ · 2. Availability and SLAs in numbers ★ · 3. Worked estimates: QPS, storage, bandwidth ★

**1.4 A method for any design problem**: SDI-1 ch. 3
1. Clarify the problem and the scope ★ · 2. Propose a high-level design and get agreement ★ · 3. Go deep where it matters ★ · 4. Wrap up, time budget, dos and don'ts ★

### Part 2 · Data on one machine (3 modules, 25 lessons)

**2.1 Data models and query languages**: DDIA ch. 2, pp. 27–67
1. Why NoSQL appeared; the object-relational mismatch ★ · 2. One-to-many, many-to-one, many-to-many ★ · 3. Lessons from hierarchical and network databases · 4. Relational vs document today: schema flexibility, locality, convergence ★ · 5. Declarative vs imperative queries; MapReduce querying · 6. Property graphs and Cypher · 7. Graph queries in SQL (recursive CTEs) · 8. Triple-stores, SPARQL and Datalog

**2.2 Storage and retrieval**: DDIA ch. 3, pp. 69–109
1. The simplest database: an append-only log and hash indexes ★ · 2. SSTables and LSM-trees ★ · 3. B-trees ★ · 4. B-trees vs LSM-trees: write amplification, compaction ★ · 5. Secondary, clustered, covering and multi-column indexes · 6. Fuzzy indexes and in-memory databases · 7. OLTP vs OLAP; data warehouses and ETL ★ · 8. Star and snowflake schemas · 9. Column-oriented storage, compression, sort order · 10. Writing to column stores; data cubes and materialized views

**2.3 Encoding and evolution**: DDIA ch. 4, pp. 111–149
1. Why encoding matters: compatibility in both directions ★ · 2. Language formats, JSON, XML and binary variants · 3. Thrift and Protocol Buffers: tags and evolution ★ · 4. Avro: writer's and reader's schemas · 5. The case for schemas · 6. Dataflow through databases · 7. Services: REST, RPC and their pitfalls; message passing and actors ★

### Part 3 · Data across machines (8 modules, 56 lessons)

**3.1 Replication**: DDIA ch. 5, pp. 151–197
1. Leaders and followers; sync vs async ★ · 2. Adding followers, handling outages, failover ★ · 3. How replication logs work (statement, WAL, logical, triggers) · 4. Replication lag: reading your own writes ★ · 5. Monotonic reads and consistent prefix reads ★ · 6. Multi-leader: use cases (multi-DC, offline, collaboration) ★ · 7. Handling write conflicts · 8. Multi-leader topologies · 9. Leaderless replication, quorums, read repair ★ · 10. Quorum limits, sloppy quorums, hinted handoff, concurrent writes and version vectors ★

**3.2 Partitioning (sharding)**: DDIA ch. 6, pp. 199–219
1. Partitioning with replication; by key range ★ · 2. By hash of key; skew and hot spots ★ · 3. Secondary indexes: by document vs by term · 4. Rebalancing strategies ★ · 5. Automatic vs manual rebalancing · 6. Request routing and parallel queries ★

**3.3 Consistent hashing**: SDI-1 ch. 5
1. The rehashing problem and the hash ring ★ · 2. Adding and removing servers ★ · 3. Virtual nodes and finding the keys that move ★

**3.4 Transactions**: DDIA ch. 7, pp. 221–271
1. What a transaction is; the meaning of ACID ★ · 2. Single-object vs multi-object operations · 3. Read committed ★ · 4. Snapshot isolation and MVCC ★ · 5. Preventing lost updates ★ · 6. Write skew and phantoms ★ · 7. Actual serial execution and stored procedures · 8. Two-phase locking (2PL) · 9. Serializable snapshot isolation (SSI)

**3.5 What goes wrong in distributed systems**: DDIA ch. 8, pp. 273–319
1. Partial failures; cloud vs supercomputer thinking ★ · 2. Unreliable networks and failure detection ★ · 3. Timeouts, unbounded delays, sync vs async networks · 4. Time-of-day vs monotonic clocks; clock sync accuracy ★ · 5. When relying on clocks goes wrong (ordering, confidence intervals) · 6. Process pauses · 7. Majorities, leases and fencing tokens ★ · 8. Byzantine faults, system models, safety and liveness

**3.6 Consistency and consensus**: DDIA ch. 9, pp. 321–387
1. Consistency guarantees overview ★ · 2. Linearizability: what it is ★ · 3. Where you need it (locks, uniqueness, cross-channel) · 4. Implementing linearizable systems · 5. The cost: CAP properly understood ★ · 6. Ordering and causality · 7. Sequence numbers and Lamport timestamps · 8. Total order broadcast · 9. Atomic commit and two-phase commit ★ · 10. Distributed transactions in practice (XA) · 11. Fault-tolerant consensus: Paxos, Raft, Zab, epochs ★ · 12. Membership and coordination services (ZooKeeper, etcd) ★

**3.7 Design a key-value store**: SDI-1 ch. 6 (exercise)
1. Scope and the single-server version ★ · 2. CAP choices in practice ★ · 3. Partitioning and replicating data ★ · 4. Consistency models and versioning with vector clocks ★ · 5. Failure detection (gossip) and temporary/permanent failures (Merkle trees) ★ · 6. Architecture, write path and read path (memtable, SSTables, Bloom filters) ★

**3.8 Unique IDs at scale**: SDI-1 ch. 7 (exercise)
1. Multi-master counters, UUIDs and ticket servers ★ · 2. Snowflake-style IDs: bit layout, clocks, limits ★

**Part 3 exam**

### Part 4 · Building blocks and classic designs (10 modules, 45 lessons)

Each module is a full guided design exercise.

**4.1 Rate limiter**: SDI-1 ch. 4
1. Where a rate limiter lives ★ · 2. Token bucket and leaking bucket ★ · 3. Fixed window, sliding log, sliding counter ★ · 4. Architecture, rules, headers and responses ★ · 5. Distributed limits: races, sync, performance, monitoring ★

**4.2 URL shortener**: SDI-1 ch. 8
1. Scope, estimates and API ★ · 2. Redirects (301 vs 302) and the data model ★ · 3. Hashing: hash-and-resolve vs base-62 IDs ★ · 4. Deep dives and wrap-up ★

**4.3 Web crawler**: SDI-1 ch. 9
1. Scope and estimates ★ · 2. Components: frontier, downloader, parser, dedup ★ · 3. Crawl workflow; BFS vs DFS ★ · 4. The frontier: politeness, priority, freshness, storage ★ · 5. Fetching: robots.txt, performance, robustness · 6. Extensibility and problem content (traps, spam)

**4.4 Notification system**: SDI-1 ch. 10
1. Notification types and contact gathering ★ · 2. High-level design and its improvements ★ · 3. Reliability: no data loss, exactly-once attempts ★ · 4. Settings, rate limits, retries, security, monitoring, tracking

**4.5 News feed**: SDI-1 ch. 11
1. Scope and APIs ★ · 2. Publishing and building the feed ★ · 3. Fan-out on write vs read, and hybrids ★ · 4. Feed retrieval and cache layers ★

**4.6 Chat system**: SDI-1 ch. 12
1. Scope ★ · 2. Polling, long polling, WebSockets ★ · 3. Stateless, stateful and third-party parts ★ · 4. Storage, data models, message IDs ★ · 5. Service discovery, message flows, multi-device sync, group chat ★ · 6. Online presence ★

**4.7 Search autocomplete**: SDI-1 ch. 13
1. Scope and estimates ★ · 2. Tries and their optimizations ★ · 3. Data-gathering and query services ★ · 4. Updating the trie, scaling the storage

**4.8 Video platform (YouTube-like)**: SDI-1 ch. 14
1. Scope, estimates, CDN cost ★ · 2. Upload and streaming flows ★ · 3. Transcoding and DAG pipelines ★ · 4. Transcoding architecture · 5. Optimizations: speed, safety, cost ★ · 6. Error handling

**4.9 File sync and storage (Drive-like)**: SDI-1 ch. 15
1. Scope, estimates, APIs ★ · 2. Beyond one server; sync conflicts ★ · 3. Block servers, metadata DB, strong consistency ★ · 4. Upload, download and notification flows ★ · 5. Saving space and handling failures

**4.10 Learning from real systems**: SDI-1 ch. 16
1. How to read engineering blogs and papers (reading list)

**Part 4 exam**

### Part 5 · Derived data and data infrastructure (7 modules, 53 lessons)

**5.1 Batch processing**: DDIA ch. 10, pp. 389–437
1. Batch with Unix tools; the Unix philosophy ★ · 2. Distributed filesystems and MapReduce ★ · 3. MapReduce job execution · 4. Reduce-side joins, grouping, skew · 5. Map-side joins · 6. What batch jobs output · 7. Hadoop vs MPP databases · 8. Materializing intermediate state; dataflow engines ★ · 9. Graphs and iterative processing · 10. High-level APIs and languages

**5.2 Stream processing**: DDIA ch. 11, pp. 439–487
1. Messaging systems: brokers, fan-out, acks ★ · 2. Partitioned logs ★ · 3. Keeping systems in sync; change data capture ★ · 4. Event sourcing ★ · 5. State, streams and immutability · 6. What stream processing is used for · 7. Reasoning about time and windows ★ · 8. Stream joins · 9. Fault tolerance: micro-batching, checkpoints, idempotence ★

**5.3 The future of data systems**: DDIA ch. 12, pp. 489–553
1. Data integration by deriving data; batch and stream together ★ · 2. Unbundling the database · 3. Designing applications around dataflow · 4. Observing derived state · 5. End-to-end correctness and exactly-once ★ · 6. Enforcing constraints; timeliness vs integrity · 7. Trust but verify: auditing · 8. Doing the right thing: prediction, privacy, tracking

**5.4 Distributed message queue**: SDI-2 ch. 4, pp. 91–130
1. Queues vs event streams; scope ★ · 2. Messaging models, topics, partitions, consumer groups ★ · 3. Storage: write-ahead log and segments ★ · 4. Message format, batching, producer flow · 5. Consumer flow: push vs pull, rebalancing ★ · 6. Metadata, coordination, replication and in-sync replicas ★ · 7. Scaling producers, consumers, brokers · 8. Delivery semantics and advanced features ★

**5.5 Metrics monitoring and alerting**: SDI-2 ch. 5, pp. 131–158
1. Scope, data model, access patterns ★ · 2. Time-series storage ★ · 3. Collecting metrics: pull vs push ★ · 4. Scaling the pipeline with a queue; aggregation points · 5. Query, storage tiers, downsampling, compression · 6. Alerting and visualization ★

**5.6 Ad click event aggregation**: SDI-2 ch. 6, pp. 159–194
1. Scope and estimates ★ · 2. Raw vs aggregated data; query API · 3. Streaming vs batch; lambda and kappa ★ · 4. Event time, watermarks, windows ★ · 5. Delivery guarantees, dedup, exactly-once ★ · 6. Scaling, hot spots, fault tolerance, reconciliation

**5.7 S3-like object storage**: SDI-2 ch. 9, pp. 253–288
1. Block, file and object storage ★ · 2. Scope and high-level design ★ · 3. Data store: routing and placement · 4. Durability: replication vs erasure coding; checksums ★ · 5. Metadata model and scaling · 6. Listing, versioning, multipart upload, garbage collection

**Part 5 exam**

### Part 6 · Advanced designs (9 modules, 55 lessons)

Each module is a full guided design exercise.

**6.1 Proximity service**: SDI-2 ch. 1, pp. 1–34
1. Scope and estimates ★ · 2. Search options: 2-D queries and grids ★ · 3. Geohash ★ · 4. Quadtrees ★ · 5. S2 and choosing an index · 6. Scaling the database, caching, regions, filters

**6.2 Nearby friends**: SDI-2 ch. 2, pp. 35–58
1. Scope and estimates · 2. Design: WebSockets, location cache, pub/sub ★ · 3. Scaling WebSocket servers · 4. Scaling pub/sub; alternatives · 5. Friend changes, users with many friends, nearby strangers

**6.3 Maps and navigation**: SDI-2 ch. 3, pp. 59–90
1. Maps 101: positioning, projection, geocoding, tiles ★ · 2. Road data as routing graphs ★ · 3. Scope, estimates, location service · 4. Navigation: shortest paths, ETA, ranking ★ · 5. Map rendering and CDNs · 6. Adaptive ETA, rerouting, delivery protocols

**6.4 Hotel reservation**: SDI-2 ch. 7, pp. 195–224
1. Scope, API, data model ★ · 2. Double booking and idempotent requests ★ · 3. Concurrency: pessimistic, optimistic, constraints ★ · 4. Scaling: sharding, caching · 5. Consistency across services: 2PC vs saga ★ · 6. Wrap-up exercise

**6.5 Distributed email service**: SDI-2 ch. 8, pp. 225–252
1. Email 101: SMTP, POP, IMAP, DNS, attachments · 2. Traditional mail servers and their limits · 3. Distributed architecture and flows · 4. Metadata store and data model · 5. Deliverability and search · 6. Scalability and availability

**6.6 Real-time leaderboard**: SDI-2 ch. 10, pp. 289–314
1. Scope, API, data model ★ · 2. Relational vs Redis sorted sets ★ · 3. Scaling Redis: sharding · 4. A NoSQL alternative · 5. Ties, faster retrieval, failure recovery

**6.7 Payment system**: SDI-2 ch. 11, pp. 315–340
1. Scope; pay-in flow and payment service providers ★ · 2. Ledger and wallet ★ · 3. Pay-out flow and hosted payment pages · 4. Reconciliation ★ · 5. Delays, sync vs async communication · 6. Failures, retries, idempotency, exactly-once ★ · 7. Consistency and security

**6.8 Digital wallet**: SDI-2 ch. 12, pp. 341–378
1. Scope and estimates · 2. In-memory sharded solution · 3. Distributed transactions: 2PC, TC/C, sagas ★ · 4. Event sourcing ★ · 5. CQRS · 6. High-performance event sourcing: files, snapshots · 7. Reliability with Raft; distributed event sourcing

**6.9 Stock exchange**: SDI-2 ch. 13, pp. 379–414
1. Trading 101: brokers, orders, order books, market data · 2. Scope and trading flow ★ · 3. Data models · 4. Matching engine and sequencer ★ · 5. Low-latency design: one-box, mmap, event sourcing · 6. High availability, determinism, matching algorithms · 7. Market data, fairness, multicast, colocation, security

**Part 6 exam**

### Part 7 · Engineering at scale (14 modules, 72 lessons)

**7.1 Software engineering vs programming**: SWE@G ch. 1, pp. 3–26
1. Time and change; Hyrum's Law ★ · 2. Scale and efficiency: policies that scale ★ · 3. Trade-offs and costs; deciding with data ★ · 4. Shifting left; revisiting decisions

**7.2 Culture: teams, knowledge and equity**: SWE@G ch. 2–4, pp. 27–80
1. Why hiding work hurts; the myth of the lone genius ★ · 2. Humility, respect, trust; blameless post-mortems ★ · 3. Psychological safety and asking good questions · 4. Scaling knowledge: communities, docs, teaching · 5. Canonical sources and code-review mentoring · 6. Engineering for equity: bias, diverse teams, outcomes

**7.3 Leading teams**: SWE@G ch. 5–6, pp. 81–122
1. Managers, tech leads and TLMs · 2. Becoming a leader; servant leadership · 3. Leadership antipatterns · 4. Good leadership patterns; intrinsic vs extrinsic motivation · 5. Deciding with trade-offs at scale · 6. Building self-driving teams; dividing the problem; protecting your energy

**7.4 Measuring productivity**: SWE@G ch. 7, pp. 123–140
1. When measuring is worth it · 2. Goals, signals and metrics; validating with data

**7.5 Style, code review and review tooling**: SWE@G ch. 8, 9, 19, pp. 141–184, 399–416
1. Why rules exist; how rules are made and changed ★ · 2. Applying rules: error checkers and formatters · 3. How code review works and why ★ · 4. Review best practices: small changes, good descriptions ★ · 5. Types of reviews · 6. A review tool's stages: create, request, comment · 7. Approvals, submitting, history · 8. Review at scale: notifications, analysis results

**7.6 Documentation**: SWE@G ch. 10, pp. 185–206
1. Docs as code; knowing your audience · 2. Kinds of documents: reference, design docs, tutorials, conceptual, landing pages · 3. Reviews, structure, deprecating docs, technical writers

**7.7 Testing**: SWE@G ch. 11–14, pp. 207–310
1. Why we test; write, run, react ★ · 2. Test size vs test scope; the test pyramid ★ · 3. Code coverage; large-suite pitfalls · 4. How a testing culture grows; limits of automation · 5. Maintainable unit tests; avoiding brittleness ★ · 6. Test via public APIs; state over interactions ★ · 7. Clear tests: behaviours, no logic, good failure messages · 8. DAMP over DRY in tests · 9. Test doubles: seams, fakes, stubs, mocks ★ · 10. Prefer real implementations · 11. Writing good fakes · 12. When stubbing and interaction tests fit · 13. Larger tests: fidelity and what unit tests miss ★ · 14. Structure of a large test: SUT, data, verification · 15. Types: load, chaos, canary, A/B diff, UAT, probers ★

**7.8 Deprecation**: SWE@G ch. 15, pp. 311–326
1. Why deprecating is necessary and hard · 2. Advisory vs compulsory; running a deprecation

**7.9 Version control and code search**: SWE@G ch. 16–17, pp. 327–370
1. Version control basics; centralized vs distributed; source of truth ★ · 2. Branches: dev, release, trunk-based ★ · 3. One-version rule and monorepos ★ · 4. Code search: how and why engineers use it · 5. Building code search at scale: index, ranking, trade-offs

**7.10 Build systems**: SWE@G ch. 18, pp. 371–398
1. Why builds need a system ★ · 2. Task-based vs artifact-based builds; distributed builds ★ · 3. Modules, visibility and dependency management in builds

**7.11 Static analysis**: SWE@G ch. 20, pp. 417–428
1. What makes static analysis effective · 2. Analysis platforms: fixes, presubmits, compiler integration

**7.12 Dependencies and large-scale changes**: SWE@G ch. 21–22, pp. 429–478
1. Why dependency management is hard: diamond dependencies ★ · 2. Importing dependencies safely · 3. Static, SemVer, bundled, live-at-head ★ · 4. Limits of SemVer; minimum version selection · 5. Large-scale changes: barriers to atomic changes · 6. LSC infrastructure and culture · 7. The LSC process: authorize, create, shard, submit, clean up

**7.13 Continuous integration and delivery**: SWE@G ch. 23–24, pp. 479–516
1. CI concepts: fast feedback, automation, continuous testing ★ · 2. CI challenges; hermetic testing ★ · 3. CI at scale: a case study; CI on a budget · 4. CD: flag-guarding, release trains ★ · 5. Ship what's used; shift data-driven decisions left

**7.14 Compute as a service**: SWE@G ch. 25, pp. 517–546
1. Taming the compute environment; containers and multitenancy ★ · 2. Writing software for managed compute: failure, batch vs serving, state ★ · 3. Service discovery, one-off code, config · 4. Choosing a compute service: serverless, public vs private

**Part 7 exam**

### Part 8 · Capstone (1 module, 4 projects)

**8.1 Capstone designs**: each pulls from every part
1. Ride-hailing platform · 2. Collaborative document editor · 3. Global e-commerce checkout · 4. Observability platform for 1,000 services

**Final exam.** It covers the whole course and issues a course-complete summary.

## 5. Study paths

| Path | Lessons | Suggested pace |
|---|---|---|
| **Complete course** (default) | All 337, in order | 40 min/day → ~6 months |
| **Interview sprint** | The 189 ★ lessons and the Part 4 and 6 exercises | 60 min/day → ~10 weeks |
| **Data systems deep dive** | Parts 1–3 and 5 (158 lessons) | 40 min/day → ~3 months |
| **Engineering practices** | Parts 1 and 7 (95 lessons) | 30 min/day → ~2 months |

Paths are filtered views of the same lessons, so progress is shared.

## 6. How it lands in the app

- **Course tab** (replaces Learn): Parts → Modules → Lessons with progress
  rings, "You are here", and estimated time left. Desktop keeps the split
  view.
- **Today**: "Continue course" (next lesson), due reviews, today's time goal,
  finish-date estimate.
- **Lesson reader**: the current reader plus *Check yourself* blocks, *Before
  you start* links, and *Go deeper* book-reference cards. Notes and highlights
  work as now.
- **Module end**: quiz → result → lessons to revisit; module summary (save to
  Notes).
- **Design exercise screen**: 4 guided steps with your own scratch answers,
  then a model answer and a rubric.
- **Exams**: mixed question sets, timed or untimed.
- **Book coverage screen**: each book's chapters with % studied.
- **Content format**: original Markdown in
  `content/parts/<part>/<module>/<lesson>.md` (front matter: id, title,
  minutes, prerequisites, refs, interview flag), plus YAML for cards, checks,
  quizzes, exercises and exams; `content/coverage.yaml` maps every book section.
  The pipeline validates links, IDs and coverage, and keeps today's JSON output
  format, extended with new block kinds: `check`, `bookRef`, `takeaways`.
- **Primer removal**: when Part 1 ships, the primer content is removed. Read
  progress tied to primer sections is reset once, with a notice. Notes keep
  their quoted text.

## 7. Rollout

Content is written part by part. Each content phase ends with a factual
review, the no-copy check, the coverage check and your approval.

| Phase | Scope | Lessons |
|---|---|---|
| **2b** Notes | Highlights, notes, saved figures, recall mode | ✅ built |
| **2c** Course engine | Course tab, module/part structure, check-yourself blocks, module quizzes, exercise screen, exams, coverage screen, pacing; pipeline v3 + coverage check; Part 0 | 3 |
| **C1** | Part 1 Foundations | 24 |
| **C2** | Part 2 Data on one machine | 25 |
| **C3** | Part 3 Data across machines | 56 |
| **C4** | Part 4 Classic designs | 45 |
| **C5** | Part 5 Derived data and infrastructure | 53 |
| **C6** | Part 6 Advanced designs | 55 |
| **C7** | Part 7 Engineering at scale | 72 |
| **C8** | Part 8 Capstones and final exam | 4 |
| 3 → 6 | SM-2 reviews, search, habit, polish and release (plan.md), running alongside the content phases | |

The app is usable after C1, and every content phase adds a complete part.
