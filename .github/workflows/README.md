# 可复用工作流 / Reusable workflows

本目录托管 PraxiGEN 账号下所有仓库统一使用的 CI 可复用工作流（`on: workflow_call`）。
各业务仓库只需保留薄壳 caller，引用格式：

```yaml
uses: PraxiGEN/.github/.github/workflows/<file>.yml@v1
```

> 两个 `.github` 分别是仓库名与仓库内的标准 workflow 目录，属 GitHub 固定语法；引用必须用 tag（`@v1`），不要用 `@main`。
>
> 本目录另有维护用工作流 `update-major-tag.yml`（非 `workflow_call`）：`VERSION` 递增合并到 `main` 时校验 YAML 并按主版本移动浮动标签（`1.*.*` → `v1`、`2.*.*` → `v2`），详见仓库根 `README.md`「版本与主版本标签」。

## 清单 / Workflow list

| 文件 | 用途 | caller 触发事件 | caller 需要的 `permissions` |
|---|---|---|---|
| `pr-validate.yml` | PR 分支 / 标题 / 正文 / 变更类型校验（草稿跳过） | `pull_request`：`opened, edited, synchronize, reopened, ready_for_review` | `pull-requests: write` |
| `pr-label-trigger.yml` | 打标触发器（仅草稿跳过） | 同上 | `{}` |
| `pr-label.yml` | 按 PR 正文勾选的类型同步标签 | `workflow_run`：`workflows: ["PR Label Trigger"]` | `contents: read`、`pull-requests: write`、`issues: write` |
| `stale.yml` | 过期 Issue 标记与关闭 | `schedule`（cron `30 1 * * *`）+ `workflow_dispatch` | `issues: write` |
| `sync-labels.yml` | 按 `.github/labels.yml` 同步标签 | `workflow_dispatch` | `contents: write`、`issues: write` |
| `hacs-validate.yml` | HACS 校验，输入 `category`（`integration` / `plugin`，默认 `integration`） | `push`、`pull_request`、`schedule`（`0 0 * * *`）、`workflow_dispatch` | `{}` |
| `hassfest.yml` | Home Assistant hassfest 校验（仅集成仓库） | `push`、`pull_request`、`schedule`（`0 0 * * *`） | 默认即可 |
| `release-integration.yml` | 集成发布草稿：`manifest.json` 版本严格递增 → 打包 zip → Draft Release | `push` `branches: [main]` `paths: ['custom_components/**/manifest.json']` + `workflow_dispatch` | `contents: write` |
| `release-card.yml` | 卡片发布草稿：`package.json` 版本严格递增 → check/build/test → js + `.sha256` → Draft Release | `push` `branches: [main]` `paths`（源码/构建/测试/package 文件）+ `workflow_dispatch` | `contents: write` |

`release-card.yml` 输入：

| 输入 | 必填 | 默认 | 说明 |
|---|---|---|---|
| `asset_name` | 是 | — | `dist/` 下的构建产物文件名，如 `glass-weather-card.js` |
| `node_version` | 否 | `26` | Node.js 版本 |
| `run_check` | 否 | `true` | 是否执行 `npm run check` |
| `run_test` | 否 | `true` | 是否执行 `TZ=UTC npm test` |

`stale.yml` 输入：

| 输入 | 必填 | 默认 | 说明 |
|---|---|---|---|
| `exempt_issue_labels` | 否 | `no-stale` | 豁免标签（逗号分隔），个别仓库可传 `bug` 等 |

## caller 示例 / Caller examples

### PR 校验与打标（卡片 / 集成通用）

`pr-validate.yml`：

```yaml
name: PR Validate

on:
  pull_request:
    types: [opened, edited, synchronize, reopened, ready_for_review]

permissions:
  pull-requests: write

jobs:
  validate:
    uses: PraxiGEN/.github/.github/workflows/pr-validate.yml@v1
```

`pr-label-trigger.yml`（caller 的 `name` 必须是 `PR Label Trigger`，与 `pr-label` 的 `workflow_run` 对应）：

```yaml
name: PR Label Trigger

on:
  pull_request:
    types: [opened, edited, synchronize, reopened, ready_for_review]

permissions: {}

concurrency:
  group: pr-label-${{ github.event.pull_request.number }}
  cancel-in-progress: true

jobs:
  signal:
    uses: PraxiGEN/.github/.github/workflows/pr-label-trigger.yml@v1
```

`pr-label.yml`：

```yaml
name: Auto Label PR Type

on:
  workflow_run:
    workflows: ["PR Label Trigger"]
    types: [completed]

permissions:
  contents: read
  pull-requests: write
  issues: write

jobs:
  label:
    uses: PraxiGEN/.github/.github/workflows/pr-label.yml@v1
```

### 仓库治理（卡片 / 集成通用）

`stale.yml`：

```yaml
name: Close Stale Issues

on:
  schedule:
    - cron: "30 1 * * *"
  workflow_dispatch:

permissions:
  issues: write

jobs:
  stale:
    uses: PraxiGEN/.github/.github/workflows/stale.yml@v1
    with:
      exempt_issue_labels: no-stale
```

`sync-labels.yml`：

```yaml
name: Sync GitHub Labels

on:
  workflow_dispatch:

permissions:
  contents: write
  issues: write

jobs:
  sync-labels:
    uses: PraxiGEN/.github/.github/workflows/sync-labels.yml@v1
```

### 校验

`hacs-validate.yml`（集成仓 `category: integration`，卡片仓 `category: plugin`）：

```yaml
name: Validate with HACS

on:
  push:
  pull_request:
  schedule:
    - cron: "0 0 * * *"
  workflow_dispatch:

permissions: {}

jobs:
  validate-hacs:
    uses: PraxiGEN/.github/.github/workflows/hacs-validate.yml@v1
    with:
      category: integration
```

`hassfest.yml`（仅集成仓）：

```yaml
name: Validate with hassfest

on:
  push:
  pull_request:
  schedule:
    - cron: "0 0 * * *"

jobs:
  validate:
    uses: PraxiGEN/.github/.github/workflows/hassfest.yml@v1
```

### 打包发布

`release.yml`（集成仓）：

```yaml
name: Auto Release Draft

on:
  push:
    branches: [main]
    paths:
      - 'custom_components/**/manifest.json'
  workflow_dispatch:

permissions:
  contents: write

jobs:
  build-and-draft:
    uses: PraxiGEN/.github/.github/workflows/release-integration.yml@v1
```

`build.yml`（卡片仓）：

```yaml
name: Auto Build & Release Draft

on:
  push:
    branches: [main]
    paths:
      - 'package.json'
      - 'src/**'
      - 'build.mjs'
      - 'tests/**'
  workflow_dispatch:

permissions:
  contents: write

jobs:
  build-and-release:
    uses: PraxiGEN/.github/.github/workflows/release-card.yml@v1
    with:
      asset_name: glass-weather-card.js
```

## 迁移注意 / Migration notes

- 各仓库迁移时删除对应的旧 workflow 文件，仅保留薄壳 caller，避免重复触发。
- 未列入上表的仓库个性 CI（如特殊测试矩阵、额外的 frontend 构建、`workflow_run` 联动发版）暂留各仓自行维护。
