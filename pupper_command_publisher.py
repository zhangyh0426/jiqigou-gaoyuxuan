#!/usr/bin/env python3
"""
机器狗控制命令发布器
Pupper Robot Control Command Publisher

功能说明 (Function Description):
- 提供简单的命令行界面控制机器狗
- 发布站立、坐下、行走等命令

作者 (Author): AI 助手
日期 (Date): 2025
"""

import rclpy
from rclpy.node import Node
from std_msgs.msg import String
import time


class PupperCommandPublisher(Node):
    """机器狗命令发布器 (Pupper Command Publisher)"""
    
    def __init__(self):
        super().__init__('pupper_command_publisher')
        
        # 创建命令发布器 (Create Command Publisher)
        self.command_pub = self.create_publisher(String, '/simple_command', 10)
        
        self.get_logger().info('机器狗命令发布器已启动 (Pupper Command Publisher Started)')
        self.get_logger().info('=' * 50)
        self.get_logger().info('可用命令 (Available Commands):')
        self.get_logger().info('  stand - 站立 (Stand Up)')
        self.get_logger().info('  sit   - 坐下 (Sit Down)')
        self.get_logger().info('  walk  - 开始行走 (Start Walking)')
        self.get_logger().info('  stop  - 停止行走 (Stop Walking)')
        self.get_logger().info('  quit  - 退出 (Quit)')
        self.get_logger().info('=' * 50)
        
    def publish_command(self, command):
        """发布命令 (Publish Command)"""
        msg = String()
        msg.data = command
        self.command_pub.publish(msg)
        self.get_logger().info(f'已发布命令 (Published Command): {command}')
        
    def run_interactive(self):
        """运行交互式命令行 (Run Interactive Command Line)"""
        self.get_logger().info('请输入命令 (Please Enter Command):')
        
        while rclpy.ok():
            try:
                # 获取用户输入 (Get User Input)
                user_input = input('>>> ').strip().lower()
                
                if user_input == 'quit':
                    self.get_logger().info('退出程序 (Exiting Program)')
                    break
                elif user_input in ['stand', 'sit', 'walk', 'stop']:
                    self.publish_command(user_input)
                    time.sleep(0.1)  # 短暂延迟确保命令发送 (Short Delay to Ensure Command Sending)
                elif user_input == 'help':
                    self.show_help()
                elif user_input == 'demo':
                    self.run_demo()
                else:
                    self.get_logger().warn(f'未知命令 (Unknown Command): {user_input}')
                    self.get_logger().info('输入"help"查看帮助 (Type "help" for help)')
                    
            except KeyboardInterrupt:
                self.get_logger().info('\n用户中断，退出程序 (User Interrupted, Exiting Program)')
                break
            except Exception as e:
                self.get_logger().error(f'输入错误 (Input Error): {e}')
                
    def show_help(self):
        """显示帮助信息 (Show Help Information)"""
        self.get_logger().info('=' * 50)
        self.get_logger().info('命令帮助 (Command Help):')
        self.get_logger().info('  stand - 让机器狗站立 (Make Pupper Stand Up)')
        self.get_logger().info('  sit   - 让机器狗坐下 (Make Pupper Sit Down)')
        self.get_logger().info('  walk  - 让机器狗开始行走 (Make Pupper Start Walking)')
        self.get_logger().info('  stop  - 让机器狗停止行走 (Make Pupper Stop Walking)')
        self.get_logger().info('  demo  - 运行演示序列 (Run Demo Sequence)')
        self.get_logger().info('  quit  - 退出程序 (Exit Program)')
        self.get_logger().info('  help  - 显示此帮助 (Show This Help)')
        self.get_logger().info('=' * 50)
        
    def run_demo(self):
        """运行演示序列 (Run Demo Sequence)"""
        self.get_logger().info('开始运行演示序列 (Starting Demo Sequence)')
        
        commands = [
            ('stand', 3),   # 站立3秒 (Stand for 3 seconds)
            ('walk', 5),    # 行走5秒 (Walk for 5 seconds)
            ('stop', 2),    # 停止2秒 (Stop for 2 seconds)
            ('sit', 3),     # 坐下3秒 (Sit for 3 seconds)
            ('stand', 2),   # 站立2秒 (Stand for 2 seconds)
        ]
        
        for command, duration in commands:
            self.get_logger().info(f'执行命令 (Executing): {command} ({duration}秒/seconds)')
            self.publish_command(command)
            time.sleep(duration)
            
        self.get_logger().info('演示序列完成 (Demo Sequence Completed)')


def main(args=None):
    """主函数 (Main Function)"""
    rclpy.init(args=args)
    
    try:
        publisher = PupperCommandPublisher()
        
        # 运行交互式命令行 (Run Interactive Command Line)
        publisher.run_interactive()
        
    except Exception as e:
        publisher.get_logger().error(f'程序异常 (Program Exception): {e}')
    finally:
        # 清理 (Cleanup)
        if 'publisher' in locals():
            publisher.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()


if __name__ == '__main__':
    main()