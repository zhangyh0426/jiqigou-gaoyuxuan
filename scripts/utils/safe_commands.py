import subprocess
import sys
import json

# 定义一个安全的命令白名单
ALLOWED_COMMANDS = {
    "list_files": {"command": "ls", "args": ["-la"]},
    "ping_google": {"command": "ping", "args": ["-c", "4", "google.com"]},
    "get_date": {"command": "date", "args": []},
    # 你可以在这里添加更多你允许的命令
    # "list_windows_files": {"command": "cmd", "args": ["/c", "dir"]}
}

def execute_command(command_name):
    if command_name not in ALLOWED_COMMANDS:
        return json.dumps({"error": f"Command '{command_name}' is not allowed."})
    cmd_info = ALLOWED_COMMANDS[command_name]
    try:
        # 使用 subprocess.run 安全地执行命令
        result = subprocess.run(
            [cmd_info["command"]] + cmd_info["args"],
            capture_output=True,
            text=True,
            check=True
        )
        return json.dumps({
            "stdout": result.stdout,
            "stderr": result.stderr
        })
    except FileNotFoundError:
        return json.dumps({"error": f"Command '{cmd_info['command']}' not found."})
    except subprocess.CalledProcessError as e:
        return json.dumps({
            "error": f"Command failed with exit code {e.returncode}",
            "stdout": e.stdout,
            "stderr": e.stderr
        })

if __name__ == "__main__":
    # 这部分是为了让脚本能被MCP协议调用
    # 实际的MCP服务器会更复杂，这里是一个简化示例
    if len(sys.argv) > 1:
        command_to_run = sys.argv[1]
        print(execute_command(command_to_run))
    else:
        print(json.dumps({"error": "No command provided."}))