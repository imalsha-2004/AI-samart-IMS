import io
from datetime import datetime, date, timedelta
from fpdf import FPDF
from services.database import query_dict, query_dict_one
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
import numpy as np


REPORT_DIR = None


class ReportPDF(FPDF):
    def header(self):
        self.set_font("Helvetica", "B", 16)
        self.set_text_color(108, 92, 231)
        self.cell(0, 10, "Smart IMS - Inventory Report", align="C", new_x="LMARGIN", new_y="NEXT")
        self.set_font("Helvetica", "", 8)
        self.set_text_color(120, 120, 140)
        self.cell(0, 6, f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M')}", align="C", new_x="LMARGIN", new_y="NEXT")
        self.line(10, self.get_y(), 200, self.get_y())
        self.ln(4)

    def footer(self):
        self.set_y(-15)
        self.set_font("Helvetica", "I", 7)
        self.set_text_color(140, 140, 160)
        self.cell(0, 10, f"Page {self.page_no()}/{{nb}}", align="C")

    def section_title(self, title):
        self.set_font("Helvetica", "B", 13)
        self.set_text_color(108, 92, 231)
        self.cell(0, 10, title, new_x="LMARGIN", new_y="NEXT")
        self.set_draw_color(108, 92, 231)
        self.line(10, self.get_y(), 200, self.get_y())
        self.ln(3)

    def sub_title(self, text):
        self.set_font("Helvetica", "B", 10)
        self.set_text_color(60, 60, 80)
        self.cell(0, 8, text, new_x="LMARGIN", new_y="NEXT")
        self.ln(1)

    def body_text(self, text):
        self.set_font("Helvetica", "", 9)
        self.set_text_color(40, 40, 50)
        self.multi_cell(0, 5, text)
        self.ln(2)

    def key_value(self, key, value, color=None):
        self.set_font("Helvetica", "B", 9)
        self.set_text_color(60, 60, 80)
        self.cell(80, 6, key)
        self.set_font("Helvetica", "", 9)
        if color:
            self.set_text_color(*color)
        else:
            self.set_text_color(40, 40, 50)
        self.cell(0, 6, str(value), new_x="LMARGIN", new_y="NEXT")

    def add_chart(self, fig_bytes, w=180, h=80):
        img = io.BytesIO(fig_bytes)
        self.image(img, x=15, w=w, h=h)
        self.ln(3)

    def add_table(self, headers, rows, col_widths=None):
        if col_widths is None:
            col_widths = [180 / len(headers)] * len(headers)
        self.set_font("Helvetica", "B", 8)
        self.set_fill_color(108, 92, 231)
        self.set_text_color(255, 255, 255)
        for i, h in enumerate(headers):
            self.cell(col_widths[i], 7, h, border=1, fill=True, align="C")
        self.ln()
        self.set_font("Helvetica", "", 7)
        self.set_text_color(40, 40, 50)
        fill = False
        for row in rows:
            if self.get_y() > 260:
                self.add_page()
            if fill:
                self.set_fill_color(245, 245, 250)
            else:
                self.set_fill_color(255, 255, 255)
            for i, val in enumerate(row):
                text = str(val)[:30] if val else ""
                self.cell(col_widths[i], 6, text, border=1, fill=True, align="C")
            self.ln()
            fill = not fill
        self.ln(3)


def fetch_all_data():
    data = {}

    data["total_products"] = query_dict_one(
        "SELECT COUNT(*) as cnt FROM products WHERE status = 'active'")
    data["total_products"] = data["total_products"]["cnt"] if data["total_products"] else 0

    data["total_categories"] = query_dict_one(
        "SELECT COUNT(*) as cnt FROM categories WHERE status = 'active'")
    data["total_categories"] = data["total_categories"]["cnt"] if data["total_categories"] else 0

    data["inventory_summary"] = query_dict_one("""
        SELECT
            COUNT(*) as total_items,
            COALESCE(SUM(quantity), 0) as total_units,
            COALESCE(SUM(CASE WHEN quantity <= min_quantity AND quantity > 0 THEN 1 ELSE 0 END), 0) as low_stock,
            COALESCE(SUM(CASE WHEN quantity = 0 THEN 1 ELSE 0 END), 0) as out_of_stock,
            COALESCE(SUM(CASE WHEN quantity >= max_quantity THEN 1 ELSE 0 END), 0) as overstock
        FROM inventory i
        JOIN products p ON i.product_id = p.product_id
        WHERE p.status = 'active'
    """)

    data["sales_summary"] = query_dict_one("""
        SELECT
            COUNT(*) as total_transactions,
            COALESCE(SUM(grand_total), 0) as total_revenue,
            COALESCE(AVG(grand_total), 0) as avg_transaction,
            COALESCE(MIN(sale_date), CURDATE()) as first_sale,
            COALESCE(MAX(sale_date), CURDATE()) as last_sale
        FROM sales
    """)

    data["sales_today"] = query_dict_one("""
        SELECT
            COUNT(*) as count,
            COALESCE(SUM(grand_total), 0) as revenue
        FROM sales WHERE DATE(sale_date) = CURDATE()
    """)

    data["sales_this_week"] = query_dict_one("""
        SELECT
            COUNT(*) as count,
            COALESCE(SUM(grand_total), 0) as revenue
        FROM sales WHERE YEARWEEK(sale_date) = YEARWEEK(CURDATE())
    """)

    data["sales_this_month"] = query_dict_one("""
        SELECT
            COUNT(*) as count,
            COALESCE(SUM(grand_total), 0) as revenue
        FROM sales WHERE MONTH(sale_date) = MONTH(CURDATE())
            AND YEAR(sale_date) = YEAR(CURDATE())
    """)

    data["payment_methods"] = query_dict("""
        SELECT payment_method, COUNT(*) as count, COALESCE(SUM(grand_total), 0) as revenue
        FROM sales GROUP BY payment_method ORDER BY revenue DESC
    """)

    data["daily_sales_30d"] = query_dict("""
        SELECT DATE(sale_date) as date, COUNT(*) as count, COALESCE(SUM(grand_total), 0) as revenue
        FROM sales WHERE sale_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        GROUP BY DATE(sale_date) ORDER BY date
    """)

    data["top_products"] = query_dict("""
        SELECT p.name, SUM(si.quantity) as total_sold, SUM(si.total_price) as total_revenue,
               COUNT(DISTINCT s.sale_id) as sale_count
        FROM sales_items si
        JOIN sales s ON si.sale_id = s.sale_id
        JOIN products p ON si.product_id = p.product_id
        WHERE p.status = 'active'
        GROUP BY si.product_id, p.name
        ORDER BY total_sold DESC LIMIT 10
    """)

    data["category_sales"] = query_dict("""
        SELECT c.name, COUNT(DISTINCT s.sale_id) as sale_count,
               COALESCE(SUM(si.total_price), 0) as revenue
        FROM categories c
        JOIN products p ON c.category_id = p.category_id
        LEFT JOIN sales_items si ON p.product_id = si.product_id
        LEFT JOIN sales s ON si.sale_id = s.sale_id
        WHERE c.status = 'active' AND p.status = 'active'
        GROUP BY c.category_id, c.name
        ORDER BY revenue DESC
    """)

    data["stock_by_category"] = query_dict("""
        SELECT c.name, COUNT(i.inventory_id) as product_count,
               COALESCE(SUM(i.quantity), 0) as total_units
        FROM categories c
        JOIN products p ON c.category_id = p.category_id
        LEFT JOIN inventory i ON p.product_id = i.product_id
        WHERE c.status = 'active' AND p.status = 'active'
        GROUP BY c.category_id, c.name
        ORDER BY total_units DESC
    """)

    data["low_stock_products"] = query_dict("""
        SELECT p.name, i.quantity, i.min_quantity,
               COALESCE(i.quantity - i.min_quantity, 0) as deficit
        FROM inventory i
        JOIN products p ON i.product_id = p.product_id
        WHERE p.status = 'active' AND i.quantity <= i.min_quantity
        ORDER BY i.quantity ASC LIMIT 15
    """)

    data["recent_sales"] = query_dict("""
        SELECT s.invoice_number, s.grand_total, s.payment_method,
               DATE_FORMAT(s.sale_date, '%%Y-%%m-%%d %%H:%%i') as sale_date
        FROM sales s ORDER BY s.sale_date DESC LIMIT 10
    """)

    data["generated_at"] = datetime.now().isoformat()
    return data


def generate_charts(data):
    charts = {}

    fig, ax = plt.subplots(figsize=(8, 3))
    fig.patch.set_facecolor('white')
    ax.set_facecolor('white')
    daily = data.get("daily_sales_30d", [])
    if daily:
        dates = [d["date"] for d in daily]
        revs = [float(d["revenue"]) for d in daily]
        ax.plot(dates, revs, color='#6c5ce7', linewidth=2, marker='o', markersize=3)
        ax.fill_between(dates, revs, alpha=0.1, color='#6c5ce7')
        ax.set_title("Daily Revenue (Last 30 Days)", fontsize=11, pad=10)
        ax.set_ylabel("Revenue ($)")
        ax.tick_params(axis='x', rotation=45, labelsize=7)
        ax.tick_params(axis='y', labelsize=8)
        ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda v, _: f'${v:,.0f}'))
        fig.tight_layout()
        buf = io.BytesIO()
        fig.savefig(buf, format='png', dpi=150)
        buf.seek(0)
        charts["daily_revenue"] = buf.getvalue()
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(5, 3))
    fig.patch.set_facecolor('white')
    cats = data.get("category_sales", [])
    if cats:
        labels = [c["name"][:15] for c in cats]
        vals = [float(c["revenue"]) for c in cats]
        colors = plt.cm.Set2(np.linspace(0, 1, len(labels)))
        wedges, texts, autotexts = ax.pie(
            vals, labels=None, autopct='%1.1f%%',
            colors=colors, startangle=90, textprops={'fontsize': 7})
        ax.legend(wedges, labels, title="Categories", loc="center left",
                  bbox_to_anchor=(1, 0, 0.5, 1), fontsize=7)
        ax.set_title("Revenue by Category", fontsize=11, pad=10)
        fig.tight_layout()
        buf = io.BytesIO()
        fig.savefig(buf, format='png', dpi=150, bbox_inches='tight')
        buf.seek(0)
        charts["category_revenue"] = buf.getvalue()
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(6, 3))
    fig.patch.set_facecolor('white')
    top = data.get("top_products", [])
    if top:
        names = [t["name"][:18] for t in top]
        sold = [int(t["total_sold"]) for t in top]
        bars = ax.barh(range(len(names)), sold, color='#00cec9', height=0.6)
        ax.set_yticks(range(len(names)))
        ax.set_yticklabels(names, fontsize=7)
        ax.set_xlabel("Units Sold", fontsize=9)
        ax.set_title("Top Selling Products", fontsize=11, pad=10)
        ax.invert_yaxis()
        for bar, val in zip(bars, sold):
            ax.text(bar.get_width() + 0.5, bar.get_y() + bar.get_height() / 2,
                    str(val), va='center', fontsize=7)
        fig.tight_layout()
        buf = io.BytesIO()
        fig.savefig(buf, format='png', dpi=150)
        buf.seek(0)
        charts["top_products"] = buf.getvalue()
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(5, 2.5))
    fig.patch.set_facecolor('white')
    pm = data.get("payment_methods", [])
    if pm:
        labels = [p["payment_method"].title() for p in pm]
        vals = [float(p["revenue"]) for p in pm]
        colors_bar = ['#6c5ce7', '#00cec9', '#fdcb6e']
        bars = ax.bar(labels, vals, color=colors_bar[:len(labels)], width=0.5)
        ax.set_title("Revenue by Payment Method", fontsize=11, pad=10)
        ax.set_ylabel("Revenue ($)")
        ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda v, _: f'${v:,.0f}'))
        for bar, val in zip(bars, vals):
            ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 10,
                    f'${val:,.0f}', ha='center', va='bottom', fontsize=8)
        fig.tight_layout()
        buf = io.BytesIO()
        fig.savefig(buf, format='png', dpi=150)
        buf.seek(0)
        charts["payment_methods"] = buf.getvalue()
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(5, 2.5))
    fig.patch.set_facecolor('white')
    sc = data.get("stock_by_category", [])
    if sc:
        names = [c["name"][:15] for c in sc]
        units = [int(c["total_units"]) for c in sc]
        colors_d = plt.cm.Paired(np.linspace(0, 1, len(names)))
        bars = ax.bar(names, units, color=colors_d, width=0.5)
        ax.set_title("Stock Units by Category", fontsize=11, pad=10)
        ax.set_ylabel("Total Units")
        ax.tick_params(axis='x', rotation=30, labelsize=7)
        for bar, val in zip(bars, units):
            ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 5,
                    str(val), ha='center', va='bottom', fontsize=7)
        fig.tight_layout()
        buf = io.BytesIO()
        fig.savefig(buf, format='png', dpi=150)
        buf.seek(0)
        charts["stock_by_category"] = buf.getvalue()
    plt.close(fig)

    return charts


def generate_report(data, charts):
    pdf = ReportPDF()
    pdf.alias_nb_pages()
    pdf.set_auto_page_break(auto=True, margin=20)

    pdf.add_page()
    pdf.set_font("Helvetica", "B", 24)
    pdf.set_text_color(108, 92, 231)
    pdf.ln(10)
    pdf.cell(0, 14, "Inventory Management Report", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("Helvetica", "", 11)
    pdf.set_text_color(100, 100, 120)
    pdf.cell(0, 8, f"Smart IMS - {datetime.now().strftime('%B %d, %Y')}", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.ln(8)

    pdf.section_title("Executive Summary")
    inv = data.get("inventory_summary") or {}
    sales = data.get("sales_summary") or {}
    today_s = data.get("sales_today") or {}
    week_s = data.get("sales_this_week") or {}
    month_s = data.get("sales_this_month") or {}
    pdf.key_value("Total Products", data.get("total_products", 0))
    pdf.key_value("Total Categories", data.get("total_categories", 0))
    pdf.key_value("Total Inventory Items", inv.get("total_items", 0))
    pdf.key_value("Total Units in Stock", inv.get("total_units", 0))
    pdf.key_value("Low Stock Items", inv.get("low_stock", 0), color=(220, 80, 60))
    pdf.key_value("Out of Stock Items", inv.get("out_of_stock", 0), color=(200, 50, 40))
    pdf.key_value("Overstock Items", inv.get("overstock", 0), color=(60, 160, 220))
    pdf.key_value("Total Revenue (All Time)", f"${float(sales.get('total_revenue', 0)):,.2f}")
    pdf.key_value("Total Transactions", sales.get("total_transactions", 0))
    pdf.key_value("Avg Transaction Value", f"${float(sales.get('avg_transaction', 0)):,.2f}")
    pdf.ln(4)

    pdf.section_title("Sales Performance")
    pdf.sub_title("Period Breakdown")
    pdf.key_value("Today", f"${float(today_s.get('revenue', 0)):,.2f} ({today_s.get('count', 0)} transactions)")
    pdf.key_value("This Week", f"${float(week_s.get('revenue', 0)):,.2f} ({week_s.get('count', 0)} transactions)")
    pdf.key_value("This Month", f"${float(month_s.get('revenue', 0)):,.2f} ({month_s.get('count', 0)} transactions)")
    pdf.ln(4)

    if "daily_revenue" in charts:
        pdf.sub_title("Revenue Trend (Last 30 Days)")
        pdf.add_chart(charts["daily_revenue"])
    if "category_revenue" in charts:
        pdf.sub_title("Revenue by Category")
        pdf.add_chart(charts["category_revenue"], w=120, h=70)
    if "payment_methods" in charts:
        pdf.sub_title("Payment Method Analysis")
        pdf.add_chart(charts["payment_methods"], w=120, h=60)

    pdf.add_page()
    pdf.section_title("Top Selling Products")
    if "top_products" in charts:
        pdf.add_chart(charts["top_products"])
    top = data.get("top_products", [])
    if top:
        pdf.add_table(
            ["Product", "Units Sold", "Revenue", "Sale Count"],
            [[t["name"][:25], int(t["total_sold"]),
              f"${float(t['total_revenue']):,.2f}", t["sale_count"]]
             for t in top],
            [65, 25, 50, 30]
        )

    pdf.section_title("Inventory Health")
    pdf.sub_title("Stock by Category")
    if "stock_by_category" in charts:
        pdf.add_chart(charts["stock_by_category"])
    pdf.sub_title("Low Stock Items")
    low_stock = data.get("low_stock_products", [])
    if low_stock:
        pdf.add_table(
            ["Product", "Current", "Min", "Deficit"],
            [[p["name"][:25], int(p["quantity"]),
              int(p["min_quantity"]), int(p["deficit"])]
             for p in low_stock],
            [70, 25, 25, 30]
        )
    else:
        pdf.body_text("No low stock items found.")

    pdf.section_title("Recent Transactions")
    recent = data.get("recent_sales", [])
    if recent:
        pdf.add_table(
            ["Invoice", "Total", "Method", "Date"],
            [[r["invoice_number"][:18],
              f"${float(r['grand_total']):,.2f}",
              r["payment_method"].title() if r["payment_method"] else "",
              r["sale_date"]]
             for r in recent],
            [45, 30, 30, 65]
        )

    pdf.section_title("Payment Method Distribution")
    pm = data.get("payment_methods", [])
    if pm:
        pdf.add_table(
            ["Method", "Transactions", "Revenue"],
            [[p["payment_method"].title(), int(p["count"]), f"${float(p['revenue']):,.2f}"]
             for p in pm],
            [60, 50, 60]
        )

    buf = io.BytesIO()
    pdf.output(buf)
    buf.seek(0)
    return buf
