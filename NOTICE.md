# Notice: upstream code and what this repository adds

## Upstream

The T-One front end comes from the OpenAnolis community
([gitee.com/anolis/tone-front](https://gitee.com/anolis/tone-front)) and is licensed under the
**Mulan Permissive Software License, Version 2**. This repository does not contain it: `integration/apply.sh`
fetches [commit `65a8a78` of Huanli-Gong/tone-front](https://github.com/Huanli-Gong/tone-front/commit/65a8a78e5268f0368682d696e41c7132021c06c5)
and builds on it.

At that commit the help assistant (`src/components/HelperChatBoot/`) already contained:

- the floating "T-One答疑助手" panel with the 常见问题 (FAQ keyword match), 自助排查 (job self-diagnosis)
  and 意见反馈 (feedback) features, written by the T-One team (2024-03 to 2024-05);
- rendering of an LLM `response` with `<problem>` tags and help-doc `reference` links in
  `HelperContext/AnswerContent.tsx`, added in commit `65a8a78` (2024-09-22).

## Added in this repository

| Path | Description | License |
|---|---|---|
| `backend/` | Hybrid-retrieval RAG service, evaluation harness, labeling tools, tests, sample corpus | MIT |
| `chat-ui/` | React/TypeScript chat view (智能问答 tab) and its standalone preview | Mulan PSL v2 (`chat-ui/LICENSE`) |
| `integration/upstream.patch` | Edits to existing upstream files: new default tab (`HelperContext/index.tsx`, `HelperChatBoot/index.tsx`), API development proxy (`config/proxy.ts`), dependencies (`package.json`, `pnpm-lock.yaml`), sanitized model output in the FAQ view (`AnswerContent.tsx`), and fewer environment settings embedded in the bundle (`config/config.ts`) | Mulan PSL v2 |
| `integration/apply.sh` | Builds the integrated front end from the base commit, the patch and `chat-ui/src` | MIT |

## Sample data

`backend/data/demo_docs/` contains short sample documents written for testing the pipeline offline.
They are **not** official T-One or Anolis documentation. Real documents can be exported with
`backend/scripts/export_tone_docs.py`; they belong to the OpenAnolis community and are not included here.
