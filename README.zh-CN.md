# T-One 智能助手

[English README](README.md)

为龙蜥社区 T-One 测试平台的答疑助手增加「智能问答」标签页：输入「提交的测试一直在排队是怎么回事？」，可以从回答里的引用打开对应文档，也可以直接点击推荐问题继续追问。

本仓库只包含新增部分，不再内置上游前端：`backend/`（混合检索后端与评测）、`chat-ui/`（聊天标签页和独立预览）、`integration/`（把标签页加进上游 T-One 的补丁和脚本）。基线提交和许可证见 [NOTICE.md](NOTICE.md)。

## 检索与回答

- BM25 保留 `tone-cli` 等技术词，向量检索（BGE-small-zh-v1.5）匹配同义问法。两路各取 50 个片段，用 Reciprocal Rank Fusion（`k = 60`）融合，默认返回前 5 个。
- 每个片段保留文档标题、小节和来源地址。FastAPI 返回回答、引用和追问；配置兼容 OpenAI 的模型接口后生成带引用的回答，否则直接展示检索到的片段。

## 本地运行

```bash
cd backend
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python scripts/build_index.py     # 第一次会下载 BAAI/bge-small-zh-v1.5
uvicorn rag.api:app --port 8000
```

第二个终端：`cd chat-ui && npm ci && npm run dev`，打开 <http://localhost:5173>。可切换三种检索方式，接口调试在 <http://localhost:8000/docs>。配置项见 [backend/.env.example](backend/.env.example)。

## 评测

31 篇示例文档、66 道标注了相关文档的问题（35 道关键词题、31 道语义题）。默认 BGE 模型下 Recall@5 从纯向量检索的 **0.924** 提升到混合检索的 **0.992**，MRR@10 从 **0.862** 提升到 **0.886**，完整表格见[英文 README](README.md#results)。

```bash
cd backend && python scripts/evaluate.py --eval data/eval/demo_eval.jsonl --sweep && pytest -q
```

## 放进 T-One

```bash
integration/apply.sh ./tone-front
cd tone-front && npx pnpm@8 install && NODE_OPTIONS=--openssl-legacy-provider npx pnpm@8 start
```

生产环境把 `/api/assistant/` 转发给 FastAPI。
