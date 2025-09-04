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

BASE_TRACES_DIR="data/processed/${DATASET}/${METHOD}/${RETRIEVER}"
ICL_EXAMPLES_PATH="src/pipeline/ircot_prompts/${DATASET}/gold_with_3_distractors_context_cot_qa_flan_t5.txt"

DATASET_TYPES="train eval_subsampled test_subsampled"

for DATASET_TYPE in $DATASET_TYPES; do
    TRACES_BASE_PATH="${BASE_TRACES_DIR}/${DATASET_TYPE}_traces"
    TRACES_FILE="${TRACES_BASE_PATH}/${DATASET_TYPE}_traces.jsonl"
    
    mkdir -p "$TRACES_BASE_PATH"

    if [ "$METHOD" = "ours" ]; then

        uv run --no-sync python -m src.pipeline.pipeline \
            --dataset "$DATASET" \
            --dataset-type "$DATASET_TYPE" \
            --retriever-type "$RETRIEVER" \
            --sd-provider "nostop" \
            --traces-path "$TRACES_FILE"

        PARTIAL_TRACES_FILE="${TRACES_BASE_PATH}/${DATASET_TYPE}_partial_traces.jsonl"
        uv run --no-sync python -m src.train.preprocessing.extract_partial_traces \
            --input-path "$TRACES_FILE" \
            --output-path "$PARTIAL_TRACES_FILE" \
            --max-iterations 10

        LABELED_TRACES_FILE="${TRACES_BASE_PATH}/${DATASET_TYPE}_partial_traces_labeled.jsonl"
        uv run --no-sync python -m src.train.preprocessing.compute_metrics \
            --input-path "$PARTIAL_TRACES_FILE" \
            --output-path "$LABELED_TRACES_FILE" \
            --repeat-size 8 \
            --icl-examples-path "$ICL_EXAMPLES_PATH"

        uv run --no-sync python -m src.train.preprocessing.compute_labels \
            --input-path "$LABELED_TRACES_FILE" \
            --output-path "$LABELED_TRACES_FILE" \
            --target-label "f1"

    elif [ "$METHOD" = "corag" ]; then
        uv run --no-sync python -m src.baselines.corag.pipeline \
            --dataset "$DATASET" \
            --dataset-type "$DATASET_TYPE" \
            --retriever-type "$RETRIEVER" \
            --traces-path "$TRACES_FILE" \

        CORAG_PARTIAL_TRACES_FILE="${TRACES_BASE_PATH}/${DATASET_TYPE}_partial_traces.jsonl"
        uv run --no-sync python -m src.baselines.corag.extract_partial_traces \
            --input-path "$TRACES_FILE" \
            --output-path "$CORAG_PARTIAL_TRACES_FILE" \
            --max-iterations 10

        CORAG_LABELED_FILE="${TRACES_BASE_PATH}/${DATASET_TYPE}_partial_traces_labeled.jsonl"
        uv run --no-sync python -m src.baselines.corag.compute_metrics \
            --input-path "$CORAG_PARTIAL_TRACES_FILE" \
            --output-path "$CORAG_LABELED_FILE" \
            --repeat-size 8 \

        uv run --no-sync python -m src.train.preprocessing.compute_labels \
            --input-path "$CORAG_LABELED_FILE" \
            --output-path "$CORAG_LABELED_FILE" \
            --target-label "f1"
    fi
done

SPLIT_DATA_DIR="${BASE_TRACES_DIR}/train"
mkdir -p "$SPLIT_DATA_DIR"

TRAIN_LABELED_FILE="${BASE_TRACES_DIR}/train_traces/train_partial_traces_labeled.jsonl"
uv run --no-sync python -m src.train.preprocessing.split_data \
    --input-path "$TRAIN_LABELED_FILE" \
    --output-dir "$SPLIT_DATA_DIR"
