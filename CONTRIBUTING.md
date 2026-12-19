# Contributing / 贡献指南

感谢你愿意为本项目做出贡献！以下约定适用于 `PraxiGEN` 账号下的所有仓库。

## 提交 Issue / Issues

- 请使用仓库的 Issue 模板（问题报告 / 功能建议）；
- 尽量提供清晰的环境信息（Home Assistant 版本、集成或卡片版本、相关日志或截图）。

## 提交 Pull Request / Pull requests

1. 从 `main` 创建分支（如 `feat/xxx`、`fix/xxx`、`docs/xxx`），不要从 `main`/`master` 直接提 PR；
2. 标题使用 `<type>: <description>`（如 `fix: 修复夜间图标判断`），也接受无冒号的简短标题；
3. 按 PR 模板填写 `Description`，并**恰好勾选 1 项**变更类型（用于自动打标）；
4. 合入前请确保相关测试与 CI 检查通过；
5. 维护者可能会请求修改或直接补充修复，请保持沟通。

## 提交规范 / Commits

- 建议遵循 Conventional Commits：`feat:`、`fix:`、`docs:`、`chore:`、`refactor:` 等；
- 一次提交聚焦一件事，避免夹带无关改动。

## English

Thanks for contributing! These guidelines apply to all repositories under the `PraxiGEN` account.

### Issues

- Use the repository's issue templates (bug report / feature request).
- Include environment details: Home Assistant version, integration or card version, and relevant logs or screenshots.

### Pull requests

1. Create a branch from `main` (e.g. `feat/xxx`, `fix/xxx`, `docs/xxx`); do not open PRs directly from `main`/`master`.
2. Use a `<type>: <description>` title (e.g. `fix: handle night icons`) or a short descriptive title without a colon.
3. Fill in the `Description` section of the PR template and check **exactly one** change type (used for auto-labeling).
4. Make sure relevant tests and CI checks pass before merging.
5. Maintainers may request changes or push fixes directly; please stay responsive.

### Commits

- Prefer Conventional Commits prefixes (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`).
- Keep each commit focused on one change.
