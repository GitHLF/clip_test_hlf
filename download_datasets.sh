#!/bin/bash

# CoOp数据集自动下载脚本
# 使用方法: bash download_datasets.sh

# 设置数据集根目录
DATA_ROOT="/Users/hlf/PycharmProjects/CoOp/datasets"
echo "📁 数据集将下载到: $DATA_ROOT"

# 创建根目录
mkdir -p "$DATA_ROOT"
cd "$DATA_ROOT"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 开始下载CoOp数据集...${NC}"

# 函数：下载并检查
download_and_extract() {
    local url=$1
    local filename=$2
    local target_dir=$3

    echo -e "${YELLOW}📥 下载 $filename...${NC}"

    if [ ! -f "$filename" ]; then
        curl -L -o "$filename" "$url"
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ 下载成功: $filename${NC}"
        else
            echo -e "${RED}❌ 下载失败: $filename${NC}"
            return 1
        fi
    else
        echo -e "${GREEN}✅ 文件已存在: $filename${NC}"
    fi

    # 解压
    if [ ! -d "$target_dir" ]; then
        echo -e "${YELLOW}📦 解压 $filename...${NC}"
        if [[ "$filename" == *.tar.gz ]]; then
            tar -xzf "$filename"
        elif [[ "$filename" == *.tgz ]]; then
            tar -xzf "$filename"
        elif [[ "$filename" == *.zip ]]; then
            unzip -q "$filename"
        fi
        echo -e "${GREEN}✅ 解压完成${NC}"
    else
        echo -e "${GREEN}✅ 目录已存在: $target_dir${NC}"
    fi
}

# 函数：下载Google Drive文件
download_gdrive() {
    local file_id=$1
    local filename=$2
    local target_path=$3

    if [ ! -f "$target_path" ]; then
        echo -e "${YELLOW}📥 下载 $filename (Google Drive)...${NC}"
        # 使用gdown下载Google Drive文件
        pip install gdown -q
        gdown "https://drive.google.com/uc?id=$file_id" -O "$target_path"
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ 下载成功: $filename${NC}"
        else
            echo -e "${RED}❌ 下载失败: $filename${NC}"
        fi
    else
        echo -e "${GREEN}✅ 文件已存在: $filename${NC}"
    fi
}

echo -e "\n${BLUE}=== 1. EuroSAT (最小，推荐开始) ===${NC}"
mkdir -p eurosat
cd eurosat
download_and_extract "http://madm.dfki.de/files/sentinel/EuroSAT.zip" "EuroSAT.zip" "2750"
download_gdrive "1Ip7yaCWFi0eaOFUGga0lUdVi_DDQth1o" "split_zhou_EuroSAT.json" "split_zhou_EuroSAT.json"
cd ..

echo -e "\n${BLUE}=== 2. DTD (纹理数据集) ===${NC}"
download_and_extract "https://www.robots.ox.ac.uk/~vgg/data/dtd/download/dtd-r1.0.1.tar.gz" "dtd-r1.0.1.tar.gz" "dtd"
if [ -d "dtd" ]; then
    cd dtd
    download_gdrive "1u3_QfB467jqHgNXC00UIzbLZRQCg2S7x" "split_zhou_DescribableTextures.json" "split_zhou_DescribableTextures.json"
    cd ..
fi

echo -e "\n${BLUE}=== 3. Caltech101 (经典数据集) ===${NC}"
mkdir -p caltech-101
cd caltech-101
download_and_extract "http://www.vision.caltech.edu/Image_Datasets/Caltech101/101_ObjectCategories.tar.gz" "101_ObjectCategories.tar.gz" "101_ObjectCategories"
download_gdrive "1hyarUivQE36mY6jSomru6Fjd-JzwcCzN" "split_zhou_Caltech101.json" "split_zhou_Caltech101.json"
cd ..

echo -e "\n${BLUE}=== 4. Oxford Pets ===${NC}"
mkdir -p oxford_pets
cd oxford_pets
download_and_extract "https://www.robots.ox.ac.uk/~vgg/data/pets/data/images.tar.gz" "images.tar.gz" "images"
download_and_extract "https://www.robots.ox.ac.uk/~vgg/data/pets/data/annotations.tar.gz" "annotations.tar.gz" "annotations"
download_gdrive "1501r8Ber4nNKvmlFVQZ8SeUHTcdTTEqs" "split_zhou_OxfordPets.json" "split_zhou_OxfordPets.json"
cd ..

echo -e "\n${BLUE}=== 5. Oxford Flowers ===${NC}"
mkdir -p oxford_flowers
cd oxford_flowers
download_and_extract "https://www.robots.ox.ac.uk/~vgg/data/flowers/102/102flowers.tgz" "102flowers.tgz" "jpg"
curl -L -o "imagelabels.mat" "https://www.robots.ox.ac.uk/~vgg/data/flowers/102/imagelabels.mat"
download_gdrive "1AkcxCXeK_RCGCEC_GvmWxjcjaNhu-at0" "cat_to_name.json" "cat_to_name.json"
download_gdrive "1Pp0sRXzZFZq15zVOzKjKBu4A9i01nozT" "split_zhou_OxfordFlowers.json" "split_zhou_OxfordFlowers.json"
cd ..

echo -e "\n${BLUE}=== 6. FGVC Aircraft ===${NC}"
download_and_extract "https://www.robots.ox.ac.uk/~vgg/data/fgvc-aircraft/archives/fgvc-aircraft-2013b.tar.gz" "fgvc-aircraft-2013b.tar.gz" "fgvc-aircraft-2013b"
if [ -d "fgvc-aircraft-2013b/data" ]; then
    mv fgvc-aircraft-2013b/data fgvc_aircraft
    rm -rf fgvc-aircraft-2013b
    echo -e "${GREEN}✅ 重命名为 fgvc_aircraft${NC}"
fi

echo -e "\n${BLUE}=== 7. Stanford Cars ===${NC}"
mkdir -p stanford_cars
cd stanford_cars
download_and_extract "http://ai.stanford.edu/~jkrause/car196/cars_train.tgz" "cars_train.tgz" "cars_train"
download_and_extract "http://ai.stanford.edu/~jkrause/car196/cars_test.tgz" "cars_test.tgz" "cars_test"
download_and_extract "https://ai.stanford.edu/~jkrause/cars/car_devkit.tgz" "car_devkit.tgz" "devkit"
curl -L -o "cars_test_annos_withlabels.mat" "http://ai.stanford.edu/~jkrause/car196/cars_test_annos_withlabels.mat"
download_gdrive "1ObCFbaAgVu0I-k_Au-gIUcefirdAuizT" "split_zhou_StanfordCars.json" "split_zhou_StanfordCars.json"
cd ..

echo -e "\n${YELLOW}⚠️  以下数据集较大，可选择下载：${NC}"

echo -e "\n${BLUE}=== 8. Food101 (较大) ===${NC}"
read -p "是否下载 Food101? (约5GB) [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    download_and_extract "https://data.vision.ee.ethz.ch/cvl/datasets_extra/food-101/food-101.tar.gz" "food-101.tar.gz" "food-101"
    if [ -d "food-101" ]; then
        cd food-101
        download_gdrive "1QK0tGi096I0Ba6kggatX1ee6dJFIcEJl" "split_zhou_Food101.json" "split_zhou_Food101.json"
        cd ..
    fi
fi

echo -e "\n${BLUE}=== 9. SUN397 (较大) ===${NC}"
read -p "是否下载 SUN397? (约37GB) [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    mkdir -p sun397
    cd sun397
    download_and_extract "http://vision.princeton.edu/projects/2010/SUN/SUN397.tar.gz" "SUN397.tar.gz" "SUN397"
    download_and_extract "https://vision.princeton.edu/projects/2010/SUN/download/Partitions.zip" "Partitions.zip" "."
    download_gdrive "1y2RD81BYuiyvebdN-JymPfyWYcd8_MUq" "split_zhou_SUN397.json" "split_zhou_SUN397.json"
    cd ..
fi

echo -e "\n${BLUE}=== 10. UCF101 (视频帧) ===${NC}"
read -p "是否下载 UCF101? (约2GB) [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    mkdir -p ucf101
    cd ucf101
    download_gdrive "10Jqome3vtUA2keJkNanAiFpgbyC9Hc2O" "UCF-101-midframes.zip" "UCF-101-midframes.zip"
    if [ -f "UCF-101-midframes.zip" ]; then
        unzip -q "UCF-101-midframes.zip"
    fi
    download_gdrive "1I0S0q91hJfsV9Gf4xDIjgDq4AqBNJb1y" "split_zhou_UCF101.json" "split_zhou_UCF101.json"
    cd ..
fi

echo -e "\n${RED}⚠️  ImageNet相关数据集需要手动下载：${NC}"
echo -e "${YELLOW}ImageNet: 需要在官网申请 https://image-net.org/${NC}"
echo -e "${YELLOW}ImageNetV2: https://s3-us-west-2.amazonaws.com/imagenetv2public/imagenetv2-matched-frequency.tar.gz${NC}"
echo -e "${YELLOW}ImageNet-Sketch: https://github.com/HaohanWang/ImageNet-Sketch${NC}"
echo -e "${YELLOW}ImageNet-A: https://github.com/hendrycks/natural-adv-examples${NC}"
echo -e "${YELLOW}ImageNet-R: https://github.com/hendrycks/imagenet-r${NC}"

echo -e "\n${GREEN}🎉 数据集下载完成！${NC}"
echo -e "${BLUE}📋 下载的数据集列表：${NC}"
ls -la "$DATA_ROOT"

echo -e "\n${YELLOW}📝 接下来的步骤：${NC}"
echo "1. 修改 scripts/coop/main.sh 中的 DATA 路径为: $DATA_ROOT"
echo "2. 运行测试: bash scripts/coop/main.sh eurosat rn50 end 16 1 False"
echo "3. 查看结果: python parse_test_res.py output/eurosat/CoOp/..."

