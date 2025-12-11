#!/usr/bin/env python3
"""
机器狗简单站立和行走控制脚本
Simple Stand and Walk Controller for Pupper Robot

功能说明 (Function Description):
- 实现机器狗站立姿态控制
- 实现简单的步态控制
- 提供用户交互界面

作者 (Author): AI 助手
日期 (Date): 2025
"""

import time
import numpy as np
import rclpy
from rclpy.node import Node
from std_msgs.msg import Float64MultiArray, String
from rcl_interfaces.srv import SetParameters
from rcl_interfaces.msg import Parameter, ParameterValue, SetParametersResult, ParameterType
from sensor_msgs.msg import JointState
from controller_manager_msgs.srv import SwitchController


class SimpleStandWalkController(Node):
    """简单的站立和行走控制器 (Simple Stand and Walk Controller)"""
    
    def __init__(self):
        super().__init__('simple_stand_walk_controller')
        
        # 关节名称定义 (Joint Names Definition)
        self.joint_names = [
            "leg_front_r_1", "leg_front_r_2", "leg_front_r_3",
            "leg_front_l_1", "leg_front_l_2", "leg_front_l_3", 
            "leg_back_r_1", "leg_back_r_2", "leg_back_r_3",
            "leg_back_l_1", "leg_back_l_2", "leg_back_l_3"
        ]
        
        # 控制参数 (Control Parameters)
        self.declare_parameter('kp', 50.0)
        self.declare_parameter('kd', 2.0)
        self.declare_parameter('auto_walk_delay', 1.0)
        
        self.kp = self.get_parameter('kp').value
        self.kd = self.get_parameter('kd').value
        self.auto_walk_delay = float(self.get_parameter('auto_walk_delay').value)
        
        # 预设关节角度 (Preset Joint Angles)
        # 站立姿态 (Standing Pose)
        self.standing_pose = np.array([
            0.26, 0.0, -0.52,  # 右前腿 (Right Front Leg)
            -0.26, 0.0, 0.52,  # 左前腿 (Left Front Leg)  
            0.26, 0.0, -0.52,  # 右后腿 (Right Back Leg)
            -0.26, 0.0, 0.52   # 左后腿 (Left Back Leg)
        ])
        
        # 坐下姿态 (Sitting Pose)
        self.sitting_pose = np.array([
            0.26, 0.5, -1.0,   # 右前腿 (Right Front Leg)
            -0.26, 0.5, 1.0,   # 左前腿 (Left Front Leg)
            0.26, 0.3, -0.8,  # 右后腿 (Right Back Leg)
            -0.26, 0.3, 0.8   # 左后腿 (Left Back Leg)
        ])
        
        # 步态参数
        self.declare_parameter('gait_frequency', 0.8)
        self.declare_parameter('gait_amplitude', 0.16)
        self.declare_parameter('lift_ratio', 0.5)
        self.declare_parameter('transition_rate', 0.05)
        self.declare_parameter('abduction_offset_scale', 1.0)
        self.declare_parameter('ramp_time', 3.0)

        self.gait_frequency = float(self.get_parameter('gait_frequency').value)
        self.gait_amplitude = float(self.get_parameter('gait_amplitude').value)
        self.lift_ratio = float(self.get_parameter('lift_ratio').value)
        self.transition_rate = float(self.get_parameter('transition_rate').value)
        self.abduction_offset_scale = float(self.get_parameter('abduction_offset_scale').value)
        self.ramp_time = float(self.get_parameter('ramp_time').value)

        # 关节限位
        self.joint_upper_limits = np.array([
            2.51, 3.14, 0.71,
            1.22, 0.42, 2.79,
            2.51, 3.14, 0.71,
            1.22, 0.42, 2.79,
        ])
        self.joint_lower_limits = np.array([
            -1.22, -0.42, -2.79,
            -2.51, -3.14, -0.71,
            -1.22, -0.42, -2.79,
            -2.51, -3.14, -0.71,
        ])
        
        # 状态变量 (State Variables)
        self.current_pose = self.sitting_pose.copy()
        self.is_standing = False
        self.is_walking = False
        self.is_estopped = False
        self.start_time = time.time()
        self.stand_start_time = None
        self.walk_start_time = None
        
        # 发布器 (Publishers)
        self.position_pub = self.create_publisher(
            Float64MultiArray, 
            '/forward_position_controller/commands', 
            10
        )
        
        self.kp_pub = self.create_publisher(
            Float64MultiArray, 
            '/forward_kp_controller/commands', 
            10
        )
        
        self.kd_pub = self.create_publisher(
            Float64MultiArray, 
            '/forward_kd_controller/commands', 
            10
        )
        
        # 订阅器 (Subscribers)
        self.command_sub = self.create_subscription(
            String,
            '/simple_command',
            self.command_callback,
            10
        )
        self.param_sub = self.create_subscription(
            String,
            '/stand_walk_params',
            self.param_update_callback,
            10
        )
        
        # 服务客户端 (Service Client)
        self.controller_switch_client = self.create_client(
            SwitchController, 
            '/controller_manager/switch_controller'
        )
        
        # 控制循环定时器
        self.control_timer = self.create_timer(0.01, self.control_loop)

        self.get_logger().info('简单站立行走控制器已启动 (Simple Stand Walk Controller Started)')
        self.get_logger().info('可用命令 (Available Commands):')
        self.get_logger().info('  "stand" - 站立 (Stand Up)')
        self.get_logger().info('  "sit" - 坐下 (Sit Down)')
        self.get_logger().info('  "walk" - 开始行走 (Start Walking)')
        self.get_logger().info('  "stop" - 停止行走 (Stop Walking)')

        self.set_params_srv = self.create_service(
            SetParameters,
            '/stand_walk_set_params',
            self.handle_set_params,
        )
        
    def command_callback(self, msg):
        """处理命令消息 (Process Command Message)"""
        command = msg.data.lower().strip()
        self.get_logger().info(f'收到命令 (Received Command): {command}')
        
        if command == 'stand':
            self.stand_up()
        elif command == 'sit':
            self.sit_down()
        elif command == 'walk':
            self.start_walking()
        elif command == 'stop':
            self.stop_walking()
        elif command == 'estop':
            self.estop()
        else:
            self.get_logger().warn(f'未知命令 (Unknown Command): {command}')
    
    def switch_to_forward_control(self):
        if not self.controller_switch_client.wait_for_service(timeout_sec=5.0):
            self.get_logger().error('控制器切换服务不可用')
            return False

        request = SwitchController.Request()
        request.activate_controllers = [
            'forward_position_controller',
            'forward_kp_controller',
            'forward_kd_controller',
        ]
        request.deactivate_controllers = ['neural_controller']
        request.strictness = SwitchController.Request.BEST_EFFORT

        future = self.controller_switch_client.call_async(request)
        try:
            rclpy.spin_until_future_complete(self, future, timeout_sec=5.0)
            response = future.result()
            if response and response.ok:
                self.get_logger().info('成功切换到前向控制器')
                return True
            self.get_logger().error('切换控制器失败')
            return False
        except Exception as e:
            self.get_logger().error(f'切换控制器异常: {e}')
            return False
    
    def stand_up(self):
        self.get_logger().info('执行站立动作')
        self.is_standing = True
        self.is_walking = False
        self.is_estopped = False
        now = time.time()
        self.start_time = now
        self.stand_start_time = now
        self.walk_start_time = None
        
        # 切换到前向控制器
        if not self.switch_to_forward_control():
            self.get_logger().warn('控制器切换失败，继续执行 (Controller Switch Failed, Continuing)')
    
    def sit_down(self):
        self.get_logger().info('执行坐下动作')
        self.is_standing = False
        self.is_walking = False
        self.is_estopped = False
        self.walk_start_time = None
        self.start_time = time.time()
    
    def start_walking(self):
        """开始行走"""
        if not self.is_standing:
            self.get_logger().warn('请先让机器狗站立')
            return
        self.get_logger().info('开始行走')
        self.is_walking = True
        self.walk_start_time = time.time()
    
    def stop_walking(self):
        """停止行走"""
        self.get_logger().info('停止行走')
        self.is_walking = False
        self.walk_start_time = None

    def estop(self):
        self.get_logger().warn('触发紧急停机')
        self.is_estopped = True
        self.is_walking = False
        self.walk_start_time = None

    def handle_set_params(self, request, response):
        def clamp(val, lo, hi):
            return max(lo, min(hi, val))
        name_map = {
            'kp': ('kp', 0.0, 200.0),
            'kd': ('kd', 0.0, 20.0),
            'gait_frequency': ('gait_frequency', 0.1, 3.0),
            'gait_amplitude': ('gait_amplitude', 0.0, 0.8),
            'lift_ratio': ('lift_ratio', 0.0, 1.0),
            'transition_rate': ('transition_rate', 0.01, 0.2),
            'ramp_time': ('ramp_time', 0.1, 10.0),
            'abduction_offset_scale': ('abduction_offset_scale', 0.0, 2.0),
        }
        updated = []
        for p in request.parameters:
            if p.name in name_map and p.value.type == ParameterType.PARAMETER_DOUBLE:
                attr, lo, hi = name_map[p.name]
                val = clamp(p.value.double_value, lo, hi)
                setattr(self, attr, val)
                updated.append(f"{attr}={val}")
        response.results = []
        for _ in request.parameters:
            r = SetParametersResult()
            r.successful = True
            r.reason = ''
            response.results.append(r)
        if updated:
            self.get_logger().info('服务参数更新: ' + ', '.join(updated))
        return response

    def param_update_callback(self, msg: String):
        s = msg.data.strip()
        updates = {}
        for part in s.split(','):
            if '=' in part:
                k, v = part.split('=', 1)
                k = k.strip()
                v = v.strip()
                updates[k] = v
        changed = []
        def f(name, lo, hi):
            if name in updates:
                try:
                    val = float(updates[name])
                    val = max(lo, min(hi, val))
                    setattr(self, name, val)
                    changed.append(f'{name}={val}')
                except Exception:
                    pass
        f('kp', 0.0, 200.0)
        f('kd', 0.0, 20.0)
        f('gait_frequency', 0.1, 3.0)
        f('gait_amplitude', 0.0, 0.8)
        f('lift_ratio', 0.0, 1.0)
        f('transition_rate', 0.01, 0.2)
        f('ramp_time', 0.1, 10.0)
        f('abduction_offset_scale', 0.0, 2.0)
        if changed:
            self.get_logger().info('参数更新: ' + ', '.join(changed))
    
    def generate_walking_gait(self, t):
        """
        生成行走步态 (Generate Walking Gait)
        
        输入参数 (Parameters):
            t: 时间 (Time) [s]
            
        返回 (Returns):
            np.ndarray: 关节角度偏移 (Joint Angle Offsets) [rad]
        """
        # 简单的对角步态 (Simple Diagonal Gait)
        # 相位差为π的前后腿对角 (Phase difference of π for diagonal legs)
        
        phase = 2 * np.pi * self.gait_frequency * t
        
        # 对角步态相位 (Diagonal Gait Phases)
        front_right_phase = phase
        back_left_phase = phase
        front_left_phase = phase + np.pi
        back_right_phase = phase + np.pi
        
        # 生成步态 (Generate Gait)
        gait_offsets = np.zeros(12)
        
        # 前后摆动
        amp = self.gait_amplitude
        gait_offsets[2] = amp * np.sin(front_right_phase)
        gait_offsets[8] = amp * np.sin(back_left_phase)
        gait_offsets[5] = amp * np.sin(front_left_phase)
        gait_offsets[11] = amp * np.sin(back_right_phase)
        
        # 上下抬升
        lift_amplitude = self.gait_amplitude * self.lift_ratio
        gait_offsets[1] = lift_amplitude * np.maximum(0.0, np.sin(front_right_phase))
        gait_offsets[7] = lift_amplitude * np.maximum(0.0, np.sin(back_left_phase))
        gait_offsets[4] = lift_amplitude * np.maximum(0.0, np.sin(front_left_phase))
        gait_offsets[10] = lift_amplitude * np.maximum(0.0, np.sin(back_right_phase))
        
        return gait_offsets
    
    def control_loop(self):
        """主控制循环 - 50Hz"""
        current_time = time.time()
        
        # 计算目标姿态 (Calculate Target Pose)
        if self.is_estopped:
            target_pose = self.current_pose.copy()
        elif self.is_standing:
            target_pose = self.standing_pose.copy()

            ab = 0.08 * self.abduction_offset_scale
            target_pose[1] += ab
            target_pose[4] -= ab
            target_pose[7] += ab
            target_pose[10] -= ab
            
            # 自动开始行走
            if self.stand_start_time is not None and not self.is_walking:
                if current_time - self.stand_start_time >= self.auto_walk_delay:
                    self.start_walking()

            # 如果正在行走，添加步态
            if self.is_walking:
                gait_time = current_time - (self.walk_start_time or current_time)
                ramp = min(1.0, max(0.0, gait_time / self.ramp_time))
                gait_offsets = self.generate_walking_gait(gait_time) * ramp
                target_pose += gait_offsets

                # 持续直走，不自动停止
                
        else:
            target_pose = self.sitting_pose.copy()
        
        # 平滑过渡
        transition_rate = self.transition_rate
        next_pose = self.current_pose * (1 - transition_rate) + target_pose * transition_rate
        next_pose = np.clip(next_pose, self.joint_lower_limits, self.joint_upper_limits)
        self.current_pose = next_pose
        
        # 发布控制命令
        self.publish_commands(self.current_pose)
    
    def publish_commands(self, positions):
        """发布控制命令"""
        pos_msg = Float64MultiArray()
        pos_msg.data = positions.tolist()
        self.position_pub.publish(pos_msg)

        kp_msg = Float64MultiArray()
        kp_msg.data = [self.kp] * 12
        self.kp_pub.publish(kp_msg)

        kd_msg = Float64MultiArray()
        kd_msg.data = [self.kd] * 12
        self.kd_pub.publish(kd_msg)


def main(args=None):
    """主函数 (Main Function)"""
    rclpy.init(args=args)
    
    try:
        controller = SimpleStandWalkController()
        
        time.sleep(1.0)
        controller.stand_up()
        
        rclpy.spin(controller)
        
    except KeyboardInterrupt:
        controller.get_logger().info('用户中断 (User Interrupted)')
    except Exception as e:
        controller.get_logger().error(f'异常 (Exception): {e}')
    finally:
        # 清理 (Cleanup)
        if 'controller' in locals():
            controller.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()


if __name__ == '__main__':
    main()