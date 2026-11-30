# AI Product Primer (optional — load on demand)

Read this file **only when** the product includes chat, search over private docs, embeddings, model calls, or multi-step tool-using agents. Do **not** load for static sites or CRUD apps with no LLM surface.

Source: distilled from *AI Engineering in Five Pages* (LLM, RAG, agents, evals, inference).

---

## 1. Climb the ladder (cheapest fix first)

1. **Prompting** — instructions, examples, structured output, “I don’t know” allowed. Fastest, cheapest; try first.
2. **RAG** — chunk docs, embed, retrieve into the prompt. Adds **your** knowledge; poor retrieval = poor answers (not “bad writing”).
3. **Fine-tuning** — changes style/format/narrow skill; **do not** use mainly to inject facts (use RAG).

**Agent loop** only when the path is unpredictable. If steps are always the same, use a **fixed workflow** (cheaper, steadier).

---

## 2. Architecture choices to lock in `docs/ARCHITECTURE.md`

| Need | Typical components | Proportionality |
| --- | --- | --- |
| Chat over public knowledge only | Model API + rate limits | No vector DB until needed |
| Q&A over user/org docs | Chunking pipeline, embedding API, vector store, hybrid search optional | Start with one collection; add reranker when recall fails |
| Tool-using assistant | Few well-described tools (MCP or internal), action limits, human confirm for risky ops | Least privilege per tool |
| Background AI jobs | Queue + worker (same idempotency/DLQ rules as other async work) | Never block HTTP on long model runs |

**Context budget:** Models forget between calls; long context costs more and “lost in the middle” is real. Put durable state in DB/files, not only in chat history.

**Observability:** Log input hash, model id, token/cost estimates, latency (TTFT + tokens/sec), retrieval hit ids — not raw secrets or full PII payloads.

---

## 3. RAG quality gate (retrieval before generation)

Most RAG bugs are **retrieval** bugs.

- Chunk on headings/paragraphs with modest overlap; store source id per chunk for citations.
- Test retrieval **alone**: for real user questions, is the right chunk in the top *k*?
- Hybrid (vector + keyword/BM25) when product codes or exact strings matter; rerank when precision matters.
- Generation eval: answer grounded in retrieved chunks only; citations must resolve.

---

## 4. Agents, tools, and MCP

- Each tool: clear name, description, typed inputs; model returns a structured tool call; your code executes and returns results.
- **Few clear tools** beat many vague ones.
- **Error compounding:** ~95% per step × 10 steps ≈ 60% end-to-end — keep steps short, verify between steps, allow retries.
- **Prompt injection (OWASP #1 for LLM apps):** Untrusted text (web, email, uploads, user paste) can smuggle instructions. Minimize tool access, never auto-run destructive or spend actions without confirmation, separate system policy from user/retrieved content where the stack allows.

---

## 5. Evals = verification for AI (aligns with harness)

- **Eval set:** Dozens of **real** examples plus every production failure you’ve seen; include empty input, other languages, edge requests.
- **Score with code first** (JSON schema, citation ids exist, tests pass); **model-as-judge** only for open-ended rubrics — calibrate judges against humans.
- **Ship gate:** On prompt/model/RAG/index changes, run the eval set; ship only if scores beat the last locked baseline (same spirit as “verify before done” in `AGENTS.md`).
- **Production:** thumbs/edits/retries, guardrails on I/O, watch cost and latency per request — not only subjective quality.

---

## 6. Inference and cost

- Quantization / smaller models for easy routes; large model for hard routes.
- Prompt caching for stable long prefixes; stream tokens to the UI.
- Shorter prompts and answers reduce cost directly (billing is per token).