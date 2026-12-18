# magpie-patches

基于 [yetone/magpie](https://github.com/yetone/magpie) 官方源码和 Dockerfile 构建私有候选。唯一功能是可选关闭 Codex 上游的基础指令注入。运行容器时设置 `MAGPIE_CODEX_INJECT_BASE_INSTRUCTIONS=false`；不设置沿用官方行为。不要同时使用旧的提示词缓存只读挂载。

## 本地验证

需要 Bash、Git、curl、tar、shasum 和满足上游 go.mod 的 Go 工具链。查询发布版或解析其他 tag 还需已登录的 GitHub CLI。

```bash
scripts/upstream.sh --latest    # 仅打印稳定版 tag 和提交
./verify.sh                     # 固定基线，解包、应用补丁、运行 Go 回归
./verify.sh --tag v0.1.6650     # 指定其他版本，不改基线
```

## 构建候选

以下两种方式任选一种，可追加 `--tag vX.Y.Z`。远端只需要 Docker 和免交互 SSH；本地先跑回归，再通过 SSH 传递打好补丁的源码，不传仓库、认证或生产配置。

```bash
./verify.sh --build
./verify.sh --build --ssh "$NAS_SSH"
```

标签后缀来自上游版本、提交和补丁内容摘要。同名本地镜像存在时复用。脚本用断网临时容器检查版本并写入 `releases/` 回执；同名回执的镜像 ID 变化时停止，先核查基础镜像与构建环境。回执不是发布或部署记录。脚本不推送、不启动网关、不修改已有容器。升级、真实请求验收与回退见 [AGENTS.md](AGENTS.md)。
