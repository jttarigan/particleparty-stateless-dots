"""Excel workbooks next to the paper figures (LAB.md, paper finishing): the plotted values plus native Excel charts,
so the author can remake each chart by hand. Shared by tools/bench/figures.py and tools/legibility/figures.py.

  book(out_dir, name, [(sheet title, header, rows, [(chart title, y label, columns), ...]), ...])
Column A is x; each chart plots the listed (1-based) columns against it as a scatter with lines.
"""
from openpyxl import Workbook
from openpyxl.chart import Reference, ScatterChart, Series

def sheet(wb, title, head, table, charts):
    """One worksheet: x in column A, one series per further column; charts = [(title, y label, columns)]."""
    ws = wb.create_sheet(title[:31])
    ws.append(head)
    for row in table:
        ws.append(row)
    n = len(table) + 1
    for j, (ctitle, ylab, cols) in enumerate(charts):
        ch = ScatterChart(); ch.title = ctitle; ch.style = 13; ch.height, ch.width = 8, 14
        ch.x_axis.title = head[0]; ch.y_axis.title = ylab
        xs = Reference(ws, min_col=1, min_row=2, max_row=n)
        for c in cols:
            se = Series(Reference(ws, min_col=c, min_row=1, max_row=n), xs, title_from_data=True)
            se.marker.symbol = "circle"; ch.series.append(se)
        ws.add_chart(ch, f"{chr(ord('A') + len(head) + 1)}{2 + 17 * j}")

def book(out, name, sheets):
    wb = Workbook(); wb.remove(wb.active)
    for s in sheets:
        sheet(wb, *s)
    wb.save(out / f"{name}.xlsx")
    print(f"written {out / name}.xlsx")
