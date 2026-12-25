# syntax=docker/dockerfile:1

# 可通过 --build-arg BASE_IMAGE=... 替换 CUDA 版本
# 如需 nvcc 编译 CUDA 扩展，可切换为 devel 镜像：nvidia/cuda:12.4.1-cudnn-devel-ubuntu22.04
ARG BASE_IMAGE=nvidia/cuda:12.4.1-cudnn-runtime-ubuntu22.04
FROM ${BASE_IMAGE}

# 可选：国内构建加速，如 --build-arg PIP_INDEX_URL=https://pypi.tuna.tsinghua.edu.cn/simple
ARG PIP_INDEX_URL=https://pypi.org/simple

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Shanghai \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_INDEX_URL=${PIP_INDEX_URL} \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=compute,utility \
    JUPYTER_PORT=8888

# 安装基础系统依赖、Python 3 及 tini（用于清理内核僵尸进程并正确转发信号）
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-dev \
    python3-venv \
    git \
    curl \
    wget \
    ca-certificates \
    tzdata \
    tini \
    && ln -sf /usr/bin/python3 /usr/bin/python \
    && rm -rf /var/lib/apt/lists/*

# 升级 pip 并安装 Jupyter Notebook / JupyterLab 及常用内核组件
RUN python -m pip install --upgrade pip setuptools wheel && \
    python -m pip install \
    notebook \
    jupyterlab \
    ipykernel \
    ipywidgets

# 可选：按需取消注释以预装 PyTorch (CUDA 12.4) 及常用数据科学库
# RUN python -m pip install --index-url https://download.pytorch.org/whl/cu124 \
#     torch torchvision torchaudio && \
#     python -m pip install numpy pandas matplotlib scikit-learn

# 创建工作目录（建议运行时将宿主机代码/数据目录挂载至此）
WORKDIR /workspace

EXPOSE 8888

# 使用 tini 作为 PID 1，通过环境变量 JUPYTER_TOKEN 控制访问令牌：
# - 未设置 JUPYTER_TOKEN：启动时自动生成随机 Token（查看容器日志获取）
# - 设置 -e JUPYTER_TOKEN=your_token：使用指定 Token
# - 设置 -e JUPYTER_TOKEN=""：关闭 Token 认证（仅限可信内网使用）
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["sh", "-c", "exec jupyter notebook --ip=0.0.0.0 --port=${JUPYTER_PORT} --no-browser --allow-root --notebook-dir=/workspace"]
