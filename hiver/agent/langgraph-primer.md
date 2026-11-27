# The LangGraph gap — taught locally

> Status: local study guide (replaces the non-existent "fork module 6")
> Phase: 3 · Prereqs: concepts 07 (agent loop), 08 (tool calling), 23 (memory) — 23 written in Phase 5

**Why this file exists:** the syllabus used to say "read module 6 (LangGraph)" in the
[40-day fork](https://github.com/naguraghu99/40_day_of_agentic_ai). That module does not exist —
it is the one planned gap in the agentic course (`PROGRESS.md`). Phase 3 is built on LangGraph,
so this file supplies the missing teaching material. Read it, then build `agent/graph.py`.

---

## 1. What LangGraph is (and is not)

LangGraph is a small library for running a **graph of steps** where each step can be plain
Python, an LLM call, or a tool call. You declare:

- a **state** — a dict-like object passed from step to step,
- **nodes** — functions that read state and return a partial update,
- **edges** — which node runs next (fixed or conditional),
- then `.compile()` and `.invoke(state)`.

It is *not* an agent framework that decides things for you. It is a **state machine** — the
agent loop from concept 07, written down explicitly instead of hidden inside a `while` loop.
That is the whole value: you can see, test, and debug every transition.

## 2. The four objects you need

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str            # the customer tweet
    intent: str          # filled by classify
    context: list[str]   # filled by retrieve
    reply: str           # filled by draft
    route: str           # "auto" | "escalate"

def classify(state: State) -> dict:
    return {"intent": "refund"}          # partial update only

def retrieve(state: State) -> dict:
    return {"context": ["historic thread 1", "historic thread 2"]}

def draft(state: State) -> dict:
    return {"reply": "...", "route": "auto"}

g = StateGraph(State)
g.add_node("classify", classify)
g.add_node("retrieve", retrieve)
g.add_node("draft", draft)
g.add_edge(START, "classify")
g.add_edge("classify", "retrieve")
g.add_edge("retrieve", "draft")
g.add_edge("draft", END)
app = g.compile()

app.invoke({"text": "my flight was cancelled, refund?"})
```

**Rule:** a node returns only the keys it changed. LangGraph merges that into the state. If you
return the whole state, you will overwrite other nodes' work.

## 3. Conditional edges — the "route" decision

Routing is not a special feature; it is an edge chosen by a function.

```python
def route_after_classify(state: State) -> str:
    return "escalate" if state["intent"] == "other" else "retrieve"

g.add_conditional_edges(
    "classify",
    route_after_classify,
    {"retrieve": "retrieve", "escalate": "escalate"},
)
```

The function returns a **key**, and the mapping turns that key into a node name. Keep the
mapping explicit — returning a node name directly works, but the mapping documents the graph.

## 4. Tools inside a graph

Two equivalent options:

1. **`ToolNode` (prebuilt)** — bind tools to the model, let the model emit `tool_calls`, and
   hand the message list to `ToolNode`. Fastest path; good for open-ended tool use.
2. **Explicit node (recommended here)** — call your retrieval function yourself inside a node.
   Your graph has exactly one tool (`search_historic_resolutions`) and a fixed order, so an
   explicit node is easier to test and makes the **golden holdout** auditable in one place.

For Hiver, use option 2: `retrieve` calls `tools.search_historic_resolutions(state["text"])`,
which is where the `eval_pool`/`golden.csv` id filter lives (concept 14).

## 5. Memory / thread state

Add a **checkpointer** to keep state across turns (concept 23):

```python
from langgraph.checkpoint.memory import MemorySaver
app = g.compile(checkpointer=MemorySaver())
app.invoke({"text": "..."}, config={"configurable": {"thread_id": "tweet-123"}})
```

Phase 3 does **not** need this — one tweet in, one decision out. Add it in Phase 5 when the
agent has to remember a conversation. Do not add it early "because it's there".

## 6. Mapping to the Hiver graph

| Hiver step | Node | Input from state | Writes to state | Failure it can cause |
|---|---|---|---|---|
| Classify intent | `classify` | `text` | `intent`, `confidence` | wrong intent → wrong retrieval |
| Retrieve historic resolutions | `retrieve` | `text`, `intent` | `context` (top-k threads) | holdout leak → inflated score |
| Draft reply + route | `draft` | `text`, `intent`, `context` | `reply`, `route`, `route_reason` | ungrounded reply → hallucination |

The graph is deliberately **linear**. Do not add loops, planners, or sub-agents for v0 — the
baselines (concept 15) are what prove the graph earns its complexity.

## 7. Common mistakes

- **Returning the full state from a node.** Overwrites sibling updates. Return only changed keys.
- **Putting the LLM call in the edge function.** Edges must be cheap and deterministic; LLM
  calls belong in nodes.
- **Hiding the holdout filter in the retriever's internals.** Put it where a reviewer can see it
  and assert it in `eval/run.py`.
- **Adding a checkpointer before there is a multi-turn use case.** It hides bugs in v0.
- **Confusing "graph ran" with "graph is good".** A compiled graph proves plumbing, not quality;
  only the eval harness (Phase 4) proves quality.

## Check yourself

1. What does a node return, and what happens if it returns the whole state?
2. How does a conditional edge differ from an `if` inside a node — and why is the edge version
   easier to test?
3. Where exactly does the golden-holdout filter live in the Hiver graph, and how would a
   reviewer verify it?
