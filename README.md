# magpie-patches

基于 [yetone/magpie](https://github.com/yetone/magpie) 官方源码和 Dockerfile 构建的非官方镜像。只维护一个补丁：当 omp 等客户端已提供开发者指令时，可以关闭网关额外注入的 Codex 基础指令，避免重复占用上下文。

## 拉取镜像

[GitHub Container Registry](https://github.com/users/cnzgray/packages/container/magpie-patches) 提供公开的 `linux/amd64` 镜像，无需登录。拉取最新候选并在断网临时容器中查看版本：

```bash
docker pull ghcr.io/cnzgray/magpie-patches:candidate
docker run --rm --network none ghcr.io/cnzgray/magpie-patches:candidate --version
```

`candidate` 会随新构建更新。需要固定版本时，从镜像页面选择形如 `0.1.6661-p80adcaf32dbd` 的标签；需要精确复现时，使用 `docker pull` 输出的 `sha256` 摘要固定镜像。

## 关闭 Codex 基础指令注入

在 Docker 容器或 Unraid 模板中添加以下环境变量，重新创建容器后生效：

```env
MAGPIE_CODEX_INJECT_BASE_INSTRUCTIONS=false
```

此设置覆盖内置 Codex 上游的所有模型，包括后续新增的模型。Full 请求保留一份客户端顶层 `instructions`，缺失时补空字符串；Lite 请求不补这个字段。未设置或设为 `true` 时沿用官方行为。关闭注入时请移除旧的提示词缓存只读挂载。

## 定时构建与更新

[GitHub Actions](https://github.com/cnzgray/magpie-patches/actions/workflows/magpie-ci.yml) 每 2 小时检查一次上游稳定版（北京时间 00:17、02:17，依此类推至 22:17）。与固定基线相同或已发布相同版本、提交和补丁组合时跳过构建。新候选通过补丁回归、容器版本和镜像 ID 校验后才会发布。

本项目的 Unraid 主机每天 06:00 通过 User Scripts `magpie_autoupdate` 校验候选并自动更新单个 `magpie` 容器。[只拉取校验](scripts/pull-candidate.sh) 供手动使用，不另设定时任务。CI 失败时，Orca Bot 对临时故障最多重试两次，代码修复通过验证后提交 PR，由人工合并。详见 [CI/CD](CI-CD.md) 和 [失败处理](CI-FAILURE.md)。

## 本地验证

需要 Bash、Git、curl、tar、shasum 和满足上游 go.mod 的 Go 工具链。查询发布版或解析其他 tag 还需已登录的 GitHub CLI。

```bash
scripts/upstream.sh --latest    # 仅打印稳定版 tag 和提交
./verify.sh                     # 固定基线，解包、应用补丁、运行 Go 回归
./verify.sh --tag v0.1.6650     # 指定其他版本，不改基线
```

## 自行构建

以下两种方式任选一种，可追加 `--tag vX.Y.Z`。远端只需要 Docker 和免交互 SSH；本地先跑回归，再通过 SSH 传递打好补丁的源码，不传仓库、认证或生产配置。

```bash
./verify.sh --build
./verify.sh --build --ssh "$NAS_SSH"
```

标签后缀来自上游版本、提交和补丁内容摘要。同名本地镜像存在时复用。脚本用断网临时容器检查版本并写入 `releases/` 回执；同名回执的镜像 ID 变化时停止，先核查基础镜像与构建环境。回执不是发布或部署记录。脚本不推送、不启动网关、不修改已有容器。升级、真实请求验收与回退见 [AGENTS.md](AGENTS.md)。
