# PraxiGEN 默认社区健康文件

PraxiGEN 账号的默认社区健康文件与统一 CI 仓库：未自带对应文件的仓库自动继承模板，CI 通过薄壳 caller 复用本仓库的可复用工作流。

Default community health files and shared CI workflows for the `PraxiGEN` account. Repositories inherit these files unless they provide their own, and reuse the workflows via thin callers.

## 包含内容 / Contents

| 路径 | 说明 |
|---|---|
| `.github/ISSUE_TEMPLATE/` | Issue 表单（问题报告、功能建议，禁用空白 Issue） |
| `.github/PULL_REQUEST_TEMPLATE.md` | PR 模板 |
| `SECURITY.md` / `CONTRIBUTING.md` / `SUPPORT.md` | 安全策略 / 贡献指南 / 支持说明 |
| `default.json` | Renovate 中央预设（各仓 `extends` 引用） |
| `renovate-config.json` | Renovate onboarding 自动发现入口，转发至 `default.json` |
| `renovate.json` | 本仓库自身的 Renovate 配置 |
| `.github/workflows/` | 账号统一 CI 可复用工作流，见[工作流说明](.github/workflows/README.md) |
| `VERSION` | 仓库版本号（当前 `1.0.0`，只增不减） |

## 生效规则 / How it works

- 仓库自带同名文件时优先使用自带文件；`.github/ISSUE_TEMPLATE/` 为目录级覆盖——仓库内该目录有任意文件即不再继承默认 Issue 模板。
- 默认文件不进入各仓库的克隆、打包与下载。
- Issue 模板使用 `enhancement` 标签，目标仓库需已存在该标签。
- 修改本仓库文件即对所有继承仓库生效；改动 Issue / PR 模板前确认措辞对集成与卡片两类仓库均适用。

## 统一 CI / Shared workflows

各仓库只保留薄壳 caller，引用本仓库的可复用工作流：

```yaml
uses: PraxiGEN/.github/.github/workflows/<file>.yml@v1
```

工作流清单、caller 所需事件与权限、调用示例见 [`.github/workflows/README.md`](.github/workflows/README.md)。

## Renovate 预设 / Renovate preset

各仓库的 `renovate.json`：

```json
{
  "extends": ["github>PraxiGEN/.github"]
}
```

规则统一在 `default.json` 维护，个别仓库可在自身配置中追加覆盖项；`renovate-config.json` 供 Renovate onboarding 自动发现并转发到 `default.json`；本仓库自身的 `renovate.json` 用于升级可复用工作流中的 action 版本。

## 版本与标签 / Version & tags

- 修改 `.github/workflows/` 后提升 `VERSION` 并合并到 `main`：`Update Major Tag` 工作流校验 YAML，并移动主版本对应的浮动标签（`1.*.*` → `v1`、`2.*.*` → `v2`）；模板 / 文档改动无需提升，也不移动标签。
- 破坏性变更（改必填 input、改 caller 事件或权限等）提升主版本（如 `1.4.0` → `2.0.0`）：自动创建新 `vN` 标签并冻结旧标签，各仓库再逐步迁移 `@vN`。
- 手动兜底：在 Actions 中运行 `Update Major Tag`（`workflow_dispatch`，`force=true` 可强制移动当前主版本标签）。
