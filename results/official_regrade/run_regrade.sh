#!/bin/bash
# Sanitized re-run script (paths and credential source replaced with placeholders).
# Original environment: keys are supplied via environment variables, never stored here.
# Required env: OPENAI_API_KEY (judge model key), OFFICIAL_METRIC_BASE_URL (OpenAI-compatible endpoint)
cd "$(dirname "$0")"
REF=${1:-longmemeval_s_cleaned.json}   # path to the official dataset file
PY=python3                              # interpreter with LongMemEval deps
for name in telemem_seed0 grep_seed0 full_context_seed0; do
  if [ -f ${name}.hyp.json.eval-results-glm-4-flash ]; then echo "skip $name"; continue; fi
  $PY evaluate_qa_custom.py glm-4-flash ${name}.hyp.jsonl "$REF" > ${name}.regrade.log 2>&1
  echo "$(date '+%F %T') $name exit=$?" >> regrade.progress.log
done
echo DONE > regrade.done
