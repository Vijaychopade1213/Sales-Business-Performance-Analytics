"""Regenerate a checked Excel dashboard in a private staging directory."""
from datetime import datetime
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import traceback
from zipfile import ZipFile

import numpy as np
import pandas as pd
from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "excel"
SOURCE = Path("data/processed/retail_sales_transformed.csv")
REFERENCE = Path("reports/business_kpi_summary.csv")
STEPS = ["build_excel_formulas.py", "build_excel_pivots.ps1",
         "build_excel_slicers.ps1", "build_excel_formatting.ps1",
         "verify_excel_formatting.ps1"]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def verify(path, checks, source):
    with ZipFile(path) as archive:
        if archive.testzip() is not None:
            raise ValueError("Damaged Excel package")
    wb = load_workbook(path, read_only=True, data_only=True)
    try:
        sheet = wb["Dashboard"]
        cards = [sheet[cell].value for cell in ("M7", "A7", "E7", "I7", "Q7")]
        if wb["Transactions"].max_row != len(source) + 1:
            raise ValueError("Transaction count mismatch")
    finally:
        wb.close()

    def compare(frame, values):
        revenue, profit = frame.net_revenue.sum(), frame.profit.sum()
        expected = [len(frame), revenue, profit, profit / revenue, frame.net_revenue.mean()]
        np.testing.assert_allclose(values, expected, atol=.005, rtol=0)
        np.testing.assert_allclose(values[3], expected[3], atol=1e-10, rtol=0)

    compare(source, cards)
    filters = pd.read_csv(checks)
    if len(filters) != 5:
        raise ValueError("Incomplete slicer test")
    for label, *values in filters.itertuples(index=False, name=None):
        key, value = label.split("|")
        key = "sales_channel" if key == "Channel" else key.lower()
        source = source.loc[source[key].astype(str).eq(value)]
        compare(source, values)


def run(log):
    with tempfile.TemporaryDirectory(dir=OUTPUT, prefix="run_") as folder:
        work = Path(folder)
        (work / "excel").mkdir()
        inputs = [SOURCE, REFERENCE] + [Path("scripts") / x for x in STEPS + ["pivot_data.py"]]
        for item in inputs:
            (work / item).parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(ROOT / item, work / item)
        for number, script in enumerate(STEPS, 1):
            line = f"[{number}/{len(STEPS)}] {script}"
            print(line, flush=True)
            print(line, file=log, flush=True)
            cmd = ([sys.executable, "-B"] if script.endswith(".py")
                   else ["powershell.exe", "-NoProfile", "-NonInteractive", "-File"])
            subprocess.run(cmd + [str(work / "scripts" / script)], cwd=work,
                           env=dict(os.environ, SALES_REPORT_PYTHON=sys.executable),
                           check=True, stdout=log, stderr=subprocess.STDOUT)
        report = work / "excel/Sales_Formatted.xlsx"
        checks = work / "excel/formatted_checks.csv"
        verify(report, checks, pd.read_csv(work / SOURCE))
        for item in inputs:
            if digest(work / item) != digest(ROOT / item):
                raise RuntimeError(f"Input changed during build: {item}")
        target = OUTPUT / "Sales_Automated.xlsx"
        shutil.copyfile(checks, Path(log.name).with_suffix(".csv"))
        print("Source SHA256", digest(work / SOURCE), file=log)
        print("Workbook SHA256", digest(report), file=log, flush=True)
        report.replace(target)
        print("PASS", target, file=log)
        print("PASS", target)


if __name__ == "__main__":
    logs = OUTPUT / "run_logs"
    logs.mkdir(exist_ok=True, parents=True)
    log_path = logs / datetime.now().strftime("%Y%m%d_%H%M%S_%f.log")
    print("Log:", log_path, flush=True)
    with log_path.open("x", encoding="utf8") as log:
        try:
            run(log)
        except Exception:
            traceback.print_exc(file=log)
            raise
