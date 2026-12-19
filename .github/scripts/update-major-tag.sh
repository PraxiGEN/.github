#!/usr/bin/env bash
# 在 VERSION 严格递增时，按 VERSION 的主版本号移动对应的浮动标签：
#   1.*.* -> v1，2.*.* -> v2，依此类推。
# 仅操作当前 VERSION 对应的主版本标签，其它主版本标签保持冻结不动。
# 环境变量 FORCE=true 时忽略「未递增跳过」（仅供 workflow_dispatch 手动重打）。
set -euo pipefail

FORCE="${FORCE:-false}"

NEW_VERSION=$(tr -d '[:space:]' < VERSION)
if [[ ! "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.-]+)?$ ]]; then
  echo "❌ VERSION 格式非法: $NEW_VERSION"
  exit 1
fi

# 与上一个 main 提交比较（VERSION 首次出现时视为 0.0.0）
OLD_VERSION=$(git show "HEAD^:VERSION" 2>/dev/null | tr -d '[:space:]' || true)
if [ -z "$OLD_VERSION" ]; then
  OLD_VERSION="0.0.0"
fi

NEW_MAJOR=${NEW_VERSION%%.*}
if [ "$((10#$NEW_MAJOR))" -lt 1 ]; then
  echo "❌ VERSION 主版本必须 >= 1（0.x 不对应标签）: $NEW_VERSION"
  exit 1
fi
TAG="v${NEW_MAJOR}"

echo "VERSION: $OLD_VERSION -> $NEW_VERSION (tag: $TAG)"

python3 -m pip install --quiet packaging
CMP=$(python3 - "$OLD_VERSION" "$NEW_VERSION" <<'PY'
import sys
from packaging import version

old, new = version.parse(sys.argv[1]), version.parse(sys.argv[2])
print(1 if new > old else (-1 if new < old else 0))
PY
)

if [ "$CMP" = "-1" ]; then
  echo "❌ VERSION 必须严格递增（只能增大）: $OLD_VERSION -> $NEW_VERSION"
  exit 1
fi

if [ "$CMP" = "0" ] && [ "$FORCE" != "true" ]; then
  echo "⏭ VERSION 未递增，跳过更新 ${TAG}"
  exit 0
fi

OLD_MAJOR=${OLD_VERSION%%.*}
if [ "$((10#$OLD_MAJOR))" -ge 1 ] && [ "$OLD_MAJOR" != "$NEW_MAJOR" ]; then
  echo "🚀 主版本变更: v${OLD_MAJOR} -> ${TAG}（旧标签保持冻结，各仓按需迁移到 @${TAG}）"
fi

# 若目标标签已指向更靠后的提交，跳过以免并发/乱序导致标签回退
git fetch --tags --force origin >/dev/null 2>&1 || true
HEAD_SHA=$(git rev-parse HEAD)
CURRENT_TAG_SHA=$(git rev-parse -q --verify "refs/tags/${TAG}^{commit}" || true)
if [ -n "$CURRENT_TAG_SHA" ] && [ "$CURRENT_TAG_SHA" != "$HEAD_SHA" ] \
  && ! git merge-base --is-ancestor "$CURRENT_TAG_SHA" "$HEAD_SHA"; then
  echo "⏭ ${TAG} 已指向更新的提交 ${CURRENT_TAG_SHA:0:7}，跳过以免回退"
  exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898298+github-actions[bot]@users.noreply.github.com"
git tag -f -a "$TAG" "$HEAD_SHA" -m "${TAG} -> v${NEW_VERSION} (${HEAD_SHA:0:7})"
git push -f origin "refs/tags/${TAG}"
echo "✅ ${TAG} -> ${HEAD_SHA:0:7} (VERSION ${NEW_VERSION})"
