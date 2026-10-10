#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v vcs >/dev/null 2>&1; then
  echo "ERROR: 未找到vcs。请先加载Synopsys VCS环境。" >&2
  exit 127
fi

mkdir -p build/vcs
VCS_FLAGS=${VCS_FLAGS:-"-full64 -sverilog -assert"}
# shellcheck disable=SC2086
vcs $VCS_FLAGS -f sim/sva_demo.f -o build/vcs/simv
set +e
build/vcs/simv "$@"
rc=$?
set -e
if [[ $rc -ne 0 ]]; then
  echo "仿真进程返回非零状态。Demo中故障注入实例预期触发Assertion；请检查完整日志。" >&2
  exit "$rc"
fi
echo "仿真结束。注意：仍需检查Assertion报告，不能仅凭进程返回码判断所有属性结果。"
