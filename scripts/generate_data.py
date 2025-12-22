import argparse
import yaml
import asyncio

# omni.isaac.core や omni.isaac.replicator などのライブラリは、
# Isaac Sim 環境内でのみ利用可能です。
try:
    from omni.isaac.kit import SimulationApp
except ImportError:
    print("Warning: Isaac Sim libraries not found. This script must be run in the Isaac Sim environment.")
    exit()

from omni.isaac.core import World
from omni.isaac.core.articulation import Articulation
from omni.isaac.core.utils.stage import add_reference_to_stage
import omni.replicator.core as rep

def load_config(config_path):
    """設定ファイルを読み込む"""
    with open(config_path, 'r') as f:
        return yaml.safe_load(f)

def setup_simulation_environment(config):
    """シミュレーション環境を初期化し、3Dステージと物理設定をロードする"""
    world = World(stage_units_in_meters=1.0)

    add_reference_to_stage(
        usd_path=config["environment"]["usd_path"],
        prim_path="/World/environment"
    )

    world.scene.add_default_ground_plane()
    return world

def setup_robot_and_camera(world, config):
    """ロボットをロードし、Articulationとしてラップしてカメラをセットアップする"""
    robot_config = config["robot"]

    robot_prim_path = robot_config["prim_path"]

    add_reference_to_stage(
        usd_path=robot_config["usd_path"],
        prim_path=robot_prim_path
    )

    # Articulation API を使ってロボットを制御対象にする
    robot = world.scene.add(
        Articulation(
            prim_path=robot_prim_path,
            name=robot_prim_path.split("/")[-1] # e.g., "carter_v2"
        )
    )

    camera = rep.create.camera(
        position=tuple(robot_config["camera"]["position"]),
        parent=robot_prim_path + robot_config["camera"]["parent_link"]
    )
    return robot, camera

async def run_trajectory_and_record_data(world, robot, camera, config):
    """定義された軌道に沿ってロボットを動かし、データを非同期に記録する"""
    output_dir = config["output"]["directory"]

    writer = rep.WriterRegistry.get("BasicWriter")
    writer.initialize(
        output_dir=output_dir,
        rgb=True,
        semantic_segmentation=True,
        distance_to_image_plane=True # Depth
    )

    render_product = rep.create.render_product(camera, (1024, 1024))
    writer.attach([render_product])

    # --- 軌道データの読み込みと実行 ---
    # TODO: ユーザーはここで 'config["trajectory"]["path"]' から軌道ファイルを読み込む処理を実装してください。
    # 例: import pandas as pd; trajectory_data = pd.read_csv(config["trajectory"]["path"])

    # 以下はデモンストレーション用の簡単な軌道データです。
    trajectory_points = [
        [0.0, 0.0, 0.01], [0.5, 0.5, 0.01], [1.0, 1.0, 0.01],
        [1.5, 1.0, 0.01], [2.0, 0.5, 0.01], [2.5, 0.0, 0.01]
    ]

    await world.reset_async()
    # Articulation API が物理エンジンと正しく連携するために、数ステップのウォームアップを実行
    for _ in range(5):
        await world.step_async()

    for i, point in enumerate(trajectory_points):
        print(f"Step {i+1}/{len(trajectory_points)}: Moving robot to position {point}")

        # Articulation API を使用してロボットの位置を設定
        robot.set_world_pose(position=point)

        # 物理ステップを進めて、ロボットの位置を確定させる
        await world.step_async()

        # Replicatorに手動でフレームをキャプチャするよう指示
        await rep.orchestrator.step_async()

    print(f"Data generation complete. Output saved to: {output_dir}")

def main():
    parser = argparse.ArgumentParser(description="Isaac Simで合成データを生成するスクリプト")
    parser.add_argument("--config", type=str, required=True, help="設定ファイルのパス")
    args = parser.parse_args()

    simulation_app = SimulationApp({"headless": False})

    try:
        config = load_config(args.config)

        world = setup_simulation_environment(config)
        robot, camera = setup_robot_and_camera(world, config)

        # 非同期処理を実行
        asyncio.run(run_trajectory_and_record_data(world, robot, camera, config))

    except Exception as e:
        print(f"An error occurred: {e}")
    finally:
        simulation_app.close()

if __name__ == "__main__":
    main()
