#!/usr/bin/env bash
set -u
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/reports/vcf_help"
mkdir -p "$OUT_DIR"
{
  echo "SVA Agent VC Formal probe"
  date -Is 2>/dev/null || date
  echo "VC_STATIC_HOME=${VC_STATIC_HOME:-<unset>}"
  echo "VCS_HOME=${VCS_HOME:-<unset>}"
  echo
  for name in vcf vcformal vc_formal; do
    if command -v "$name" >/dev/null 2>&1; then
      echo "$name=$(command -v "$name")"
    else
      echo "$name=<not found in PATH>"
    fi
  done
  echo
  echo "本脚本不会盲目执行 -help/-version或猜测batch参数。"
  echo "请按本机启动方式进入VC Formal，再将版本、help、AEP/FPV/FTA/Coverage帮助输出保存到：$OUT_DIR"
} | tee "$OUT_DIR/probe_summary.txt"
