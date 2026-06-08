# RoboCup 3D Public 2026 - pingpang

本仓库公开发布 `pingpang` RoboCup 3D 提交包（可运行交接版），保留启动链路与核心资源，便于团队继承。

## 包含内容

- `agentspark`：可执行主程序
- `start.sh`：主启动脚本
- `kill.sh`：停止相关进程脚本
- `engine_b/`：引擎/客户端运行依赖（jar 包）
- `libs/`：运行时库（包括 `libtorch_cpu.so` 等）
- `paramfiles/`：参数文件（默认参数、优化参数等）
- `properties/`：Nao 参数与行为属性
- `skills/`：技能文件
- `behaviors/`：强化学习动作模型与模型参数文件

## 快速开始

```bash
chmod +x agentspark start.sh kill.sh
./start.sh               # 默认 host=localhost, port=3100, team=pingpang
./start.sh <host> <port> # 例如 ./start.sh 127.0.0.1 3100
```

## 自定义

```bash
export PINGPANG_TEAM_NAME=myTeamName
./start.sh
```

## 说明

- 当前仓库为公开仓库，仅用于版本保留与复用，不包含隐私敏感文件。
- 主要可执行组件已包含在仓库中；`agentspark` + `engine_b/*` + `libs/*` 构成完整运行链路。
- `libtorch_cpu.so` 为大文件，已用 Git LFS 跟踪，克隆后如未自动拉取，请先安装并初始化 Git LFS。

## 提交与追溯

建议保留原始提交记录与比赛运行参数，便于后续对照调试。

提要源码请联系 `luotingcheng798@gmail.com`
