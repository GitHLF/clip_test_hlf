#!/usr/bin/env python3
"""
按需下载CoOp数据集脚本
使用方法: python download_dataset.py eurosat
"""

import os
import sys
import subprocess
import argparse

def download_eurosat():
    """下载EuroSAT数据集"""
    print("📥 下载EuroSAT数据集...")

    os.makedirs("datasets/eurosat", exist_ok=True)
    os.chdir("datasets/eurosat")

    # 下载数据集
    subprocess.run([
        "wget", "-c",
        "http://madm.dfki.de/files/sentinel/EuroSAT.zip"
    ])

    # 解压
    subprocess.run(["unzip", "-q", "EuroSAT.zip"])

    print("✅ EuroSAT数据集下载完成")
    os.chdir("../..")

def download_dtd():
    """下载DTD数据集"""
    print("📥 下载DTD数据集...")

    subprocess.run([
        "wget", "-c",
        "https://www.robots.ox.ac.uk/~vgg/data/dtd/download/dtd-r1.0.1.tar.gz"
    ])

    subprocess.run(["tar", "-xzf", "dtd-r1.0.1.tar.gz"])

    print("✅ DTD数据集下载完成")

def download_caltech101():
    """下载Caltech101数据集"""
    print("📥 下载Caltech101数据集...")

    os.makedirs("datasets/caltech-101", exist_ok=True)
    os.chdir("datasets/caltech-101")

    subprocess.run([
        "wget", "-c",
        "http://www.vision.caltech.edu/Image_Datasets/Caltech101/101_ObjectCategories.tar.gz"
    ])

    subprocess.run(["tar", "-xzf", "101_ObjectCategories.tar.gz"])

    print("✅ Caltech101数据集下载完成")
    os.chdir("../..")

def download_oxford_pets():
    """下载Oxford Pets数据集"""
    print("📥 下载Oxford Pets数据集...")

    os.makedirs("datasets/oxford_pets", exist_ok=True)
    os.chdir("datasets/oxford_pets")

    # 下载图像
    subprocess.run([
        "wget", "-c",
        "https://www.robots.ox.ac.uk/~vgg/data/pets/data/images.tar.gz"
    ])
    subprocess.run(["tar", "-xzf", "images.tar.gz"])

    # 下载标注
    subprocess.run([
        "wget", "-c",
        "https://www.robots.ox.ac.uk/~vgg/data/pets/data/annotations.tar.gz"
    ])
    subprocess.run(["tar", "-xzf", "annotations.tar.gz"])

    print("✅ Oxford Pets数据集下载完成")
    os.chdir("../..")

def download_oxford_flowers():
    """下载Oxford Flowers数据集"""
    print("📥 下载Oxford Flowers数据集...")

    os.makedirs("datasets/oxford_flowers", exist_ok=True)
    os.chdir("datasets/oxford_flowers")

    subprocess.run([
        "wget", "-c",
        "https://www.robots.ox.ac.uk/~vgg/data/flowers/102/102flowers.tgz"
    ])
    subprocess.run(["tar", "-xzf", "102flowers.tgz"])

    subprocess.run([
        "wget", "-c",
        "https://www.robots.ox.ac.uk/~vgg/data/flowers/102/imagelabels.mat"
    ])

    print("✅ Oxford Flowers数据集下载完成")
    os.chdir("../..")

DATASETS = {
    'eurosat': download_eurosat,
    'dtd': download_dtd,
    'caltech101': download_caltech101,
    'oxford_pets': download_oxford_pets,
    'oxford_flowers': download_oxford_flowers,
}

def main():
    parser = argparse.ArgumentParser(description='下载CoOp数据集')
    parser.add_argument('dataset', choices=list(DATASETS.keys()) + ['all'],
                       help='要下载的数据集名称')

    args = parser.parse_args()

    if args.dataset == 'all':
        for name, func in DATASETS.items():
            print(f"\n🚀 下载 {name}...")
            func()
    else:
        DATASETS[args.dataset]()

    print(f"\n🎉 数据集下载完成！")
    print(f"📋 可用数据集:")
    for name in DATASETS.keys():
        if os.path.exists(f"datasets/{name}") or os.path.exists(f"datasets/{name.replace('_', '-')}"):
            print(f"  ✅ {name}")
        else:
            print(f"  ❌ {name}")

if __name__ == "__main__":
    main()

