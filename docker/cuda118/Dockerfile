FROM nvidia/cuda:11.8.0-cudnn8-devel-ubuntu20.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Shanghai
ENV CONDA_DIR=/opt/conda
ENV PATH=${CONDA_DIR}/bin:${PATH}

RUN sed -i 's@http://archive.ubuntu.com/ubuntu/@https://mirrors.aliyun.com/ubuntu/@g' /etc/apt/sources.list && \
    sed -i 's@http://security.ubuntu.com/ubuntu/@https://mirrors.aliyun.com/ubuntu/@g' /etc/apt/sources.list


RUN apt-get update && apt-get install -y --no-install-recommends \
    wget \
    curl \
    git \
    git-lfs \
    bzip2 \
    ca-certificates \
    bash \
    build-essential \
    ninja-build \
    pkg-config \
    libgl1 \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    vim \
    tmux \
    && rm -rf /var/lib/apt/lists/*

RUN wget -qO /tmp/miniconda.sh https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh && \
    bash /tmp/miniconda.sh -b -p ${CONDA_DIR} && \
    rm -f /tmp/miniconda.sh && \
    conda clean -afy

RUN cat > /root/.condarc <<'EOF'
channels:
  - conda-forge

show_channel_urls: true
channel_priority: strict

default_channels: []

custom_channels:
  conda-forge: https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud

allowlist_channels:
  - conda-forge
EOF

RUN echo ". ${CONDA_DIR}/etc/profile.d/conda.sh" >> /root/.bashrc

SHELL ["/bin/bash", "-lc"]

WORKDIR /workspace/BEVCar

COPY requirements-cu118.txt /tmp/requirements-cu118.txt


RUN mkdir -p /root/.pip && cat > /root/.pip/pip.conf <<'EOF'
[global]
index-url = https://mirrors.aliyun.com/pypi/simple/
trusted-host = mirrors.aliyun.com
EOF

RUN conda create -n bevcar python=3.10 -y && \
    conda clean -afy

RUN conda run -n bevcar python -m pip install --upgrade pip "setuptools<81" wheel

RUN conda run -n bevcar pip install \
    torch==2.1.2+cu118 \
    torchvision==0.16.2+cu118 \
    torchaudio==2.1.2+cu118 \
    -f https://mirrors.aliyun.com/pytorch-wheels/cu118/

RUN conda run -n bevcar pip install -r /tmp/requirements-cu118.txt

RUN echo "conda activate bevcar" >> /root/.bashrc

CMD ["/bin/bash"]
