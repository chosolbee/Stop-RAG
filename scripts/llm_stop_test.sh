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
TEST_TRACES_PATH="${BASE_DATA_DIR}/test_subsampled_traces/test_subsampled_partial_traces_labeled.jsonl"

if [ ! -f "$TEST_TRACES_PATH" ]; then
    echo "Test traces not found: $TEST_TRACES_PATH" >&2
    exit 1
fi

uv run --no-sync python -m src.test.llm_stop_test \
    --input-path "$TEST_TRACES_PATH"
