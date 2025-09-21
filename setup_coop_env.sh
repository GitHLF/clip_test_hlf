#!/bin/bash

# CoOp环境自动设置脚本
# 使用方法: bash setup_coop_env.sh

echo "🚀 开始设置CoOp环境..."
echo "基于修复后的版本配置"

# 检查conda是否安装
if ! command -v conda &> /dev/null; then
    echo "❌ 错误: 未找到conda，请先安装Anaconda或Miniconda"
    exit 1
fi

# 设置颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}📋 环境配置信息:${NC}"
echo "  Python: 3.9.15"
echo "  NumPy: 1.24.3"
echo "  SciPy: 1.10.1"
echo "  TensorBoard: 2.11.2"
echo "  Protobuf: 3.19.6"
echo "  PyTorch: 2.7.1"
echo "  setuptools: 65.5.0"

# 询问是否继续
read -p "是否继续安装? [y/N]: " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "安装已取消"
    exit 0
fi

# 检测操作系统
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
    SHELL_RC="$HOME/.zshrc"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
    SHELL_RC="$HOME/.bashrc"
else
    echo -e "${YELLOW}⚠️  未知操作系统，默认使用Linux配置${NC}"
    OS="linux"
    SHELL_RC="$HOME/.bashrc"
fi

echo -e "${BLUE}🔧 步骤1: 创建conda环境${NC}"
conda create -n coop python=3.9.15 -y
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 创建conda环境失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤2: 设置环境变量${NC}"
export KMP_DUPLICATE_LIB_OK=TRUE
if ! grep -q "KMP_DUPLICATE_LIB_OK" "$SHELL_RC"; then
    echo 'export KMP_DUPLICATE_LIB_OK=TRUE' >> "$SHELL_RC"
    echo -e "${GREEN}✅ 已添加环境变量到 $SHELL_RC${NC}"
else
    echo -e "${YELLOW}⚠️  环境变量已存在${NC}"
fi

echo -e "${BLUE}🔧 步骤3: 激活环境并安装科学计算包${NC}"
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate coop

# 安装科学计算包
conda install -c conda-forge numpy=1.24.3 scipy=1.10.1 -y
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 安装科学计算包失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤4: 安装TensorBoard相关包${NC}"
conda install -c conda-forge tensorboard=2.11.2 protobuf=3.19.6 -y
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 安装TensorBoard失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤5: 降级setuptools${NC}"
pip install setuptools==65.5.0
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 安装setuptools失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤6: 安装PyTorch${NC}"
if [ "$OS" = "macos" ]; then
    echo "安装macOS版本PyTorch..."
    pip install torch==2.7.1 torchvision==0.22.1 torchaudio==2.7.1
else
    echo "安装Linux CUDA版本PyTorch..."
    pip install torch==2.7.1+cu118 torchvision==0.22.1+cu118 torchaudio==2.7.1+cu118 --index-url https://download.pytorch.org/whl/cu118
fi

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 安装PyTorch失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤7: 安装其他依赖${NC}"
pip install ftfy==6.1.1 regex==2023.12.25 tqdm==4.66.1 Pillow==11.3.0
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 安装基础依赖失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤8: 安装CLIP${NC}"
pip install git+https://github.com/openai/CLIP.git
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 安装CLIP失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤9: 安装dassl${NC}"
pip install dassl==0.6.3
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 安装dassl失败${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 步骤10: 验证安装${NC}"
python -c "
import torch
import torch.utils.tensorboard
import numpy
import scipy
import dassl
print('✅ 所有包导入成功!')
print(f'PyTorch: {torch.__version__}')
print(f'NumPy: {numpy.__version__}')
print(f'SciPy: {scipy.__version__}')
print(f'CUDA可用: {torch.cuda.is_available()}')
"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}🎉 CoOp环境设置完成!${NC}"
    echo -e "${YELLOW}📝 使用说明:${NC}"
    echo "1. 激活环境: conda activate coop"
    echo "2. 运行训练: bash scripts/coop/main.sh eurosat rn50 end 16 1 False"
    echo "3. 启动TensorBoard: tensorboard --logdir=output"
    echo ""
    echo -e "${BLUE}💡 重要提示:${NC}"
    echo "- 环境变量已添加到 $SHELL_RC"
    echo "- 重新打开终端或运行 'source $SHELL_RC' 使环境变量生效"
else
    echo -e "${RED}❌ 验证失败，请检查安装过程${NC}"
    exit 1
fi

