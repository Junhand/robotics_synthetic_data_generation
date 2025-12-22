#!/bin/bash

# スクリプトが失敗した場合に直ちに終了する
set -e

# --- 設定 ---
# デフォルトの設定ファイルのパス
DEFAULT_CONFIG_PATH="./configs/augmentation_config.sh"

# --- 引数のパース ---
CONFIG_PATH=$DEFAULT_CONFIG_PATH
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --config) CONFIG_PATH="$2"; shift ;;
        *) echo "Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

# --- 設定ファイルの読み込み ---
if [ -f "$CONFIG_PATH" ]; then
    echo "Loading configuration from: $CONFIG_PATH"
    # shellcheck source=/dev/null
    source "$CONFIG_PATH"
else
    echo "Error: Configuration file not found at $CONFIG_PATH"
    exit 1
fi

# --- 必須変数のチェック ---
: "${CUDA_VISIBLE_DEVICES?CUDA_VISIBLE_DEVICES is not set in the config file}"
: "${CHECKPOINT_DIR?CHECKPOINT_DIR is not set in the config file}"
: "${NUM_GPU?NUM_GPU is not set in the config file}"
: "${INPUT_VIDEO_DIR?INPUT_VIDEO_DIR is not set in the config file}"
: "${OUTPUT_VIDEO_DIR?OUTPUT_VIDEO_DIR is not set in the config file}"
: "${CONTROLNET_SPECS_JSON?CONTROLNET_SPECS_JSON is not set in the config file}"
: "${PROMPT_FILE?PROMPT_FILE is not set in the config file}"

# --- プロンプトの読み込み ---
if [ -f "$PROMPT_FILE" ]; then
    PROMPT_TEXT=$(cat "$PROMPT_FILE")
else
    echo "Error: Prompt file not found at $PROMPT_FILE"
    exit 1
fi

# --- メイン処理 ---
echo "Starting Cosmos data augmentation..."
echo "Input data directory: $INPUT_VIDEO_DIR"
echo "Output data directory: $OUTPUT_VIDEO_DIR"
echo "Using prompt from: $PROMPT_FILE"

# 環境変数をエクスポート
export CUDA_VISIBLE_DEVICES
export CHECKPOINT_DIR
export NUM_GPU

# NVIDIA Cosmos Transfer の推論スクリプトを実行
# このコマンドはNVIDIAのブログ記事を参考にしています
PYTHONPATH=$(pwd) torchrun --nproc_per_node=$NUM_GPU --nnodes=1 --node_rank=0 cosmos_transfer1/diffusion/inference/transfer.py \
    --checkpoint_dir "$CHECKPOINT_DIR" \
    --video_save_folder "$OUTPUT_VIDEO_DIR" \
    --controlnet_specs "$CONTROLNET_SPECS_JSON" \
    --input_folder "$INPUT_VIDEO_DIR" \
    --prompt "$PROMPT_TEXT" \
    --offload_text_encoder_model \
    --offload_guardrail_models \
    --num_gpus "$NUM_GPU"

echo "Data augmentation complete."
echo "Augmented data saved to: $OUTPUT_VIDEO_DIR"

exit 0
