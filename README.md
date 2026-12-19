# PraxiGEN 默认社区健康文件

本仓库是 `PraxiGEN` 账号的默认社区健康文件仓库，为账号下未自带对应文件的仓库统一提供 Issue / PR 模板。

This repository provides the default community health files for the `PraxiGEN` account, shared by any repository that does not define its own.

## 包含内容 / Contents

| 文件 | 说明 |
|---|---|
| `.github/ISSUE_TEMPLATE/bug_report.yml` | 问题报告表单 |
| `.github/ISSUE_TEMPLATE/feature_request.yml` | 功能建议表单 |
| `.github/ISSUE_TEMPLATE/config.yml` | 模板选择器配置（禁用空白 Issue） |
| `.github/PULL_REQUEST_TEMPLATE.md` | PR 描述模板 |
| `SECURITY.md` | 安全策略（私密漏洞报告指引） |
| `CONTRIBUTING.md` | 贡献指南（Issue / PR 约定） |
| `SUPPORT.md` | 获取支持的渠道说明 |
| `default.json` | Renovate 中央预设（各仓 `extends` 引用） |
| `renovate-config.json` | Renovate onboarding 别名预设（转发至 `default.json`，供新仓库自动发现） |
| `renovate.json` | 本仓库自身的 Renovate 配置（自举继承中央预设，更新 `uses:` 中的 action 版本） |
| `VERSION` | 本仓库版本号（semver，初始 `0.1.0`，只增不减），递增后自动移动 `v1` 标签 |

## 生效规则 / How it works

- 仓库**自带**同类文件时优先使用自带文件；`ISSUE_TEMPLATE` 更严格——仓库自己的 `.github/ISSUE_TEMPLATE` 目录下只要有任意文件（含 `config.yml`），默认 Issue 模板整体不生效。
- 默认文件不进入各仓库的克隆、打包与下载。
- Issue 模板中使用的 `enhancement` 标签需在目标仓库中已存在。
- 统一 CI 可复用工作流也托管在本仓库的 `.github/workflows/` 下（`on: workflow_call`），各仓库通过薄壳 caller 调用，例如 `uses: PraxiGEN/.github/.github/workflows/pr-validate.yml@v1`。

## 修改默认模板 / Changing defaults

直接修改本仓库文件即可生效于所有未覆盖默认文件的仓库；改动前请确认对集成与卡片两类仓库的措辞均适用。

## Renovate 中央预设 / Central Renovate preset

各仓库的 Renovate 配置只需引用本仓库根目录的 `default.json`：

```json
{
  "extends": ["github>PraxiGEN/.github"]
}
```

如个别仓库需要偏离（例如忽略某些依赖），在自身配置中追加覆盖项即可。

- **新仓库 onboarding 自动发现**：Renovate 首次 onboarding 某个仓库时，会自动查找账号下 `.github` 仓库中的 `renovate-config.json`，因此新仓库会被自动建议 `extends: ["local>PraxiGEN/.github:renovate-config"]`；本仓库该文件仅转发到 `default.json`，配置仍只在 `default.json` 一处维护。
- **本仓库自身**：根目录 `renovate.json` 同样继承 `github>PraxiGEN/.github`，用于自动升级可复用工作流中 `uses:` 引用的 action 版本。

## 版本与主版本标签 / Version & major tag

- 根目录 `VERSION` 记录中心仓版本（当前 `1.0.0`，必须严格递增，不能回退或保持不变地重发），其**主版本号与浮动标签一一对应**：`1.*.*` → `v1`、`2.*.*` → `v2`，以此类推。
- 各仓库的可复用工作流引用所需主版本的浮动标签（当前为 `@v1`）。修改 `.github/workflows/` 后，**提升 `VERSION` 并合并到 `main`**，`Update Major Tag` 工作流会校验所有工作流 YAML，并把 `VERSION` 当前主版本对应的 `vN` 标签移到该提交；不提升 `VERSION` 的模板/文档改动不会移动任何标签。
- 需要手动重打时，在 Actions 里运行 `Update Major Tag`（`workflow_dispatch`），`force=true` 可在 `VERSION` 未递增时强制移动当前主版本标签。
- 破坏性变更（改/删必填 input、改 caller 事件或权限等）：将 `VERSION` 升到下一个主版本（如 `1.4.0` → `2.0.0`），合并后会自动创建并移动 `v2`，原 `v1` 标签保持冻结、指向旧提交；各仓库再逐步把 `@v1` 迁到 `@v2`。
- 实现：`.github/workflows/update-major-tag.yml` + `.github/scripts/update-major-tag.sh`。
