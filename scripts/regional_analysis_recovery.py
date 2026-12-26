"""Rebuild Steps 93.1 and 93.2 from the trusted local EDA notebook.

Run with %run ../scripts/regional_analysis_recovery.py from notebooks/.
This reloads the processed CSV and replaces the recovered notebook variables.
It does not export reports. For a full analysis, run the notebook in order.
"""
import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from IPython.display import display


def recover_regional_analysis():
    root = Path(__file__).resolve().parents[1]
    notebook = root / "notebooks" / "06_exploratory_data_analysis.ipynb"
    cells = json.loads(notebook.read_text(encoding="utf-8"))["cells"]
    sources = [
        "".join(cell["source"]).strip()
        for cell in cells if cell["cell_type"] == "code"
    ]
    data = pd.read_csv(
        root / "data" / "processed" / "retail_sales_transformed.csv",
        parse_dates=["order_date"],
    )
    state = dict(BASE_DIR=root, df=data, df_eda=data.copy(), pd=pd, np=np,
                 plt=plt, display=display)
    # Use the same financial benchmarks and aggregation helper as a full run.
    for step in ("90.1", "92.1", "92.2", "93.1", "93.2"):
        matches = [s for s in sources if s.startswith(f"# Step {step}:")]
        if len(matches) != 1:
            raise RuntimeError(f"Expected one code cell for Step {step}, found {len(matches)}")
        exec(compile(matches[0], f"{notebook} Step {step}", "exec"), state)
    return {
        key: value for key, value in state.items()
        if key.startswith(("region_", "regional_", "visual_", "financial_"))
        or key in {"df", "df_eda", "BASE_DIR", "create_product_performance_summary"}
    }


if __name__ == "__main__":
    globals().update(recover_regional_analysis())
