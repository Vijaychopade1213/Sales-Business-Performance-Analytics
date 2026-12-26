"""Render the trusted project's EDA figures in an isolated working directory."""
import contextlib
import json
import os
from pathlib import Path
import re
import shutil
import tempfile

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
NOTEBOOK = ROOT / "notebooks" / "06_exploratory_data_analysis.ipynb"
OUTPUT = ROOT / "images" / "eda"
SECTIONS = {
    6: "01_univariate", 16: "02_bivariate", 39: "03_multivariate",
    57: "04_correlation", 67: "05_outliers", 80: "06_financial",
    87: "07_time_series", 98: "08_products", 106: "09_regional",
    114: "10_customers", 122: "11_discounts",
}


def clean(value):
    return " ".join(value.split())


def render():
    cells = json.loads(NOTEBOOK.read_text(encoding="utf-8"))["cells"]
    records = []
    namespace = {"display": lambda *args, **kwargs: None, "__name__": "__main__"}
    original_show = plt.show
    original_dir = Path.cwd()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        data = Path("data/processed/retail_sales_transformed.csv")
        (work / data).parent.mkdir(parents=True)
        shutil.copyfile(ROOT / data, work / data)
        (work / "reports").mkdir()
        (work / "notebooks").mkdir()
        os.chdir(work / "notebooks")

        def capture(*args, **kwargs):
            for number in list(plt.get_fignums()):
                figure = plt.figure(number)
                axes = [ax for ax in figure.axes if ax.has_data() or ax.texts or ax.tables]
                if not axes:
                    raise ValueError(f"Empty figure in cell {index}")
                titles = [clean(ax.get_title()) for ax in axes if ax.get_title()]
                heading = clean(figure._suptitle.get_text()) if figure._suptitle else ""
                label = heading or " / ".join(titles[:2]) or topic
                slug = re.sub("[^a-z0-9]+", "_", label.lower()).strip("_")[:54].rstrip("_")
                sequence = len(records) - start + 1
                relative = f"{section}/c{index:03d}_{sequence:02d}_{slug}.png"
                target = stage / relative
                target.parent.mkdir(exist_ok=True)
                figure.savefig(target, dpi=180, bbox_inches="tight", pad_inches=0.22,
                               facecolor=figure.get_facecolor(), pil_kwargs={"compress_level": 2})
                with Image.open(target) as png:
                    png.load()
                    width, height = png.size
                    if png.format != "PNG" or png.convert("L").getextrema()[0] >= 245:
                        raise ValueError(f"Invalid or blank: {relative}")
                records.append(dict(section=section, cell_index=index, cell_id=cell["id"],
                                    topic=topic, figure=sequence, title=label,
                                    panels=" | ".join(titles), width=width, height=height,
                                    path=relative, bytes=target.stat().st_size))
                plt.close(figure)

        plt.show = capture
        try:
            with open(os.devnull, "w") as sink:
                for index, cell in enumerate(cells):
                    source = "".join(cell["source"]).strip()
                    if source.startswith("# Step 96."):
                        break
                    if cell["cell_type"] != "code" or not source:
                        continue
                    if source.startswith(("# Step 94.8:", "# Step 95.7:", "# Step 95.8:")):
                        continue
                    topic = clean(source.splitlines()[0].lstrip("# "))
                    section = SECTIONS[max((k for k in SECTIONS if k <= index), default=6)]
                    start = len(records)
                    with contextlib.redirect_stdout(sink):
                        exec(compile(source, f"EDA cell {index}", "exec"), namespace)
                    saved = sum("image/png" in o.get("data", {}) for o in cell["outputs"])
                    if plt.get_fignums():
                        capture()
                    if saved or "plt.show(" in source:
                        expected = saved or source.count("plt.show(")
                        if len(records) - start != expected:
                            raise ValueError(f"Cell {index}: expected {expected}, got {len(records)-start}")
                        print(index, len(records), flush=True)
        finally:
            plt.show = original_show
            os.chdir(original_dir)
        if not namespace["df"].equals(namespace["df_eda"]):
            raise ValueError("Source data changed")
    return records


if __name__ == "__main__":
    if OUTPUT.exists():
        raise FileExistsError(f"Preserve or move existing export before rebuilding: {OUTPUT}")
    with tempfile.TemporaryDirectory(dir=OUTPUT.parent) as folder:
        stage = Path(folder) / "eda"
        stage.mkdir()
        inventory = render()
        (stage / "inventory.json").write_text(
            json.dumps(inventory, indent=2, ensure_ascii=False), encoding="utf-8"
        )
        stage.rename(OUTPUT)
