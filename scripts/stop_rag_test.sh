#!/bin/sh

set -eu

DATASET="${1:-}"
RETRIEVER="${2:-}"
METHOD="${3:-}"
CKPT="${4:-}"
THRESHOLD="${5:-}"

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

if [ -z "$CKPT" ]; then
    echo "Checkpoint number is required." >&2
    exit 1
fi

if [ -z "$THRESHOLD" ]; then
    echo "Threshold is required." >&2
    exit 1
fi

TEST_RESULTS_DIR="results/${DATASET}_${METHOD}_${RETRIEVER}"
COMPUTE_SCORES_DIR="${TEST_RESULTS_DIR}/compute_scores"
TEST_FILE="${COMPUTE_SCORES_DIR}/test/${DATASET}_test_ckpt${CKPT}.jsonl"

if [ ! -f "$TEST_FILE" ]; then
    echo "Test file not found: $TEST_FILE" >&2
    exit 1
fi

uv run --no-sync python -m src.test.stop_rag_test \
    --input-path "$TEST_FILE" \
    --thresholds "$THRESHOLD"
