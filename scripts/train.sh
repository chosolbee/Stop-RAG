#!/bin/sh

DATASET="${1:-}"
RETRIEVER="${2:-}"
METHOD="${3:-}"

if [ -z "$DATASET" ] || [ -z "$RETRIEVER" ] || [ -z "$METHOD" ]; then
    echo "Usage: $0 <dataset> <retriever> <method>"
    exit 1
fi

TRAIN_PATH="data/processed/${DATASET}/${METHOD}/${RETRIEVER}/train/train.jsonl"
EVAL_PATH="data/processed/${DATASET}/${METHOD}/${RETRIEVER}/train/eval.jsonl"

if [ ! -f "$TRAIN_PATH" ]; then
    echo "Train data not found: $TRAIN_PATH" >&2
    exit 1
fi

if [ ! -f "$EVAL_PATH" ]; then
    echo "Eval data not found: $EVAL_PATH" >&2
    exit 1
fi

OUTPUT_DIR="outputs/${DATASET}_${METHOD}_${RETRIEVER}"
RUN_NAME="${DATASET}_${METHOD}_${RETRIEVER}"

mkdir -p "$OUTPUT_DIR"

if [ "$WANDB_DISABLED" = "true" ]; then
    uv run --no-sync torchrun --nproc_per_node 4 -m src.train.stop_rag_train \
        --model-id "microsoft/deberta-v3-large" \
        --model-arch "encoder_only" \
        --train-data-path "$TRAIN_PATH" \
        --eval-data-path "$EVAL_PATH" \
        --trainer-output-dir "$OUTPUT_DIR" \
        --run-name "$RUN_NAME" \
        --target-type "tdlambda" \
        --bf16 \
        --target-label "f1" \
        --disable-wandb
else
    uv run --no-sync torchrun --nproc_per_node 4 -m src.train.stop_rag_train \
        --model-id "microsoft/deberta-v3-large" \
        --model-arch "encoder_only" \
        --train-data-path "$TRAIN_PATH" \
        --eval-data-path "$EVAL_PATH" \
        --trainer-output-dir "$OUTPUT_DIR" \
        --run-name "$RUN_NAME" \
        --target-type "tdlambda" \
        --bf16 \
        --target-label "f1"
fi
