#!/usr/bin/env python3
"""Lightweight structural checks; this is not an SV compiler or formal proof."""
from pathlib import Path
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
required = [
    'README.md', 'AGENTS.md', 'config/sva_agent_config.json',
    'config/vendor_checker_map.json', 'common/sva_handshake_checker.sv',
    'common/sva_fifo_checker.sv', 'common/sva_fifo_data_checker.sv',
    'common/sva_fsm_checker.sv', 'common/sva_fsm_transition_checker.sv',
    'common/sva_arb_checker.sv', 'common/sva_register_checker.sv',
    'common/sva_reset_checker.sv', 'common/sva_data_checker.sv',
    'demo/rtl/rv_fifo_demo.sv',
    'demo/bind/sva_demo_bind.sv', 'demo/formal/formal_top.sv',
    'demo/formal/formal_assumptions.sv', 'demo/formal/formal_assertions.sv',
    'demo/formal/formal_covers.sv', 'demo/formal/formal.f',
    'formal/fpv/run_fpv.tcl.template',
    'formal/fta/run_fta.tcl.template', 'scripts/scan_synopsys_sva.py'
]
errors = []
for rel in required:
    if not (ROOT / rel).is_file():
        errors.append(f'MISSING: {rel}')

for rel in ['config/sva_agent_config.json', 'config/vendor_checker_map.json']:
    try:
        json.loads((ROOT / rel).read_text(encoding='utf-8'))
    except Exception as exc:
        errors.append(f'INVALID JSON: {rel}: {exc}')

readme = (ROOT / 'README.md').read_text(encoding='utf-8')
if not readme.startswith('# SVA Agent'):
    errors.append('README.md must start with the project title')
if '仅用于个人实验' not in readme.splitlines()[2]:
    errors.append('README top disclaimer missing or not near the top')

# Catch accidental claims that the local vendor APIs are already populated.
map_data = json.loads((ROOT / 'config/vendor_checker_map.json').read_text(encoding='utf-8'))
if map_data.get('status') != 'EMPTY_UNTIL_LOCAL_LIBRARY_AUDIT':
    errors.append('vendor checker map must remain explicitly unverified in the starter package')

if errors:
    print('\n'.join(errors), file=sys.stderr)
    sys.exit(1)
print(f'PASS: {len(required)} required files exist; JSON/config/disclaimer checks passed.')
print('NOTE: This script does not compile SystemVerilog, run VCS, or prove any property.')
