# T-One Intelligent Assistant

[中文说明](README.zh-CN.md)

A retrieval-augmented Q&A tab for the OpenAnolis [T-One](https://gitee.com/anolis/tone-front) test platform. Ask
"why is my job still queued?" and get an answer with numbered citations. Each citation opens its source document.

<p align="center"><img src="docs/images/chat-citation.png" width="48%" alt="Chinese chat answer with numbered source citations"/> <img src="docs/images/chat-multiturn.png" width="48%" alt="Follow-up question and its rewritten search query"/></p>

*The standalone preview with a mock language model.*

## How it works

1. **Index.** Markdown docs are split by heading; every chunk keeps its title, section and source URL.
2. **Retrieve.** BM25 (Chinese word segmentation, keeps identifiers such as `tone-cli`) and dense search
   (BGE-small-zh-v1.5) each return 50 chunks. Reciprocal Rank Fusion (`k = 60`) merges them; the top five go on.
3. **Answer.** FastAPI returns the answer, the passages and follow-up questions. With an OpenAI-compatible endpoint
   (`LLM_*` in `backend/.env`) a model writes the cited answer and rewrites short follow-ups into standalone queries.
   Without one, the service quotes the retrieved passages.

## Results

31 sample documents, 66 labeled Chinese questions (35 keyword, 31 semantic). Recall@5 is the share of a question's
relevant documents found in the top five chunks.

| Retriever | Recall@1 | Recall@5 | MRR@10 |
|---|---:|---:|---:|
| BM25 | 0.788 | 0.932 | 0.871 |
| BGE-small-zh-v1.5 | 0.795 | 0.924 | 0.862 |
| BM25 + BGE (default) | 0.788 | **0.992** | **0.886** |
| m3e-small | 0.742 | 0.909 | 0.848 |
| BM25 + m3e | 0.712 | **0.992** | 0.841 |

Hybrid retrieval adds 6.8 points of Recall@5 over dense-only BGE (paired bootstrap 95% CI +1.5 to +13.6), all of it
on semantic questions. With m3e it adds 8.3 points but lowers MRR@10. The numbers describe this small sample corpus.
Per-question ranks, model revisions and hashes are in [docs/evaluation](docs/evaluation).

## Run it

```bash
cd backend && python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python scripts/build_index.py          # downloads BAAI/bge-small-zh-v1.5 on first run
uvicorn rag.api:app --port 8000
```

In a second terminal: `cd chat-ui && npm ci && npm run dev`, then open <http://localhost:5173>. The preview can switch
between dense, sparse and hybrid retrieval; the API explorer is at <http://localhost:8000/docs>.

Tests: `cd backend && pytest -q`. Evaluation: `python scripts/evaluate.py --eval data/eval/demo_eval.jsonl --sweep`.
To evaluate on a real T-One deployment, export its help pages with `scripts/export_tone_docs.py`, set `DOCS_DIR`,
rebuild, and label questions with `gen_eval_candidates.py` and `review_eval.py`.

## Use it inside T-One

The upstream front end is not copied here. `integration/apply.sh` fetches the base commit, applies
[`upstream.patch`](integration/upstream.patch) and adds the chat view; CI builds the result on every push.

```bash
integration/apply.sh ./tone-front
cd tone-front && npx pnpm@8 install && NODE_OPTIONS=--openssl-legacy-provider npx pnpm@8 start
```

Route `/api/assistant/` to FastAPI in production.

## Layout

| Path | Contents |
|---|---|
| `backend/` | Chunking, BM25, dense search, fusion, conversation, FastAPI; evaluation and labeling scripts; sample corpus |
| `chat-ui/` | The React/TypeScript chat tab (`src/`) and its standalone preview (`preview/`) |
| `integration/` | Patch and script that add the tab to upstream T-One |
| `docs/` | Screenshots and committed evaluation results |

Backend and tooling: MIT. `chat-ui/` and the patch: Mulan PSL v2, like upstream. Base commit and details: [NOTICE.md](NOTICE.md).
