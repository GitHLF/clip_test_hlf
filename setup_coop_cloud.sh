#!/bin/bash

# CoOp云服务器环境设置脚本
# 适用于: AutoDL, 阿里云, 腾讯云等
# 使用方法: bash setup_coop_cloud.sh

echo "🚀 CoOp云服务器环境设置"
echo "======================="

# 更新系统
echo "📦 更新系统包..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y git wget curl vim tmux htop unzip

# 安装Miniconda (如果不存在)
if [ ! -d "$HOME/miniconda3" ]; then
    echo "🐍 安装Miniconda..."
    wget https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh
    bash miniconda.sh -b -p $HOME/miniconda3
    rm miniconda.sh
fi

# 配置conda
echo 'export PATH="$HOME/miniconda3/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
export PATH="$HOME/miniconda3/bin:$PATH"

# 配置conda镜像源 (加速下载)
conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main
conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/free
conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/conda-forge
conda config --set show_channel_urls yes

# 创建CoOp环境
echo "🔧 创建CoOp Python环境..."
conda create -n coop python=3.9.15 -y
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate coop

# 设置环境变量
export KMP_DUPLICATE_LIB_OK=TRUE
echo 'export KMP_DUPLICATE_LIB_OK=TRUE' >> ~/.bashrc

# 配置pip镜像源
mkdir -p ~/.pip
cat > ~/.pip/pip.conf << EOF
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple
[install]
trusted-host = pypi.tuna.tsinghua.edu.cn
EOF

# 安装科学计算包
echo "🔬 安装科学计算包..."
conda install -c conda-forge numpy=1.24.3 scipy=1.10.1 -y

# 安装TensorBoard
echo "📊 安装TensorBoard..."
conda install -c conda-forge tensorboard=2.11.2 protobuf=3.19.6 -y

# 降级setuptools
echo "🔧 配置setuptools..."
pip install setuptools==65.5.0

# 安装PyTorch (CUDA版本)
echo "🔥 安装PyTorch (CUDA版本)..."
pip install torch==2.7.1+cu118 torchvision==0.22.1+cu118 torchaudio==2.7.1+cu118 --index-url https://download.pytorch.org/whl/cu118

# 安装其他依赖
echo "📚 安装其他依赖..."
pip install ftfy==6.1.1 regex==2023.12.25 tqdm==4.66.1 Pillow==11.3.0
pip install git+https://github.com/openai/CLIP.git
pip install dassl==0.6.3

# 检查安装
echo "✅ 检查安装结果..."
python -c "
import torch
import torch.utils.tensorboard
import numpy
import scipy
import dassl
print('✅ 所有包导入成功!')
print(f'PyTorch版本: {torch.__version__}')
print(f'NumPy版本: {numpy.__version__}')
print(f'SciPy版本: {scipy.__version__}')
print(f'CUDA可用: {torch.cuda.is_available()}')
print(f'GPU数量: {torch.cuda.device_count()}')
"

# 显示GPU信息
if command -v nvidia-smi &> /dev/null; then
    echo "🎮 GPU信息:"
    nvidia-smi
else
    echo "⚠️  未检测到NVIDIA GPU"
fi

echo "
🎉 CoOp云服务器环境设置完成！

📋 接下来的步骤:
1. 克隆项目: git clone your_repo_url
2. 激活环境: conda activate coop
3. 下载数据集: python download_dataset.py eurosat
4. 运行训练: bash scripts/coop/main.sh eurosat rn50 end 16 1 False

💡 有用的命令:
- 查看GPU: nvidia-smi
- 后台运行: tmux new -s training
- 启动TensorBoard: tensorboard --logdir=output --host=0.0.0.0 --port=6006
- 监控日志: tail -f output/*/log.txt

🔗 TensorBoard访问:
- 本地隧道: ssh -L 6006:localhost:6006 username@server_ip
- 浏览器访问: http://localhost:6006
"

