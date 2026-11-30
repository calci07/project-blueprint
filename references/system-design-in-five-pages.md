# System Design in Five Pages (optional — load on demand)

Read this file **only when** scale & reliability tier is **not** Local-only (cloud growth, HA, traffic spikes, multi-instance, or a growth path beyond one box). **Do not load** for static sites or an explicit local-only / single-instance scope.

Encode locked decisions in `docs/ARCHITECTURE.md` and `docs/BACKEND.md`. At Stage 4, add the short **Scale & resilience habits** block from `references/harness-governance.md` to `AGENTS.md` — never paste this reference into `AGENTS.md`.

---

# System Design on scaling

## Scale up first, then scale out

* Vertical scaling means a bigger machine: more CPU, more RAM, faster disks.

* It needs no code changes, but it has a hard ceiling and one point of failure.

* Horizontal scaling means adding more machines behind a load balancer.

* Start vertical. Go horizontal when one box can't keep up or can't go down.

## Make every server stateless

* A stateless server keeps nothing between requests, so any server can answer.

* Move sessions to a shared store like Redis, or into a signed token.

* Store uploaded files in object storage, never on a server's local disk.

* Now you can add, remove or replace servers without users noticing.

## Let a load balancer spread the traffic

* Round robin sends each request to the next server in turn. The simple default.

* Least connections picks the least busy server. Better when requests vary.

* Layer 4 balancers route by IP and port: fast, but blind to the request.

* Layer 7 balancers read HTTP, so /api and /images can go to different servers.

## Remove every single point of failure

* Health checks ping each server and stop sending traffic to dead ones.

* Run two or more load balancers, so the balancer itself can fail safely.

* Spread servers across availability zones, so one data center outage isn't yours.

* 99.9% uptime allows about 8.8 hours down a year. 99.99% allows about 53 minutes.

## Know your numbers before you draw boxes

* 1 million requests a day is only about 12 requests a second on average.

* Traffic peaks at several times the average, so size for the peak.

* Reading memory takes ~100 ns. A disk seek takes ~10 ms, 100,000x slower.

* A round trip inside a data center is ~0.5 ms. Across continents, ~150 ms.

> **Users** -> **Load balancer** ->
>
> * **App server 1** (stateless)
>
> * **App server 2** (stateless)
>
> * **App server 3** (stateless)
>
> -> **Shared session store** (e.g. Redis)
>
> -> **Database**

System Design in five pages | 1 / 5

# System Design on caching

## Cache what is read often and changes rarely

* A cache keeps a copy of data in fast memory so you skip the slow trip.

* Good fits: profiles, product pages, config, results of expensive queries.

* Poor fits: balances, stock counts, anything that must be exact right now.

* Track the hit rate: the share of reads the cache answers on its own.

## Pick how writes reach the cache

* Cache-aside: read the cache, on a miss read the database and fill the cache.

* Write-through: write to cache and database together. Fresh, slower writes.

* Write-back: write to the cache, save to the database later. Fast, can lose data.

* On a write, delete the cached key rather than update it. Fewer race bugs.

## Decide how data leaves the cache

* TTL (time to live) expires each entry after a set time, like 60 seconds.

* LRU evicts the least recently used item when memory is full. A common default.

* LFU evicts the least frequently used item. Good when a few keys stay popular.

* Short TTLs mean fresher data but more misses. Long TTLs, the reverse.

## Know how caches fail

* Stale data: users see old values until the entry expires or is deleted.

* Stampede: a hot key expires and thousands of requests hit the database at once.

* Fix it with a lock so one request refills the key, and random jitter on TTLs.

* Cold start: an empty cache after a restart sends all reads to the database.

## Serve files from a CDN, close to users

* A CDN keeps copies of images, video, CSS and JS on servers around the world.

* Users download from the nearest edge: lower latency, less load on you.

* Put a version in file names (app.3f9a.js) and cache them for a year.

* Purge or shorten the TTL for content that changes, like a homepage.

> **App** -> 1 and 3 -> **Cache** (in memory, ~1 ms)
>
> **App** -> 2 -> **Database** (on disk, slower)
>
> **Cache-aside, the default**
>
> 1. App checks the cache. Hit: done.
>
> 2. Miss: app reads the database.
>
> 3. App saves a copy in the cache with a TTL for the next read.

System Design in five pages | 2 / 5

# System Design on databases

## Start with SQL, switch only for a reason

* SQL stores rows in tables with a fixed schema and joins them in queries.

* You get transactions, constraints and flexible queries. It fits most products.

* Pick NoSQL for a clear need: huge simple lookups, loose shape, special access.

## Know the four NoSQL families

* Key-value (Redis, DynamoDB): get and set by key, extremely fast.

* Document (MongoDB): JSON-like records whose fields can vary.

* Wide-column (Cassandra): very high write volume, read by a known key.

* Graph (Neo4j): relationships first, like friends of friends.

## Add an index for every hot query

* Without an index the database scans every row to find a match.

* An index is a sorted lookup, usually a B-tree, that finds rows in a few hops.

* Every index slows writes and takes disk, since each insert must update it.

* An index on (country, city) helps country, or country + city. Not city alone.

* Index what you filter, join or sort by. Use EXPLAIN to check the query plan.

## Use a transaction when money or stock moves

* A transaction groups steps so they all succeed or none do.

* ACID: all or nothing, rules hold, no interference, saved data survives a crash.

* Moving $50 means take from A and add to B. Never just one of the two.

* Two buyers, one ticket left: lock the row or check a version number first.

## Justify your choice in one sentence

* Orders and payments: SQL, because they need transactions.

* Chat messages: wide-column, because writes are huge and read by chat ID.

* Sessions: key-value, because every read is one key with an expiry.

> Find id = 65:
> a few hops, not a full scan
>
> **40 | 80**
>
> * **10 | 25**
>
> * **50 | 65** -> row for id 65
>
> * **90 | 120**

System Design in five pages | 3 / 5

# System Design on scaling data

## Replicate to survive failures and scale reads

* Replication keeps copies of the same data on several machines.

* Leader-follower: writes go to the leader, which streams changes to followers.

* Send reads to followers to scale reads. Every write still hits one leader.

* If the leader dies, a follower takes over. Async copies can lose the last writes.

## Plan for replication lag

* Followers are usually milliseconds behind, sometimes seconds under load.

* A user saves a profile, refreshes, and sees the old one from a slow follower.

* Fix: read a user's own data from the leader for a short time after they write.

## Shard when one machine can't take the writes

* Sharding splits data across machines, each holding one part of it.

* Range sharding (A to M, N to Z) suits range scans but creates hot spots.

* Hash sharding spreads keys evenly, but range queries must ask every shard.

* Choose a shard key, like user_id, that spreads load and keeps queries local.

* Joins and transactions across shards are slow and hard. Design to avoid them.

## Use consistent hashing to add machines cheaply

* With hash(key) % N, going from 4 to 5 servers moves about 80% of keys.

* Consistent hashing puts servers and keys on a ring. Keys go to the next server.

* Adding a server moves only about 1/N of the keys, all from one neighbor.

* Virtual nodes give each server many spots on the ring for an even spread.

## Explain CAP in plain words

* When the network splits, a system must choose: stay correct or stay up.

* CP: refuse some requests rather than return stale data. Payments, inventory.

* AP: always answer, maybe stale, and catch up later. Feeds, likes, view counts.

* Eventual consistency: if writes stop, all copies end up the same.

> **A**, **B**, **C**
> key goes to next server clockwise
>
> **Writes** -> **Leader** -> copies -> **Follower 1** (serves reads), **Follower 2** (serves reads)
>
> **Reads** -> **Follower 1** (serves reads)

System Design in five pages | 4 / 5

# System Design on traffic spikes

## Put a queue between “accept” and “do”

* A message queue holds tasks, so the API can reply now and do the work later.

* Workers pull tasks at their own pace. A spike fills the queue, not your CPUs.

* Use it for slow work: emails, video encoding, notifications, reports.

* Watch the queue length. If it keeps growing, add workers.

## Expect every message twice

* Most queues deliver at least once, so a crash can replay a message.

* Make handlers idempotent: running them twice gives the same result.

* Send an idempotency key with each request and skip keys already done.

* After a few failed tries, move the message to a dead-letter queue.

## Retry with backoff and jitter

* Retry only errors that may pass, like timeouts and 503s. Never a 400.

* Wait longer each time: 1s, 2s, 4s, 8s. This is exponential backoff.

* Add random jitter so thousands of clients don't retry at the same instant.

* Set a timeout on every call. A call with no timeout can hang forever.

## Rate limit to protect the system

* A rate limiter caps requests per user, API key or IP in a time window.

* Token bucket: tokens refill at a steady rate, each request spends one.

* It allows short bursts up to the bucket size, then holds the steady rate.

* Over the limit? Return HTTP 429 Too Many Requests with a Retry-After header.

* Keep counters in a shared store like Redis so every server sees the same count.

## Fail small, not everywhere

* Circuit breaker: after repeated failures, stop calling a broken service a while.

* Shed low-priority work first, like analytics, to keep checkout running.

* Serve stale cache or a simpler page when a dependency is down.

> **API** (replies at once) -> Queue absorbs the spike ->
>
> * **Worker 1**
>
> * **Worker 2**
>
> * **Worker 3** -> **Dead letters** (after N fails)

System Design in five pages | 5 / 5