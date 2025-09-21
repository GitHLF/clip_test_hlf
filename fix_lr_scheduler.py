#!/usr/bin/env python3
"""
修复dassl学习率调度器的兼容性问题
"""

import os
import sys

def fix_lr_scheduler():
    """修复学习率调度器兼容性问题"""

    # 找到dassl的lr_scheduler.py文件
    import dassl
    dassl_path = os.path.dirname(dassl.__file__)
    lr_scheduler_path = os.path.join(dassl_path, 'optim', 'lr_scheduler.py')

    print(f"修复文件: {lr_scheduler_path}")

    # 读取原文件
    with open(lr_scheduler_path, 'r') as f:
        content = f.read()

    # 备份原文件
    backup_path = lr_scheduler_path + '.backup'
    if not os.path.exists(backup_path):
        with open(backup_path, 'w') as f:
            f.write(content)
        print(f"已备份原文件到: {backup_path}")

    # 修复兼容性问题
    # 将 super().__init__(optimizer, last_epoch, verbose) 改为 super().__init__(optimizer, last_epoch)
    fixed_content = content.replace(
        'super().__init__(optimizer, last_epoch, verbose)',
        'super().__init__(optimizer, last_epoch)'
    )

    # 写入修复后的内容
    with open(lr_scheduler_path, 'w') as f:
        f.write(fixed_content)

    print("✅ 学习率调度器兼容性问题已修复")
    return True

def restore_lr_scheduler():
    """恢复原始的学习率调度器"""
    import dassl
    dassl_path = os.path.dirname(dassl.__file__)
    lr_scheduler_path = os.path.join(dassl_path, 'optim', 'lr_scheduler.py')
    backup_path = lr_scheduler_path + '.backup'

    if os.path.exists(backup_path):
        with open(backup_path, 'r') as f:
            content = f.read()

        with open(lr_scheduler_path, 'w') as f:
            f.write(content)

        print("✅ 已恢复原始学习率调度器")
        return True
    else:
        print("❌ 未找到备份文件")
        return False

if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "restore":
        restore_lr_scheduler()
    else:
        fix_lr_scheduler()
        print("\n🚀 现在可以运行CoOp训练了:")
        print("bash scripts/coop/main.sh eurosat rn50 end 16 1 False")
        print("\n📝 如需恢复原文件:")
        print("python fix_lr_scheduler.py restore")

