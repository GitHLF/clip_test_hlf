# CoOp环境配置指南

## 📋 **修复后的环境配置总结**

经过完整的调试和修复，我们解决了以下问题：
- ✅ TensorBoard导入错误 (`TypeError: bases must be types`)
- ✅ pkg_resources警告
- ✅ NumPy/SciPy版本冲突
- ✅ OpenMP库冲突
- ✅ CoOp trainer注册问题

## 🔧 **关键版本配置**

| 组件 | 版本 | 安装方式 | 说明 |
|------|------|----------|------|
| **Python** | 3.9.15 | conda | 基础环境 |
| **NumPy** | 1.24.3 | conda | 不能用2.0+，会与scipy冲突 |
| **SciPy** | 1.10.1 | conda | 与NumPy 1.24.3兼容 |
| **TensorBoard** | 2.11.2 | conda | 稳定版本 |
| **Protobuf** | 3.19.6 | conda | 不能用3.20+，会有类型错误 |
| **PyTorch** | 2.7.1 | pip | CPU版本(macOS) / CUDA版本(Linux) |
| **setuptools** | 65.5.0 | pip | 解决pkg_resources警告 |
| **dassl** | 0.6.3 | pip | CoOp框架依赖 |

## 🚀 **快速安装**

### **方法1: 使用自动安装脚本**

#### **本地环境 (macOS/Linux)**
```bash
bash setup_coop_env.sh
```

#### **云服务器环境**
```bash
bash setup_coop_cloud.sh
```

### **方法2: 手动安装**

#### **1. 创建环境**
```bash
conda create -n coop python=3.9.15 -y
conda activate coop
```

#### **2. 设置环境变量**
```bash
export KMP_DUPLICATE_LIB_OK=TRUE
echo 'export KMP_DUPLICATE_LIB_OK=TRUE' >> ~/.bashrc  # Linux
echo 'export KMP_DUPLICATE_LIB_OK=TRUE' >> ~/.zshrc   # macOS
```

#### **3. 安装科学计算包**
```bash
conda install -c conda-forge numpy=1.24.3 scipy=1.10.1 -y
```

#### **4. 安装TensorBoard**
```bash
conda install -c conda-forge tensorboard=2.11.2 protobuf=3.19.6 -y
```

#### **5. 降级setuptools**
```bash
pip install setuptools==65.5.0
```

#### **6. 安装PyTorch**
```bash
# macOS (CPU版本)
pip install torch==2.7.1 torchvision==0.22.1 torchaudio==2.7.1

# Linux (CUDA版本)
pip install torch==2.7.1+cu118 torchvision==0.22.1+cu118 torchaudio==2.7.1+cu118 --index-url https://download.pytorch.org/whl/cu118
```

#### **7. 安装其他依赖**
```bash
pip install ftfy==6.1.1 regex==2023.12.25 tqdm==4.66.1 Pillow==11.3.0
pip install git+https://github.com/openai/CLIP.git
pip install dassl==0.6.3
```

## 🔍 **验证安装**

```bash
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
```

## 📊 **TensorBoard使用**

### **启动TensorBoard**
```bash
# 本地使用
tensorboard --logdir=output

# 云服务器使用
tensorboard --logdir=output --host=0.0.0.0 --port=6006
```

### **远程访问TensorBoard**
```bash
# 在本地建立SSH隧道
ssh -L 6006:localhost:6006 username@server_ip

# 然后在浏览器访问
http://localhost:6006
```

## 🎯 **运行CoOp训练**

```bash
# 激活环境
conda activate coop

# 运行训练 (现在使用原始train.py，支持TensorBoard)
bash scripts/coop/main.sh eurosat rn50 end 16 1 False

# 后台运行 (推荐)
tmux new -s coop_training
bash scripts/coop/main.sh eurosat rn50 end 16 1 False
# Ctrl+B, D 分离会话
```

## 📁 **文件说明**

| 文件 | 用途 |
|------|------|
| `requirements_fixed.txt` | 详细的版本配置说明 |
| `setup_coop_env.sh` | 本地环境自动安装脚本 |
| `setup_coop_cloud.sh` | 云服务器环境自动安装脚本 |
| `download_dataset.py` | 按需下载数据集脚本 |
| `train.py` | 原始训练脚本 (支持TensorBoard) |
| `train_no_tensorboard.py` | 备用训练脚本 (禁用TensorBoard) |

## ⚠️ **重要注意事项**

1. **环境变量**: 必须设置 `KMP_DUPLICATE_LIB_OK=TRUE` 解决OpenMP冲突
2. **版本锁定**: 不要随意升级NumPy、Protobuf等关键包
3. **安装顺序**: 先用conda安装科学计算包，再用pip安装PyTorch
4. **GPU支持**: 云服务器使用CUDA版本PyTorch，本地macOS使用CPU版本

## 🐛 **常见问题**

### **Q: TensorBoard导入失败**
A: 检查protobuf版本，确保使用3.19.6

### **Q: pkg_resources警告**
A: 降级setuptools到65.5.0

### **Q: NumPy版本冲突**
A: 使用NumPy 1.24.3，不要使用2.0+

### **Q: OpenMP错误**
A: 设置环境变量 `export KMP_DUPLICATE_LIB_OK=TRUE`

## 🎉 **成功标志**

当你看到以下输出时，说明环境配置成功：
```
✅ 所有包导入成功!
PyTorch: 2.7.1
NumPy: 1.24.3
SciPy: 1.10.1
CUDA可用: True  # 云服务器应该显示True

