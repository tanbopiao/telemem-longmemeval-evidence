# TeleMem on LongMemEval-S — evidence package (issue #10)

Raw outputs, commands and regrade materials for the TeleMem LongMemEval-S evaluation
coordinated in [TeleAI-UAGI/telemem#10](https://github.com/TeleAI-UAGI/telemem/issues/10).
Everything here was produced on a single machine under TeleMem's evaluation charter:
official 500-question dataset, one answer model (`glm-4-flash`) shared by all three
systems, and a second pass with the official judge.

## Headline results (seed 0, harness revision 3, 500/500 questions)

| System | Built-in judge | Official script regrade | Rank |
| --- | --- | --- | --- |
| TeleMem (rev 3) | 15.8% (79/500) | **42.0%** (210/500) | 3 |
| grep baseline (40k char budget) | 38.0% (190/500) | **64.8%** (324/500) | 2 |
| full-context baseline | 55.0% (275/500) | **87.0%** (435/500) | 1 |

The official judge is more lenient overall, but the ranking is identical under both
judges, and TeleMem trails both "no-memory" baselines by a wide margin either way.
Per-type breakdown (official regrade) is in the
[full report](report/telemem-longmemeval-report.html) (Chinese) — shortest version:
TeleMem leads no type; largest gaps vs grep are single-session-assistant (21.4% vs
87.5%) and knowledge-update (43.6% vs 78.2%); largest gaps vs full-context are
temporal reasoning (47.4% vs 89.5%) and multi-session (42.1% vs 76.7%).

## Skip rate and cost / latency

- **Skip rate (TeleMem):** 311 of 500 answers (62.2%) are abstentions ("I don't have
  that information / not in the memories") — 74% of all 421 incorrect answers. The
  bottleneck is memory coverage/composition, not retrieval count (avg 8.75 memories
  retrieved per question; correct and incorrect answers retrieve similar amounts).
- **Latency (TeleMem, wall clock, per-item recorded):** ingestion 130,635 s total
  (~36.3 h, ~261 s/question); search 12 s total. Baselines: grep search ≈ 12 s total;
  full-context is a single LLM call per question.
- **Token usage (as recorded in the output file):** answer 245,569 prompt /
  21,597 completion; judge 87,080 prompt / 1,500 completion. The run was restarted
  from checkpoint after an infrastructure hiccup, so treat token totals as a lower
  bound; wall-clock figures are complete. Answer/judge model `glm-4-flash` (free
  tier), so marginal API cost ≈ 0.

## Exact commands

```shell
# 0. Judge audit (2026-12-08)
python run_telemem.py --data longmemeval_s_cleaned.json --validate-judge \
    --answer-base-url https://open.bigmodel.cn/api/paas/v4 --answer-model glm-4-flash
#    -> results/judge_audit.json  (gold acceptance 98.2%, wrong-but-topical 0.2%, USABLE)

# 1. Baselines (2026-12-08)
python run_telemem.py --data longmemeval_s_cleaned.json --system full-context \
    --answer-base-url https://open.bigmodel.cn/api/paas/v4 --answer-model glm-4-flash \
    --output results/full_context.json
python run_telemem.py --data longmemeval_s_cleaned.json --system grep \
    --grep-char-budget 40000 \
    --answer-base-url https://open.bigmodel.cn/api/paas/v4 --answer-model glm-4-flash \
    --output results/grep.json

# 2. TeleMem, seed 0 (2026-12-14 → 2026-12-19, restarted from checkpoint once)
python run_telemem.py --data longmemeval_s_cleaned.json --system telemem \
    --telemem-config ../../config/config.lme.yaml --top-k 10 \
    --answer-base-url https://open.bigmodel.cn/api/paas/v4 --answer-model glm-4-flash \
    --output results/telemem_rev3.json.seed0.partial.json
```

- Dataset: `longmemeval_s_cleaned.json`, 500 questions,
  sha256 `d6f21ea9d60a0d56f34a05b609c79c88a451d2ae03597821ea3d5a9678c3a442` (recorded
  in every output). The file was accidentally deleted mid-run on 2026-12-19 and
  re-downloaded from the official source; byte-identical checksum verified.
- Harness: upstream `main` at `3d8961a` (package 1.11.x, harness revision 3 for
  `--system telemem`; `full-context` and `grep` unchanged from revision 2).
- Answer model for all three systems and both judges: `glm-4-flash`
  (OpenAI-compatible endpoint). Memory extraction/summarisation also `glm-4-flash`;
  embeddings `all-MiniLM-L6-v2` (384-dim, local). This measures the memory
  architecture, not the ceiling of a flagship extraction model.

## Local harness mods (issue #10 item 2)

`mods/run_telemem_mods.patch` — the code for what the harness does not do:
error counter, near-miss check, second judge, per-type minimum
(local commit `b9d1e41`, on top of upstream `3d8961a`).

## Official-script regrade

`results/official_regrade/` — all 1,500 answers re-judged with the official
LongMemEval evaluation script and prompts (verbatim; only two minimal changes to
plug in the judge-model channel, see `diff_vs_official.patch`). Re-run with the
sanitised `run_regrade.sh`; per-question labels are in `*.eval-results-glm-4-flash`.

## Files

```
report/telemem-longmemeval-report.html   full process & results report (Chinese)
results/telemem_rev3.json.seed0.partial.json   TeleMem run, seed 0 (500/500)
results/grep.json                        grep baseline
results/full_context.json                full-context baseline
results/judge_audit.json                 judge audit (gold 98.2% / wrong 0.2%)
results/official_regrade/                official re-judge inputs/outputs + diff
mods/run_telemem_mods.patch              local harness mods (issue #10 item 2)
```

Single-seed numbers are preliminary per the charter; remaining seeds are running and
the final version will report the 5-seed mean ± std with Wilson 95% intervals.

## Agent 一键接入

```bash
# 证据归档仓：按目录查阅评测运行记录与产物；证据与上游 issue #10 对应
```

- 自装手册：[docs/agent-setup.md](docs/agent-setup.md)
- 技能卡：[SKILL.md](SKILL.md)
