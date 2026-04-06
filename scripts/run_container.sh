#!/usr/bin/env bash
set -e

# 必须环境变量列表
REQUIRED_VARS=(
  PROJECT_ROOT
  REPO_DIR
  DATA_DIR
  PRETRAINED_DIR
  OUTPUT_DIR
  IMAGE_NAME
  CONTAINER_NAME
)

# 检查环境变量是否已加载
MISSING_VARS=()
for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        MISSING_VARS+=("$var")
    fi
done

if [ ${#MISSING_VARS[@]} -ne 0 ]; then
    echo "⚠️  以下环境变量未设置: ${MISSING_VARS[*]}"
    echo "请先加载对应平台的 env 文件，例如:"
    echo "  source configs/env/env_local.sh"
    echo "  source configs/env/env_cloud.sh"
    echo "  source configs/env/env_cluster.sh"
    exit 1
fi

# 容器创建或进入逻辑
if docker ps -a --format '{{.Names}}' | grep -qx "${CONTAINER_NAME}"; then
    if [ "$(docker inspect -f '{{.State.Running}}' ${CONTAINER_NAME})" != "true" ]; then
        echo "🔹 启动已存在容器 ${CONTAINER_NAME} ..."
        docker start ${CONTAINER_NAME}
    fi
    echo "🔹 进入容器 ${CONTAINER_NAME} ..."
    docker exec -it ${CONTAINER_NAME} bash
else
    echo "🔹 创建并启动容器 ${CONTAINER_NAME} ..."
    docker run -it \
      --name ${CONTAINER_NAME} \
      --gpus all \
      --network host \
      --ipc=host \
      --shm-size=16g \
      --ulimit memlock=-1 \
      --ulimit stack=67108864 \
      -v ${REPO_DIR}:/workspace/BEVCar \
      -v ${DATA_DIR}:/workspace/datasets \
      -v ${PRETRAINED_DIR}:/workspace/pretrained \
      -v ${OUTPUT_DIR}:/workspace/outputs \
      -w /workspace/BEVCar \
      ${IMAGE_NAME} \
      bash
fi