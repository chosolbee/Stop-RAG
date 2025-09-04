#!/bin/sh

set -eu

DATASET="${1:-}"
RETRIEVER="${2:-}"
METHOD="${3:-}"

if [ "$DATASET" != "hotpotqa" ] && [ "$DATASET" != "2wikimultihopqa" ] && [ "$DATASET" != "musique" ]; then
    echo "Invalid dataset. Use 'hotpotqa', '2wikimultihopqa', or 'musique'." >&2
    exit 1
fi

if [ "$RETRIEVER" != "contriever" ] && [ "$RETRIEVER" != "bm25" ]; then
    echo "Invalid retriever. Use 'contriever' or 'bm25'." >&2
    exit 1
fi

if [ "$METHOD" != "ours" ] && [ "$METHOD" != "corag" ]; then
    echo "Invalid method. Use 'ours' or 'corag'." >&2
    exit 1
fi

BASE_DATA_DIR="data/processed/${DATASET}/${METHOD}/${RETRIEVER}"
TRAIN_OUTPUT_DIR="outputs/${DATASET}_${METHOD}_${RETRIEVER}"
TEST_RESULTS_DIR="results/${DATASET}_${METHOD}_${RETRIEVER}"

if [ ! -d "$TRAIN_OUTPUT_DIR" ]; then
    echo "Training output directory not found: $TRAIN_OUTPUT_DIR" >&2
    exit 1
fi

COMPUTE_SCORES_DIR="${TEST_RESULTS_DIR}/compute_scores"
mkdir -p "${COMPUTE_SCORES_DIR}/eval"
mkdir -p "${COMPUTE_SCORES_DIR}/test"

EVAL_TRACES_PATH="${BASE_DATA_DIR}/eval_subsampled_traces/eval_subsampled_partial_traces_labeled.jsonl"
TEST_TRACES_PATH="${BASE_DATA_DIR}/test_subsampled_traces/test_subsampled_partial_traces_labeled.jsonl"

for ckpt_path in "${TRAIN_OUTPUT_DIR}"/checkpoint-*; do
    if [ ! -d "$ckpt_path" ]; then
        continue
    fi

    ckpt=$(basename "$ckpt_path" | cut -d'-' -f2)

    if [ -f "$EVAL_TRACES_PATH" ]; then
        uv run --no-sync python -m src.test.stop_rag_compute_scores \
            --input-path "$EVAL_TRACES_PATH" \
            --output-path "${COMPUTE_SCORES_DIR}/eval/${DATASET}_eval_ckpt${ckpt}.jsonl" \
            --checkpoint-path "$ckpt_path" \
            --bf16
    fi

    if [ -f "$TEST_TRACES_PATH" ]; then
        uv run --no-sync python -m src.test.stop_rag_compute_scores \
            --input-path "$TEST_TRACES_PATH" \
            --output-path "${COMPUTE_SCORES_DIR}/test/${DATASET}_test_ckpt${ckpt}.jsonl" \
            --checkpoint-path "$ckpt_path" \
            --bf16
    fi
done

uv run --no-sync python -m src.test.stop_rag_find_best \
    --input-dir "${COMPUTE_SCORES_DIR}/eval" \
    --thresholds -0.20 -0.19 -0.18 -0.17 -0.16 -0.15 -0.14 -0.13 -0.12 -0.11 -0.10 -0.09 -0.08 -0.07 -0.06 -0.05 -0.04 -0.03 -0.02 -0.01 0.00 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.10 0.11 0.12 0.13 0.14 0.15 0.16 0.17 0.18 0.19 0.20 \
    --target-label "f1"
