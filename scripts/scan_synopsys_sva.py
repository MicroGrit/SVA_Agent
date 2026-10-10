#!/usr/bin/env python3
"""Inventory local Synopsys SVA packages without copying proprietary source bodies."""
from pathlib import Path
import argparse
import datetime as dt
import json
import os
import re
import shutil

SUFFIXES = {'.h', '.sv', '.svh', '.v', '.vh'}
MACRO_RE = re.compile(r'^\s*`define\s+([A-Za-z_][A-Za-z0-9_$]*)(?:\s*\(([^)]*)\))?', re.M)
INCLUDE_RE = re.compile(r'^\s*`include\s+["<]([^">]+)[">]', re.M)
DECL_RE = re.compile(r'^\s*(module|interface|checker|property|sequence)\s+([A-Za-z_][A-Za-z0-9_$]*)', re.M)


def read_text(path):
    try:
        return path.read_text(encoding='utf-8', errors='replace')
    except Exception as exc:
        return f'/* READ_ERROR: {exc} */'


def walk_files(root):
    if not root or not root.is_dir():
        return []
    return sorted(p for p in root.rglob('*') if p.is_file() and p.suffix.lower() in SUFFIXES)


def resolve_include(name, parent, root):
    candidates = [parent / name, root / name]
    for c in candidates:
        if c.is_file():
            return c.resolve()
    matches = list(root.rglob(Path(name).name)) if root.exists() else []
    return matches[0].resolve() if len(matches) == 1 else None


def scan_package(label, root):
    result = {
        'label': label,
        'root': str(root) if root else None,
        'exists': bool(root and root.is_dir()),
        'files': [], 'macros': [], 'declarations': [], 'includes': [],
        'priority_note': 'No semantic claim is made from names alone.'
    }
    if not result['exists']:
        return result
    for path in walk_files(root):
        rel = str(path.relative_to(root))
        text = read_text(path)
        result['files'].append(rel)
        for m in MACRO_RE.finditer(text):
            result['macros'].append({
                'name': m.group(1),
                'arguments': (m.group(2) or '').strip(),
                'file': rel,
                'line': text.count('\n', 0, m.start()) + 1
            })
        for m in DECL_RE.finditer(text):
            result['declarations'].append({
                'kind': m.group(1), 'name': m.group(2), 'file': rel,
                'line': text.count('\n', 0, m.start()) + 1
            })
        for inc in INCLUDE_RE.finditer(text):
            name = inc.group(1)
            target = resolve_include(name, path.parent, root)
            if target:
                try:
                    resolved = str(target.relative_to(root))
                except ValueError:
                    resolved = str(target)
            else:
                resolved = None
            result['includes'].append({
                'from': rel, 'include': name,
                'resolved_to': resolved,
                'line': text.count('\n', 0, inc.start()) + 1
            })
    result['macros'].sort(key=lambda x: (x['file'], x['line']))
    result['declarations'].sort(key=lambda x: (x['file'], x['line']))
    result['includes'].sort(key=lambda x: (x['from'], x['line']))
    return result


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--output', default='reports')
    args = ap.parse_args()
    out = Path(args.output).resolve()
    out.mkdir(parents=True, exist_ok=True)

    vc_home = os.environ.get('VC_STATIC_HOME')
    vcs_home = os.environ.get('VCS_HOME')
    vc_root = Path(vc_home) / 'packages/SVAcheckerLib' if vc_home else None
    vcs_root = Path(vcs_home) / 'packages/sva' if vcs_home else None

    data = {
        'generated_at': dt.datetime.now().astimezone().isoformat(),
        'environment': {'VC_STATIC_HOME': vc_home, 'VCS_HOME': vcs_home},
        'packages': [
            scan_package('VC_STATIC_SVAcheckerLib', vc_root),
            scan_package('VCS_SVA', vcs_root)
        ],
        'important_vc_static_files': {}
    }
    if vc_root and vc_root.exists():
        for name in ['sva_lib.h', 'sva_lib_core.h', 'sva_lib_imp.h']:
            matches = list(vc_root.rglob(name))
            data['important_vc_static_files'][name] = [str(p.relative_to(vc_root)) for p in matches]

    (out / 'library_inventory.json').write_text(json.dumps(data, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    env_lines = [
        f"Generated: {data['generated_at']}",
        f"VC_STATIC_HOME={vc_home or '<unset>'}",
        f"VCS_HOME={vcs_home or '<unset>'}",
        f"VC Static root: {vc_root or '<not configured>'}",
        f"VCS SVA root: {vcs_root or '<not configured>'}",
        f"python3={shutil.which('python3')}",
        f"vcs={shutil.which('vcs')}",
        f"vcf={shutil.which('vcf')}",
        ''
    ]
    (out / 'scan_environment.txt').write_text('\n'.join(env_lines), encoding='utf-8')

    lines = ['# Synopsys SVA Library Inventory', '',
             f"生成时间：{data['generated_at']}", '',
             '> 本报告是本机文件结构索引，不等于Checker语义分析。宏名不能证明功能。',
             '> 根据扫描结果在本机追踪宏展开。报告只记录接口和文件索引。', '']
    for pkg in data['packages']:
        lines += [f"## {pkg['label']}", '', f"- 根目录：`{pkg['root']}`", f"- 目录存在：`{pkg['exists']}`", f"- 文件数量：{len(pkg['files'])}", f"- 宏定义数量：{len(pkg['macros'])}", f"- 声明数量：{len(pkg['declarations'])}", '']
        if not pkg['exists']:
            lines += ['未扫描：请检查环境变量和安装路径。', '']
            continue
        lines += ['### 文件清单', '']
        lines += [f"- `{x}`" for x in pkg['files']]
        lines += ['', '### 宏定义索引', '']
        if pkg['macros']:
            lines += ['| 宏名称 | 参数列表 | 文件 | 行号 |', '|---|---|---|---:|']
            for m in pkg['macros']:
                lines.append(f"| `{m['name']}` | `{m['arguments']}` | `{m['file']}` | {m['line']} |")
        else:
            lines += ['未发现符合简单文本正则的 `define。可能是宏位于其他文件类型、条件编译块或使用了非标准格式；需人工检查。']
        lines += ['', '### Module / Interface / Checker / Property / Sequence声明索引', '']
        if pkg['declarations']:
            lines += ['| 类型 | 名称 | 文件 | 行号 |', '|---|---|---|---:|']
            for d in pkg['declarations']:
                lines.append(f"| {d['kind']} | `{d['name']}` | `{d['file']}` | {d['line']} |")
        else:
            lines += ['未发现符合正则的声明；请检查包格式和文件类型。']
        lines += ['', '### Include关系', '']
        if pkg['includes']:
            lines += ['| 来源文件 | include | 解析目标 | 行号 |', '|---|---|---|---:|']
            for i in pkg['includes']:
                lines.append(f"| `{i['from']}` | `{i['include']}` | `{i['resolved_to'] or '未解析'}` | {i['line']} |")
        else:
            lines += ['未发现include指令。']
        lines += ['']
    lines += ['## VC Static重点文件定位', '']
    for name, paths in data['important_vc_static_files'].items():
        lines.append(f"- `{name}`：" + (', '.join(f'`{p}`' for p in paths) if paths else '未找到'))
    lines += ['', '## 后续分析要求', '',
              '1. 逐个打开 `sva_lib.h`、`sva_lib_core.h`、`sva_lib_imp.h`（如果存在）。',
              '2. 按include关系追踪依赖，逐层展开宏，不得仅凭宏名推断Checker功能。',
              '3. 对每个候选宏记录完整参数语义、采样时钟、复位、使能和底层Assert/Assume/Cover。',
              '4. 对VCS SVA包检查Module/Interface端口和参数，并通过真实示例核实实例化方式。',
              '5. 更新 `config/vendor_checker_map.json` 前必须完成语义和版本核实。', '']
    (out / 'library_inventory.md').write_text('\n'.join(lines), encoding='utf-8')
    print(f"扫描完成：{out / 'library_inventory.md'}")
    print(f"机器可读报告：{out / 'library_inventory.json'}")
    for p in data['packages']:
        print(f"{p['label']}: exists={p['exists']} files={len(p['files'])} macros={len(p['macros'])}")

if __name__ == '__main__':
    main()
