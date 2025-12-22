#!/bin/bash

# NVIDIA Cosmos データ拡張用設定ファイル

# --- GPU設定 ---
# 使用するGPUのIDを指定 (例: "0,1,2,3")
export CUDA_VISIBLE_DEVICES="0"

# 使用するGPUの数
export NUM_GPU=1

# --- パス設定 ---
# Cosmosの学習済みモデル（チェックポイント）が格納されているディレクトリ
# このパスは、Cosmosのコンテナ内からアクセスできる必要があります
export CHECKPOINT_DIR="./checkpoints"

# 入力データ（Isaac Simで生成した動画など）が格納されているディレクトリ
export INPUT_VIDEO_DIR="/workspace/output/isaac_sim_data"

# 拡張されたデータ（動画）を保存するディレクトリ
export OUTPUT_VIDEO_DIR="/workspace/output/cosmos_augmented_data"

# --- Cosmos設定 ---
# ControlNetの仕様を定義したJSONファイルへのパス
# Cosmosのモデルに合わせて適切なファイルを指定する必要があります
export CONTROLNET_SPECS_JSON="./assets/inference_cosmos_transfer1_single_control_edge.json"

# データ拡張のスタイルを定義するプロンプトファイルへのパス
export PROMPT_FILE="./prompts/warehouse_style.txt"
