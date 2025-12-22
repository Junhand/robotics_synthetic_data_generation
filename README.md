# NVIDIA Cosmos を利用したロボット用合成データ拡張パイプライン

## 概要

このプロジェクトは、NVIDIA のツールチェーン（Omniverse, Isaac Sim, Cosmos）を活用し、元の動画データから多様なバリエーションを持つロボット用の合成データを生成・拡張するための一連のスクリプトと手順を提供するものです。

シミュレーション環境で生成した基本的なデータセットに対し、Cosmos の AI を用いて、より写実的で、現実世界とのギャップ（Sim-to-Real Gap）を埋めるためのデータ拡張を行います。

## ワークフロー

1.  **環境設定**: 本セクションの「セットアップ」に従い、必要なソフトウェアをインストールし、本プロジェクトを設定します。
2.  **設定ファイルの編集**: `configs/generation_config.yaml` と `configs/augmentation_config.sh` を、ご自身の環境に合わせて編集します。
3.  **データ生成 (Isaac Sim)**: `scripts/generate_data.py` を実行し、シミュレーションデータを生成します。
4.  **データ拡張 (Cosmos)**: `scripts/augment_data.sh` を実行し、生成したデータをより写実的に拡張します。
5.  **データ活用**: 生成された拡張データを、AIモデルの学習に活用します。

## 前提条件

### ソフトウェア

*   **NVIDIA Omniverse**: [公式ウェブサイト](https://www.nvidia.com/en-us/omniverse/) からダウンロードし、インストールしてください。
*   **NVIDIA Isaac Sim**: Omniverse Launcher 内からインストールします。バージョン 2023.1.1 以降を推奨します。
*   **NVIDIA Cosmos**: アクセス方法とセットアップについては、[Cosmosのドキュメント](https://developer.nvidia.com/cosmos)を参照してください。多くの場合、NGCのコンテナとして提供されます。
*   **Docker**: Cosmosのコンテナを実行するために必要です。

### ハードウェア

*   NVIDIA RTX シリーズなど、CUDA に対応した GPU。Isaac Sim と Cosmos は多くのVRAMを必要とします。

## セットアップ

1.  **本リポジトリのクローン**:
    ```bash
    git clone <repository-url>
    cd <repository-name>
    ```

2.  **ディレクトリ構造の確認**:
    `data/`, `prompts/`, `scripts/`, `configs/` といったディレクトリが存在することを確認してください。

3.  **設定ファイルのカスタマイズ**:
    *   **`configs/generation_config.yaml`**:
        *   `environment.usd_path`: 使用したいシミュレーション環境のUSDファイルへのパスを指定します。
        *   `robot.usd_path`: 使用するロボットのUSDモデルへのパスを指定します。
        *   `output.directory`: 生成データを保存するディレクトリを指定します。**このパスはIsaac Simのコンテナ内から書き込み可能である必要があります。**
    *   **`configs/augmentation_config.sh`**:
        *   `CUDA_VISIBLE_DEVICES`: データ拡張に使用するGPUのIDを設定します。
        *   `CHECKPOINT_DIR`: Cosmosの学習済みモデルが格納されているディレクトリへのパスを設定します。
        *   `INPUT_VIDEO_DIR`: `generation_config.yaml` の `output.directory` と同じパスを指定します。
        *   `OUTPUT_VIDEO_DIR`: 拡張データを保存するディレクトリを指定します。
        *   `PROMPT_FILE`: 使用するプロンプトファイルのパスを指定します。`prompts/warehouse_style.txt` を参考に、独自のプロンプトを作成することもできます。

4.  **（オプション）軌道データ**
    `scripts/generate_data.py` は現在、デモ用の簡単な軌道を使用しています。独自の軌道を実装するには、スクリプト内の`TODO`コメント部分を参考に、`trajectory.path`で指定したファイルからデータを読み込み、ロボットを制御するロジックを実装してください。


## 使い方

### 1. データ生成 (Isaac Sim内から実行)

Isaac Sim を起動し、**Script Editor** を開きます。`scripts/generate_data.py` の内容をエディタに貼り付け、上部の「Run」ボタンをクリックするか、以下のコマンドをIsaac Simのターミナルで実行します。

```bash
./python.sh scripts/generate_data.py --config /path/to/your/repo/configs/generation_config.yaml
```
*注意: パスはご自身の環境に合わせて絶対パスで指定する必要がある場合があります。*

### 2. データ拡張 (Cosmosコンテナ内から実行)

CosmosのDockerコンテナを起動し、その中でこのプロジェクトディレクトリをマウントします。

```bash
# コンテナ起動コマンドの例
docker run --gpus all -it --rm -v /path/to/your/repo:/workspace nvcr.io/nvidia/cosmos:<tag>

# コンテナ内でスクリプトを実行
cd /workspace
bash scripts/augment_data.sh --config ./configs/augmentation_config.sh
```
