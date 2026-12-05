# T-One Intelligent Assistant

[中文说明](README.zh-CN.md)

A retrieval-augmented Q&A tab for the OpenAnolis [T-One](https://gitee.com/anolis/tone-front) test platform. Ask
"why is my job still queued?" and get an answer with numbered citations. Each citation opens the source document, and
suggested follow-ups continue the conversation.

**This repository is a fork.** `tone-front/` is the upstream T-One front end. This fork adds the hybrid-retrieval
backend (`backend/`), the React/TypeScript chat tab (`tone-front/src/components/HelperChatBoot/RagChat`), a standalone
preview (`playground/`) and a retrieval evaluation. [tone-front.patch](tone-front.patch) is the complete diff against
upstream, and [NOTICE.md](NOTICE.md) gives the base commit and licenses.

<p align="center"><img src="docs/images/chat-citation.png" width="48%" alt="Chinese chat answer with numbered source citations"/> <img src="docs/images/chat-multiturn.png" width="48%" alt="Follow-up question and its rewritten search query"/></p>

*Screenshots of the standalone preview with a mock language model.*

## How it works

1. **Index.** Markdown docs are split by heading. Every chunk keeps its document title, section and source URL.
2. **Retrieve.** BM25 (Chinese word segmentation, keeps identifiers such as `tone-cli`) and dense search
   (BGE-small-zh-v1.5 sentence embeddings, cosine similarity) each return 50 chunks. Reciprocal Rank Fusion
   (`k = 60`) merges the lists and the top five go to the answer step.
3. **Answer.** FastAPI returns the answer, the source passages and follow-up questions. With an OpenAI-compatible
   endpoint configured (`LLM_*` in `backend/.env`), a model writes the cited answer and rewrites short follow-ups
   into standalone queries. Without one, the service quotes the retrieved passages.

## Run it

Backend (Python 3.10+; the first index build downloads `BAAI/bge-small-zh-v1.5`):

```bash
cd backend
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python scripts/build_index.py
uvicorn rag.api:app --port 8000
```

Preview, in a second terminal:

```bash
cd playground && npm ci && npm run dev
```

Open <http://localhost:5173> and try **提交的测试一直在排队是怎么回事？**. The preview can switch between dense,
sparse and hybrid retrieval, and the API explorer is at <http://localhost:8000/docs>. Tests: `cd backend && pytest -q`.

The full platform UI in `tone-front/` needs the T-One web service and pnpm 8: run `npx pnpm@8 install`, then
`NODE_OPTIONS=--openssl-legacy-provider npx pnpm@8 start`. In production, route `/api/assistant/` to FastAPI.

## Retrieval evaluation

31 sample documents and 66 labeled Chinese questions (35 keyword, 31 semantic; four have two relevant documents).
Recall@5 is the share of a question's relevant documents found in the top five chunks, averaged over questions.
MRR@10 rewards ranking the first relevant chunk early.

| Retriever | Recall@1 | Recall@5 | MRR@10 |
|---|---:|---:|---:|
| BM25 | 0.788 | 0.932 | 0.871 |
| BGE-small-zh-v1.5 | 0.795 | 0.924 | 0.862 |
| BM25 + BGE (default) | 0.788 | **0.992** | **0.886** |
| m3e-small | 0.742 | 0.909 | 0.848 |
| BM25 + m3e | 0.712 | **0.992** | 0.841 |

With BGE, hybrid retrieval gains 6.8 points of Recall@5 over dense-only (paired bootstrap 95% CI +1.5 to +13.6), and
all five improved questions are semantic ones. With m3e it gains 8.3 points, but MRR@10 drops from 0.848 to 0.841.
The scores describe this small sample corpus. Per-question ranks and the model revision and hash are in
[docs/evaluation/bge-small-zh-v1.5](docs/evaluation/bge-small-zh-v1.5/) and
[docs/evaluation/m3e-small](docs/evaluation/m3e-small/).

To reproduce, build the index and run `python scripts/evaluate.py --eval data/eval/demo_eval.jsonl --sweep` from
`backend/`. For m3e, set `EMBED_MODEL=moka-ai/m3e-small` and `INDEX_DIR=data/index-m3e`, rebuild and rerun. To
evaluate on a real T-One deployment, export its help pages with `scripts/export_tone_docs.py`, set `DOCS_DIR`,
rebuild, and label questions with `gen_eval_candidates.py` and `review_eval.py`.

## Layout

| Path | Contents |
|---|---|
| `backend/rag` | Loading, chunking, BM25, dense search, fusion, conversation, FastAPI endpoints |
| `backend/data` | Sample documents, domain vocabulary, evaluation labels |
| `backend/scripts` | Index build, evaluation, doc export and question-labeling tools |
| `tone-front/.../RagChat` | The chat tab inside the T-One help assistant |
| `playground` | Standalone Vite preview of the chat view |
| `docs/evaluation` | Committed evaluation results |

## License

Backend and preview: MIT. The upstream front end and the patch: Mulan PSL v2. See [NOTICE.md](NOTICE.md).
