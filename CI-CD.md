# Magpie CI/CD

GitHub Actions 在 main 更新和拉取请求时验证固定基线。每 2 小时检查一次上游稳定版（北京时间 00:17、02:17，依此类推至 22:17），和基线相同或已发布相同版本、提交及补丁组合时跳过构建。手动运行可重建与基线不同的候选。

候选镜像以工作流制品保存七天，包含镜像压缩包和回执。回执记录上游提交、源码与补丁摘要、镜像 ID。检查失败时工作流失败。候选构建不会改变固定基线或生产容器。

只有 main 定时或手动运行的独立发布任务可写入公开镜像 `ghcr.io/cnzgray/magpie-patches`，发布 `candidate` 和版本标签。GitHub 不持有生产部署权限。

## Unraid 部署阶段

北京时间 06:00 由 User Scripts `magpie_autoupdate` 拉取、核对清单与版本标签的镜像 ID，按 [授权范围](AGENTS.md#操作边界) 自动更新。查看系统日志 `magpie_autoupdate`。部署脚本和回退步骤由 homelab 仓库维护。`scripts/pull-candidate.sh` 仅供手工拉取，不要重复调度。生产更新不改变固定基线。
