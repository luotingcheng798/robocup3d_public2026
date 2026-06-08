# RoboCup 3D Public 2026 Runtime

仅保留公开发布所需的**最小运行镜像**：

- `agentspark`（可执行程序）
- `start.sh`（启动脚本）
- `kill.sh`（停止脚本）
- 运行依赖：`engine_b/`、`libs/`
- 本说明文档

## 说明

本仓库不再包含完整参数与策略源码（`paramfiles`、`properties`、`skills`、`behaviors`），避免公开暴露实现细节。

如需完整复现与优化版，请联系：

- `luotingcheng798@gmail.com`

## 快速启动

```bash
chmod +x agentspark start.sh kill.sh
./start.sh
```

`start.sh` 支持两个参数：`host`、`port`，默认 `localhost 3100`。

如需读取完整资源，请将完整资源目录挂载到公开镜像之外，并设置环境变量：

```bash
export ROBOCUP3D_DATA_DIR=/path/to/robocup3d_full_resources
./start.sh
```

### 环境依赖

- Linux + bash
- Java 运行时（用于 `engine_b/*.jar`）
- `git lfs`（用于拉取 `libs/libtorch_cpu.so`）

提要源码请联系 `luotingcheng798@gmail.com`

