# CH07 容器部署、微服务与桌面虚拟化综合实践

## 教师：合并到原仓库（未自动推送）

本压缩包保留 `scripts/ch07/` 和 `labs/ch07/` 两个独立目录。将其解压到原仓库根目录，勿删除已有章节文件。确认不存在同名文件或先备份。教师在自己的仓库工作副本执行：

```bash
git status
git add scripts/ch07 labs/ch07
git diff --cached --stat
git commit -m "Add chapter 7 Docker practice"
git push
```

将 GitHub 更新同步到原 CNB 镜像仓库，并验证学生工作空间包含新目录。同步方式沿用原课程设置；本补丁没有更改 CNB 全局配置。教师课前应在一个新建的 CNB 工作空间运行下面全部命令，确保镜像可用；若条件允许，预置 `nginx:alpine` 镜像或使用已缓存的相同功能镜像。不要让全班同时进行首次镜像下载。

## 学生：真实操作（20分）

进入以前使用的 CNB 工作空间，切换到 CNB 容器终端（不是 Git 终端）。`/workspace` 为既有课程环境默认目录；若不同，进入实际仓库根目录。

```bash
cd /workspace
bash scripts/ch07/check-env.sh
bash scripts/ch07/deploy.sh
bash scripts/ch07/scale.sh
echo 学号:你的实际学号
bash scripts/ch07/verify-ch07.sh
```

请逐条执行。`check-env` 检查 Docker CLI/daemon，并列出镜像；`deploy` 生成 `ch07-web-1`；`scale` 创建 `ch07-web-2`、`ch07-web-3`，复用相同镜像并为每个容器安装不同的页面标记。`verify` 检查镜像、三容器、各自 HTTP 内容、停止/重启后 HTTP；四项每项5分。预期 `RESULT: 4/4 checks passed`（仅为预期，不是实际运行结果）。验收会主动停止并重启本章第一个容器，请先截图再清理。

可进一步观察：

```bash
docker images
docker ps -a --filter label=edu.cloud.ch07=1
docker exec ch07-web-2 wget -q -O - http://127.0.0.1:80/
docker logs --tail 10 ch07-web-1
```

实验使用 `--network none`，每个容器的 loopback 接口仍可供容器内部 HTTP 访问。这样避免课程环境常见的 bridge 权限或宿主端口冲突；不验证容器间通信、负载均衡或外部访问，也不是实际 Kubernetes 自动扩容。`Dockerfile` 是可选教师扩展：`docker build -t ch07-demo:local labs/ch07`；核心验收不要求构建。

## 故障处理

- `No such file`：`pwd; ls scripts/ch07`，确认进入已同步的新仓库，不要盲目运行旧文件。
- `Docker CLI not found` / daemon unavailable：切换 CNB 容器终端；若依旧失败，截图并联系教师。
- `pull` 超时：先 `docker image ls`，使用教师确认的本地 nginx Alpine 兼容镜像（包含 wget，默认 Web 根目录及80端口不变）；在每次运行脚本前 `export CH07_IMAGE=教师指定的镜像:标签`。如先前已部署不同镜像，截图后清理本章容器再重新部署。
- `already exists`：脚本会检查所有权标签，仅复用本章容器；遇到非本章同名容器联系教师，不得删除别人的容器。
- HTTP失败：`docker logs ch07-web-1`、`docker inspect ch07-web-1`，确认镜像兼容、服务就绪、wget存在。`--network none` 也可能被受限环境禁止；请截图。
- CNB频繁重启/等待超过5分钟：先导出网页进度，保留错误截图。经教师同意后完成网页第五项四个替代推演题；不能把模拟输出作为真实验收结果。

截图和报告上传后，可运行 `bash scripts/ch07/cleanup.sh`，只删除带本章标签的三个指定容器；不删除镜像、卷或其他章节资源。不使用 `docker system prune`。

## 测试边界

脚本已做 Bash 语法检查；需在教师的实际 CNB 环境做端到端运行验证。此补丁没有自动修改远程 GitHub/CNB 仓库。
