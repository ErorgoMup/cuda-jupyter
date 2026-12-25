### 主要配置说明
- **基础镜像**：默认 `nvidia/cuda:12.4.1-cudnn-runtime-ubuntu22.04`（支持通过 `--build-arg BASE_IMAGE=...` 切换其他 CUDA 版本或 `devel` 镜像）。
- **Python 与 Jupyter**：基于系统 Python 3 安装 `notebook`、`jupyterlab`、`ipykernel`、`ipywidgets`，并配置 `tini` 作为 `ENTRYPOINT` 处理信号转发和内核僵尸进程回收。
- **GPU 支持**：预设 `NVIDIA_VISIBLE_DEVICES=all` 与 `NVIDIA_DRIVER_CAPABILITIES=compute,utility`。
- **认证与扩展**：通过 `JUPYTER_TOKEN` 环境变量控制访问令牌；文件内预留了 PyTorch (CUDA 12.4) 及常用数据科学库的安装注释，按需取消注释即可。

### 构建与运行示例

**1. 构建镜像**
```bash
docker build -t cuda-jupyter:12.4 .

# 国内环境可指定 pip 镜像加速，或切换 CUDA 版本
docker build \
  --build-arg BASE_IMAGE=nvidia/cuda:12.4.1-cudnn-devel-ubuntu22.04 \
  --build-arg PIP_INDEX_URL=https://pypi.tuna.tsinghua.edu.cn/simple \
  -t cuda-jupyter:12.4 .
```

**2. 启动容器（挂载 GPU 与本地工作目录）**
```bash
docker run -d --name cuda-jupyter \
  --gpus all \
  --shm-size=8g \
  -p 8888:8888 \
  -e JUPYTER_TOKEN=your_secret_token \
  -v "$(pwd):/workspace" \
  cuda-jupyter:12.4
```
- 浏览器访问 `http://localhost:8888`（输入 `JUPYTER_TOKEN` 登录；若未传该变量，可通过 `docker logs cuda-jupyter` 查看自动生成的随机 Token）。
- 如需指定特定 CUDA 版本、预装 Conda/uv、PyTorch/vLLM 或配置非 root 用户，告诉我具体需求可以直接帮你调整。