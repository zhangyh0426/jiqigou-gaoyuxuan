#!/usr/bin/env python3
"""
机器狗站立行走功能测试脚本
Pupper Stand-Walk Function Test Script

功能说明 (Function Description):
- 测试站立、坐下、行走功能
- 验证控制器响应
- 记录测试数据

作者 (Author): AI 助手
日期 (Date): 2025
"""

import rclpy
from rclpy.node import Node
from std_msgs.msg import String, Float64MultiArray
from sensor_msgs.msg import JointState
import time
import numpy as np
from datetime import datetime


class PupperStandWalkTester(Node):
    """机器狗站立行走测试器 (Pupper Stand-Walk Tester)"""
    
    def __init__(self):
        super().__init__('pupper_stand_walk_tester')
        
        # 测试参数 (Test Parameters)
        self.declare_parameter('test_duration', 30.0)  # 测试持续时间 (Test Duration) [s]
        self.declare_parameter('command_interval', 3.0)  # 命令间隔 (Command Interval) [s]
        
        self.test_duration = self.get_parameter('test_duration').value
        self.command_interval = self.get_parameter('command_interval').value
        
        # 发布器和订阅器 (Publishers and Subscribers)
        self.command_pub = self.create_publisher(String, '/simple_command', 10)
        self.joint_state_sub = self.create_subscription(
            JointState, '/joint_states', self.joint_state_callback, 10
        )
        self.position_sub = self.create_subscription(
            Float64MultiArray, '/forward_position_controller/commands', self.position_callback, 10
        )
        
        # 数据记录 (Data Recording)
        self.joint_positions = []
        self.command_history = []
        self.start_time = time.time()
        self.test_start_time = None
        
        # 测试序列 (Test Sequence)
        self.test_sequence = [
            ('stand', 4.0),
            ('walk', 6.0),
            ('stop', 2.0),
            ('sit', 4.0),
            ('stand', 3.0),
            ('walk', 5.0),
            ('stop', 2.0),
            ('sit', 3.0)
        ]
        
        self.current_sequence_index = 0
        self.sequence_start_time = None
        
        # 定时器 (Timer)
        self.test_timer = self.create_timer(0.1, self.test_loop)  # 10Hz测试循环
        
        self.get_logger().info('机器狗站立行走测试器已启动 (Pupper Stand-Walk Tester Started)')
        self.get_logger().info(f'测试序列包含 {len(self.test_sequence)} 个步骤 (Test sequence contains {len(self.test_sequence)} steps)')
        
    def joint_state_callback(self, msg):
        """关节状态回调 (Joint State Callback)"""
        current_time = time.time() - self.start_time
        joint_data = {
            'time': current_time,
            'positions': list(msg.position),
            'velocities': list(msg.velocity) if msg.velocity else [],
            'effort': list(msg.effort) if msg.effort else []
        }
        self.joint_positions.append(joint_data)
        
    def position_callback(self, msg):
        """位置命令回调 (Position Command Callback)"""
        current_time = time.time() - self.start_time
        if len(msg.data) >= 12:  # 确保数据长度足够
            position_data = {
                'time': current_time,
                'target_positions': list(msg.data[:12])
            }
            # 这里可以记录目标位置数据
            
    def test_loop(self):
        """测试循环 (Test Loop)"""
        current_time = time.time()
        
        # 初始化测试开始时间 (Initialize Test Start Time)
        if self.test_start_time is None:
            self.test_start_time = current_time
            self.sequence_start_time = current_time
            self.get_logger().info('测试开始 (Test Started)')
            
        elapsed_time = current_time - self.test_start_time
        
        # 检查测试是否完成 (Check if Test is Complete)
        if elapsed_time >= self.test_duration:
            self.finish_test()
            return
            
        # 执行测试序列 (Execute Test Sequence)
        if self.current_sequence_index < len(self.test_sequence):
            command, duration = self.test_sequence[self.current_sequence_index]
            sequence_elapsed = current_time - self.sequence_start_time
            
            if sequence_elapsed >= duration:
                # 执行下一个命令 (Execute Next Command)
                self.execute_command(command)
                self.current_sequence_index += 1
                self.sequence_start_time = current_time
                
                # 如果序列完成，重新开始 (If Sequence Complete, Restart)
                if self.current_sequence_index >= len(self.test_sequence):
                    self.current_sequence_index = 0
                    self.get_logger().info('测试序列完成，重新开始 (Test Sequence Complete, Restarting)')
                    
    def execute_command(self, command):
        """执行命令 (Execute Command)"""
        msg = String()
        msg.data = command
        self.command_pub.publish(msg)
        
        timestamp = time.time() - self.start_time
        self.command_history.append({
            'time': timestamp,
            'command': command
        })
        
        self.get_logger().info(f'执行命令 (Executing Command): {command} at {timestamp:.2f}s')
        
    def finish_test(self):
        """完成测试 (Finish Test)"""
        self.get_logger().info('测试完成，正在保存数据 (Test Complete, Saving Data)')
        
        # 保存测试数据 (Save Test Data)
        self.save_test_data()
        
        # 停止定时器 (Stop Timer)
        self.test_timer.cancel()
        
        # 分析测试结果 (Analyze Test Results)
        self.analyze_results()
        
    def save_test_data(self):
        """保存测试数据 (Save Test Data)"""
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
        filename = f'test_data_{timestamp}.txt'
        
        try:
            with open(filename, 'w') as f:
                f.write('机器狗站立行走测试数据 (Pupper Stand-Walk Test Data)\n')
                f.write(f'测试时间 (Test Time): {datetime.now()}\n')
                f.write(f'总记录点数 (Total Data Points): {len(self.joint_positions)}\n')
                f.write('\n命令历史 (Command History):\n')
                
                for cmd in self.command_history:
                    f.write(f"  {cmd['time']:.2f}s: {cmd['command']}\n")
                    
                f.write('\n关节位置数据示例 (Joint Position Data Sample):\n')
                if self.joint_positions:
                    for i, data in enumerate(self.joint_positions[:10]):  # 只保存前10个数据点
                        f.write(f"  时间 (Time): {data['time']:.2f}s\n")
                        f.write(f"  位置 (Positions): {data['positions'][:6]}...\n")  # 只显示前6个关节
                        
            self.get_logger().info(f'测试数据已保存到 (Test Data Saved to): {filename}')
            
        except Exception as e:
            self.get_logger().error(f'保存数据失败 (Failed to Save Data): {e}')
            
    def analyze_results(self):
        """分析测试结果 (Analyze Test Results)"""
        self.get_logger().info('开始分析测试结果 (Starting Test Result Analysis)')
        
        if not self.joint_positions:
            self.get_logger().warn('没有关节位置数据可供分析 (No Joint Position Data for Analysis)')
            return
            
        # 基本统计 (Basic Statistics)
        total_time = self.joint_positions[-1]['time'] - self.joint_positions[0]['time']
        avg_update_rate = len(self.joint_positions) / total_time if total_time > 0 else 0
        
        self.get_logger().info(f'测试持续时间 (Test Duration): {total_time:.2f}s')
        self.get_logger().info(f'平均更新频率 (Average Update Rate): {avg_update_rate:.2f}Hz')
        self.get_logger().info(f'总记录点数 (Total Data Points): {len(self.joint_positions)}')
        
        # 关节运动范围分析 (Joint Movement Range Analysis)
        if len(self.joint_positions) > 0:
            joint_count = len(self.joint_positions[0]['positions'])
            
            for joint_idx in range(min(4, joint_count)):  # 只分析前4个关节
                positions = [data['positions'][joint_idx] for data in self.joint_positions]
                min_pos = min(positions)
                max_pos = max(positions)
                
                self.get_logger().info(f'关节 {joint_idx} (Joint {joint_idx}):')
                self.get_logger().info(f'  最小位置 (Min Position): {min_pos:.3f} rad')
                self.get_logger().info(f'  最大位置 (Max Position): {max_pos:.3f} rad')
                self.get_logger().info(f'  运动范围 (Range): {max_pos - min_pos:.3f} rad')
                
        self.get_logger().info('测试结果分析完成 (Test Result Analysis Complete)')


def main(args=None):
    """主函数 (Main Function)"""
    rclpy.init(args=args)
    
    try:
        tester = PupperStandWalkTester()
        
        # 运行测试 (Run Test)
        rclpy.spin(tester)
        
    except KeyboardInterrupt:
        tester.get_logger().info('用户中断测试 (User Interrupted Test)')
    except Exception as e:
        tester.get_logger().error(f'测试异常 (Test Exception): {e}')
    finally:
        # 清理 (Cleanup)
        if 'tester' in locals():
            tester.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()


if __name__ == '__main__':
    main()