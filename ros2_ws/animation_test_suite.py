#!/usr/bin/env python3

"""
统一的动画系统测试套件
整合了所有测试功能：基本测试、实际动画测试和系统验证
"""

import rclpy
from rclpy.node import Node
from std_msgs.msg import String
import time
import argparse


class AnimationTestSuite(Node):
    def __init__(self):
        super().__init__('animation_test_suite')
        
        # 发布动画选择消息
        self.animation_publisher = self.create_publisher(
            String,
            '/animation_controller_py/animation_select',
            10
        )
        
        # 等待系统初始化
        time.sleep(2.0)
        self.get_logger().info("动画测试套件已准备就绪")
    
    def switch_animation(self, animation_name: str, wait_time: float = 3.0):
        """切换到指定动画并等待"""
        msg = String()
        msg.data = animation_name
        
        self.get_logger().info(f"正在切换到动画: {animation_name}")
        self.animation_publisher.publish(msg)
        
        # 等待动画处理
        time.sleep(wait_time)
    
    def run_basic_test(self):
        """运行基础功能测试"""
        print("\n=== 基础功能测试 ===")
        print("测试控制器切换功能...")
        
        # 测试不存在的动画（验证系统响应）
        self.switch_animation("test_animation", 1.0)
        self.switch_animation("another_animation", 1.0)
        
        print("基础测试完成！")
    
    def run_real_animations_test(self):
        """运行实际动画测试"""
        print("\n=== 实际动画测试 ===")
        print("将依次播放系统中存在的动画...")
        
        # 系统中实际存在的动画列表
        available_animations = [
            "knees_recording_2025-09-04_16-15-44_0",
            "swim_recording_2025-09-04_16-10-45_0", 
            "twerk_recording_2025-09-04_16-14-51_0"
        ]
        
        for i, anim_name in enumerate(available_animations, 1):
            print(f"\n测试 {i}: 播放动画 '{anim_name}'...")
            self.switch_animation(anim_name, 5.0)
        
        print("实际动画测试完成！")
    
    def run_custom_animation_test(self, animation_name: str):
        """运行自定义动画测试"""
        print(f"\n=== 自定义动画测试 ===")
        print(f"播放指定动画: {animation_name}")
        
        self.switch_animation(animation_name, 5.0)
        print("自定义动画测试完成！")
    
    def run_all_tests(self):
        """运行所有测试"""
        print("\n🎬 开始完整的动画系统测试")
        
        # 基础测试
        self.run_basic_test()
        
        # 实际动画测试
        self.run_real_animations_test()
        
        print("\n✅ 所有测试完成！")
        print("\n📊 预期行为验证:")
        print("1. 神经控制器应该停用")
        print("2. 前向命令控制器应该激活")
        print("3. 动画应该开始播放")
        print("4. 动画完成后控制器应该切换回")


def main():
    parser = argparse.ArgumentParser(description='动画系统测试套件')
    parser.add_argument('--mode', choices=['basic', 'real', 'custom', 'all'], 
                       default='all', help='测试模式')
    parser.add_argument('--animation', type=str, 
                       help='自定义动画名称（用于custom模式）')
    parser.add_argument('--wait-time', type=float, default=3.0,
                       help='动画等待时间（秒）')
    
    args = parser.parse_args()
    
    rclpy.init()
    tester = AnimationTestSuite()
    
    try:
        if args.mode == 'basic':
            tester.run_basic_test()
        elif args.mode == 'real':
            tester.run_real_animations_test()
        elif args.mode == 'custom' and args.animation:
            tester.run_custom_animation_test(args.animation)
        else:
            tester.run_all_tests()
            
    except KeyboardInterrupt:
        print("\n测试被用户中断")
    except Exception as e:
        print(f"测试失败，错误: {e}")
    finally:
        tester.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()