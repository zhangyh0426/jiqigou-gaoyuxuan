import rclpy
from rclpy.node import Node
from rcl_interfaces.srv import SetParameters
from rcl_interfaces.msg import Parameter, ParameterValue


class ParamsClient(Node):
    def __init__(self):
        super().__init__('stand_walk_params_client')
        self.cli = self.create_client(SetParameters, '/stand_walk_set_params')

    def set_params(self, kvs):
        if not self.cli.wait_for_service(timeout_sec=5.0):
            raise RuntimeError('service not available')
        req = SetParameters.Request()
        for name, value in kvs.items():
            p = Parameter()
            p.name = name
            pv = ParameterValue()
            pv.type = 3
            pv.double_value = float(value)
            p.value = pv
            req.parameters.append(p)
        future = self.cli.call_async(req)
        rclpy.spin_until_future_complete(self, future, timeout_sec=5.0)
        return future.result()


def main():
    rclpy.init()
    node = ParamsClient()
    kvs = {
        'kp': 85.0,
        'kd': 3.5,
        'gait_frequency': 0.7,
        'gait_amplitude': 0.14,
        'lift_ratio': 0.45,
        'transition_rate': 0.05,
        'ramp_time': 4.0,
        'abduction_offset_scale': 1.25,
    }
    try:
        res = node.set_params(kvs)
        print('OK', [r.successful for r in res.results])
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
