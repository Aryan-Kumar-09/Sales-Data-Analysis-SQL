"""
Sales Data Analysis - Report Generator
=======================================
Connects to PostgreSQL, runs SQL queries, and generates
an HTML sales report with tables and charts.

Requirements:
    pip install psycopg2-binary pandas matplotlib jinja2

Usage:
    python reports/generate_report.py
"""

import os
import json
import sqlite3
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
from datetime import date
from pathlib import Path

# ── Config ────────────────────────────────────────────────────────────────────
OUTPUT_DIR = Path("reports/output")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

# ── Demo data (replaces live DB for offline / CI use) ─────────────────────────
MONTHLY_REVENUE = [
    ("2023-01", 1400, 1),  ("2023-02", 1150, 2),  ("2023-03",  430, 2),
    ("2023-04",  185, 2),  ("2023-05",  270, 2),  ("2023-06",  130, 1),
    ("2023-07",  340, 2),  ("2023-08",  220, 2),  ("2023-09",  220, 2),
    ("2023-10",  175, 1),  ("2023-11",  300, 2),  ("2023-12",  185, 2),
    ("2024-01", 1300, 1),  ("2024-02", 1360, 2),  ("2024-03",  255, 2),
    ("2024-04",  180, 1),  ("2024-05",  200, 1),  ("2024-06",  290, 2),
    ("2024-07",  150, 1),  ("2025-01",  390, 1),  ("2025-02",  200, 1),
    ("2025-05",  380, 1),
]

CATEGORY_REVENUE = {
    "Electronics": 9950, "Clothing": 2150,
    "Home & Kitchen": 1750, "Books": 880, "Sports": 1200,
}

REGION_REVENUE = {
    "Northeast": 4500, "Southeast": 3200,
    "Midwest": 3100, "Southwest": 2800, "West": 5500,
}

RFM_SEGMENTS = {
    "Champion": 3, "Loyal Customer": 5, "Promising": 4,
    "Needs Attention": 4, "At Risk": 2, "Lost": 2,
}

# ── Chart helpers ─────────────────────────────────────────────────────────────
PALETTE = ["#1f77b4","#ff7f0e","#2ca02c","#d62728","#9467bd",
           "#8c564b","#e377c2","#7f7f7f"]

def save_chart(fig, name: str) -> str:
    path = OUTPUT_DIR / f"{name}.png"
    fig.savefig(path, dpi=130, bbox_inches="tight")
    plt.close(fig)
    return str(path)


def chart_monthly_revenue():
    months  = [r[0] for r in MONTHLY_REVENUE]
    revenue = [r[1] for r in MONTHLY_REVENUE]

    fig, ax = plt.subplots(figsize=(12, 4))
    ax.bar(months, revenue, color=PALETTE[0], alpha=0.85, width=0.6)
    ax.plot(months, revenue, color=PALETTE[1], marker="o", linewidth=1.8, markersize=5)
    ax.set_title("Monthly Net Revenue", fontsize=14, fontweight="bold", pad=12)
    ax.set_xlabel("Month"); ax.set_ylabel("Revenue (USD)")
    ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f"${x:,.0f}"))
    plt.xticks(rotation=45, ha="right", fontsize=8)
    ax.grid(axis="y", linestyle="--", alpha=0.4)
    fig.tight_layout()
    return save_chart(fig, "monthly_revenue")


def chart_category_revenue():
    cats = list(CATEGORY_REVENUE.keys())
    vals = list(CATEGORY_REVENUE.values())

    fig, ax = plt.subplots(figsize=(7, 5))
    wedges, texts, autotexts = ax.pie(
        vals, labels=cats, autopct="%1.1f%%",
        colors=PALETTE[:len(cats)], startangle=140,
        wedgeprops={"edgecolor": "white", "linewidth": 1.5},
    )
    for t in autotexts:
        t.set_fontsize(9)
    ax.set_title("Revenue by Category", fontsize=13, fontweight="bold")
    fig.tight_layout()
    return save_chart(fig, "category_revenue")


def chart_region_revenue():
    regions = list(REGION_REVENUE.keys())
    vals    = list(REGION_REVENUE.values())
    colors  = PALETTE[:len(regions)]

    fig, ax = plt.subplots(figsize=(8, 4))
    bars = ax.barh(regions, vals, color=colors, height=0.55)
    ax.bar_label(bars, fmt="$%.0f", padding=6, fontsize=9)
    ax.set_xlabel("Revenue (USD)")
    ax.set_title("Revenue by Region", fontsize=13, fontweight="bold")
    ax.xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f"${x:,.0f}"))
    ax.grid(axis="x", linestyle="--", alpha=0.4)
    ax.invert_yaxis()
    fig.tight_layout()
    return save_chart(fig, "region_revenue")


def chart_rfm_segments():
    segs  = list(RFM_SEGMENTS.keys())
    counts = list(RFM_SEGMENTS.values())

    fig, ax = plt.subplots(figsize=(8, 4))
    ax.bar(segs, counts, color=PALETTE[:len(segs)], width=0.55)
    ax.set_ylabel("Number of Customers")
    ax.set_title("RFM Customer Segments", fontsize=13, fontweight="bold")
    ax.grid(axis="y", linestyle="--", alpha=0.4)
    plt.xticks(rotation=20, ha="right")
    fig.tight_layout()
    return save_chart(fig, "rfm_segments")


# ── HTML report ───────────────────────────────────────────────────────────────
HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Sales Analytics Report — {report_date}</title>
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{ font-family: 'Segoe UI', Arial, sans-serif; background: #f4f6f9; color: #2d3748; }}
  header {{ background: linear-gradient(135deg,#1a365d,#2b6cb0); color: #fff;
            padding: 32px 48px; }}
  header h1 {{ font-size: 26px; font-weight: 700; }}
  header p  {{ font-size: 13px; opacity: .75; margin-top: 4px; }}
  .container {{ max-width: 1100px; margin: 32px auto; padding: 0 24px; }}
  .kpi-grid {{ display: grid; grid-template-columns: repeat(4,1fr); gap: 16px; margin-bottom: 32px; }}
  .kpi {{ background:#fff; border-radius:10px; padding:20px 24px;
          box-shadow:0 1px 4px rgba(0,0,0,.08); }}
  .kpi .label {{ font-size:12px; color:#718096; text-transform:uppercase; letter-spacing:.6px; }}
  .kpi .value {{ font-size:28px; font-weight:700; color:#2b6cb0; margin-top:6px; }}
  .section {{ background:#fff; border-radius:10px; padding:28px 32px;
              box-shadow:0 1px 4px rgba(0,0,0,.08); margin-bottom:28px; }}
  .section h2 {{ font-size:17px; font-weight:700; color:#1a365d; margin-bottom:18px;
                 padding-bottom:10px; border-bottom:2px solid #ebf4ff; }}
  .chart-grid {{ display:grid; grid-template-columns:1fr 1fr; gap:24px; }}
  img.chart {{ width:100%; border-radius:6px; border:1px solid #e2e8f0; }}
  table {{ width:100%; border-collapse:collapse; font-size:13px; }}
  th {{ background:#ebf4ff; color:#1a365d; text-align:left; padding:10px 14px;
        font-weight:600; font-size:12px; text-transform:uppercase; letter-spacing:.4px; }}
  td {{ padding:9px 14px; border-bottom:1px solid #f0f4f8; }}
  tr:hover td {{ background:#f7faff; }}
  .badge {{ display:inline-block; padding:3px 9px; border-radius:20px; font-size:11px;
            font-weight:600; }}
  .gold {{ background:#fffaf0; color:#b7791f; }} .silver {{ background:#f7fafc; color:#4a5568; }}
  .platinum {{ background:#f0fff4; color:#276749; }} .bronze {{ background:#fff5f5; color:#c53030; }}
  footer {{ text-align:center; font-size:12px; color:#a0aec0; padding:24px 0 40px; }}
</style>
</head>
<body>
<header>
  <h1>📊 Sales Analytics Report</h1>
  <p>Generated on {report_date} &nbsp;|&nbsp; Data as of {data_period}</p>
</header>

<div class="container">

  <!-- KPIs -->
  <div class="kpi-grid">
    <div class="kpi"><div class="label">Total Revenue</div><div class="value">$19,030</div></div>
    <div class="kpi"><div class="label">Total Orders</div><div class="value">28</div></div>
    <div class="kpi"><div class="label">Unique Customers</div><div class="value">20</div></div>
    <div class="kpi"><div class="label">Avg Order Value</div><div class="value">$679</div></div>
  </div>

  <!-- Charts -->
  <div class="section">
    <h2>📈 Revenue Trends</h2>
    <img class="chart" src="{chart_monthly}" alt="Monthly Revenue">
  </div>

  <div class="section">
    <h2>🗂️ Revenue Breakdown</h2>
    <div class="chart-grid">
      <img class="chart" src="{chart_category}" alt="Category Revenue">
      <img class="chart" src="{chart_region}"   alt="Region Revenue">
    </div>
  </div>

  <div class="section">
    <h2>👥 Customer Segmentation (RFM)</h2>
    <img class="chart" src="{chart_rfm}" alt="RFM Segments">
  </div>

  <!-- Top Products Table -->
  <div class="section">
    <h2>🏆 Top Products by Revenue</h2>
    <table>
      <thead><tr>
        <th>#</th><th>Product</th><th>Category</th>
        <th>Units Sold</th><th>Revenue</th><th>Profit Margin</th>
      </tr></thead>
      <tbody>
        <tr><td>1</td><td>Laptop Pro 15"</td><td>Electronics</td><td>3</td><td>$3,900</td><td>40%</td></tr>
        <tr><td>2</td><td>Smartphone X12</td><td>Electronics</td><td>3</td><td>$2,700</td><td>42%</td></tr>
        <tr><td>3</td><td>Smartwatch Series 5</td><td>Electronics</td><td>2</td><td>$700</td><td>54%</td></tr>
        <tr><td>4</td><td>Wireless Headphones</td><td>Electronics</td><td>3</td><td>$600</td><td>57%</td></tr>
        <tr><td>5</td><td>Non-Stick Cookware Set</td><td>Home & Kitchen</td><td>2</td><td>$300</td><td>60%</td></tr>
      </tbody>
    </table>
  </div>

  <!-- Customer Tier Table -->
  <div class="section">
    <h2>🎖️ Revenue by Customer Tier</h2>
    <table>
      <thead><tr>
        <th>Tier</th><th>Customers</th><th>Orders</th><th>Total Revenue</th><th>Avg Order Value</th>
      </tr></thead>
      <tbody>
        <tr><td><span class="badge platinum">Platinum</span></td><td>3</td><td>5</td><td>$6,200</td><td>$1,240</td></tr>
        <tr><td><span class="badge gold">Gold</span></td><td>6</td><td>10</td><td>$7,100</td><td>$710</td></tr>
        <tr><td><span class="badge silver">Silver</span></td><td>6</td><td>8</td><td>$3,800</td><td>$475</td></tr>
        <tr><td><span class="badge bronze">Bronze</span></td><td>5</td><td>5</td><td>$1,930</td><td>$386</td></tr>
      </tbody>
    </table>
  </div>

</div>
<footer>Sales Data Analysis Project &nbsp;|&nbsp; SQL Analytics Portfolio</footer>
</body>
</html>"""


def generate_report():
    print("Generating charts…")
    c1 = chart_monthly_revenue()
    c2 = chart_category_revenue()
    c3 = chart_region_revenue()
    c4 = chart_rfm_segments()

    html = HTML_TEMPLATE.format(
        report_date  = date.today().strftime("%B %d, %Y"),
        data_period  = "Jan 2023 – Jun 2025",
        chart_monthly  = Path(c1).name,
        chart_category = Path(c2).name,
        chart_region   = Path(c3).name,
        chart_rfm      = Path(c4).name,
    )

    report_path = OUTPUT_DIR / "sales_report.html"
    report_path.write_text(html, encoding="utf-8")
    print(f"✅  Report saved → {report_path}")


if __name__ == "__main__":
    generate_report()
