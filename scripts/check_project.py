#!/usr/bin/env python3
"""Fast source-tree and privacy checks for the AXI4-Lite UVM project."""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

required = [
    "rtl/axi4_lite_slave.sv",
    "tb/axi_interface.sv",
    "tb/axi_uvm_pkg.sv",
    "tb/axi_top.sv",
    "tb/classes/axi_transaction.svh",
    "tb/classes/axi_sequences.svh",
    "tb/classes/axi_driver.svh",
    "tb/classes/axi_monitor.svh",
    "tb/classes/axi_scoreboard.svh",
    "tb/classes/axi_coverage.svh",
    "tb/classes/axi_tests.svh",
    "sim/questa.do",
    "docs/requirements.md",
]
for relative in required:
    if not (ROOT / relative).is_file():
        errors.append(f"missing required file: {relative}")

pkg = (ROOT / "tb/axi_uvm_pkg.sv").read_text(encoding="utf-8")
for include in re.findall(r'`include\s+"([^"]+)"', pkg):
    if include == "uvm_macros.svh":
        continue
    if not (ROOT / "tb" / include).is_file():
        errors.append(f"package include does not exist: tb/{include}")

rtl = (ROOT / "rtl/axi4_lite_slave.sv").read_text(encoding="utf-8")
for feature, pattern in {
    "AXI write response": r"bvalid\s*<=\s*1'b1",
    "AXI read response": r"rvalid\s*<=\s*1'b1",
    "slave error response": r"RESP_SLVERR\s*=\s*2'b10",
    "byte strobes": r"effective_wstrb\[lane\]",
}.items():
    if not re.search(pattern, rtl):
        errors.append(f"DUT source is missing expected feature: {feature}")

classes = (ROOT / "tb/classes/axi_tests.svh").read_text(encoding="utf-8")
for test_name in (
    "axi_base_test",
    "axi_write_test",
    "axi_read_test",
    "axi_read_write_test",
    "axi_slverr_write_test",
    "axi_slverr_read_test",
):
    if f"class {test_name} " not in classes:
        errors.append(f"missing UVM test: {test_name}")

privacy_patterns = (re.compile(r"\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b", re.I), re.compile(r"\bAUTHOR\s*:", re.I))
for path in ROOT.rglob("*"):
    if path.is_file() and path.suffix.lower() in {".sv", ".svh", ".md", ".py", ".do", ".txt"}:
        content = path.read_text(encoding="utf-8", errors="replace")
        for pattern in privacy_patterns:
            if pattern.search(content):
                errors.append(f"possible identifying metadata in {path.relative_to(ROOT)}")

if errors:
    print("Project checks failed:")
    print("\n".join(f"- {error}" for error in errors))
    sys.exit(1)

print(f"Project checks passed ({len(required)} required files, package includes, expected UVM tests, and metadata scan).")
