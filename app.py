import os
import re
import time
from datetime import datetime
from io import BytesIO
from flask import Flask, render_template, request, jsonify, redirect, url_for, flash, send_file
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import create_engine, func, text
from sqlalchemy.engine.url import make_url
import docx
from docxtpl import DocxTemplate

# PDF report generation
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import cm
from reportlab.graphics.charts.barcharts import VerticalBarChart
from reportlab.graphics.shapes import Drawing, String
from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle
try:
    from convert_doc import convert_legacy_doc
except ImportError:
    def convert_legacy_doc():
        """
        Fallback when convert_doc.py is deleted.
        Returns the path to the pre-converted and sanitized ACTA DE DONACION.docx template.
        """
        docx_path = os.path.join(app.root_path, "ACTA DE DONACION.docx")
        if os.path.exists(docx_path):
            return docx_path
        return None

# Initialize Flask App
app = Flask(__name__)
app.secret_key = "oaps_inventory_secret_key_2026"

# Configure PostgreSQL using pg8000 driver.
# DATABASE_URL comes from docker-compose.yml when running in containers;
# the default points to the local PostgreSQL used for development.
DATABASE_URI = os.environ.get(
    "DATABASE_URL",
    "postgresql+pg8000://postgres@127.0.0.1:5408/inventario_oaps",
)
app.config["SQLALCHEMY_DATABASE_URI"] = DATABASE_URI

# Initialize SQLAlchemy
db = SQLAlchemy(app)

# ---------------------------------------------------------
# DATABASE MODELS
# ---------------------------------------------------------

class CatalogoBase(db.Model):
    __tablename__ = 'catalogo_base'
    id = db.Column(db.Integer, primary_key=True)
    nombre_item = db.Column(db.String(150), unique=True, nullable=False)
    tipo_item = db.Column(db.String(50), nullable=False)  # 'Medicina' o 'Insumo Médico'
    categoria = db.Column(db.String(100), nullable=False)

class Inventario(db.Model):
    __tablename__ = 'inventario'
    id = db.Column(db.Integer, primary_key=True)
    catalogo_id = db.Column(db.Integer, db.ForeignKey('catalogo_base.id'), nullable=False)
    fecha_entrada = db.Column(db.Date, nullable=False)
    stock_disponible = db.Column(db.Integer, default=0, nullable=False)

    # Relationships
    catalogo = db.relationship('CatalogoBase', backref=db.backref('lotes_inventario', lazy=True))

class Solicitud(db.Model):
    __tablename__ = 'solicitud'
    id = db.Column(db.Integer, primary_key=True)
    origen_ingreso = db.Column(db.String(50), nullable=False)  # 'Compra' o 'Donacion'
    fecha_salida = db.Column(db.Date, nullable=False)
    inventario_id = db.Column(db.Integer, db.ForeignKey('inventario.id'), nullable=False)
    cantidad_entregada = db.Column(db.Integer, nullable=False)
    nombre_beneficiario = db.Column(db.String(150), nullable=True)
    cedula_rif = db.Column(db.String(50), nullable=True)
    domicilio = db.Column(db.String(255), nullable=True)
    estado = db.Column(db.String(100), nullable=True)
    ruta_acta_donacion = db.Column(db.String(255), nullable=True)

    # Relationships
    inventario = db.relationship('Inventario', backref=db.backref('solicitudes', lazy=True))

# ---------------------------------------------------------
# SEEDING FUNCTION
# ---------------------------------------------------------

def seed_database():
    """
    Parses LISTADO DE MEDICAMENTOS.docx, extracts categories and items,
    determines the type ('Medicina' or 'Insumo Médico'), and seeds the CatalogoBase table.
    """
    if CatalogoBase.query.first() is not None:
        print("Database already contains catalog records. Skipping seeding.")
        return

    docx_path = os.path.join(app.root_path, "LISTADO DE MEDICAMENTOS.docx")
    if not os.path.exists(docx_path):
        print(f"Error: {docx_path} not found. Cannot seed database.")
        return

    print("Parsing LISTADO DE MEDICAMENTOS.docx for seeding...")
    try:
        doc = docx.Document(docx_path)
        
        category_pattern = re.compile(r"^(\d+)\.\s+(.*)$")
        current_category = None
        current_tipo = "Medicina"
        seen_15 = False
        
        items_to_insert = []
        seen_names = set()

        for p in doc.paragraphs:
            text = p.text.strip()
            if not text:
                continue

            match = category_pattern.match(text)
            if match:
                cat_num = int(match.group(1))
                cat_name = match.group(2).strip()
                
                # Check for category number reset to determine if we transitioned to supplies
                if cat_num == 15:
                    seen_15 = True
                elif seen_15 and cat_num == 1:
                    current_tipo = "Insumo Médico"
                
                current_category = f"{cat_num}. {cat_name}"
            elif current_category:
                # Truncate to 150 characters to comply with String(150) DB schema constraint
                nombre_clean = text[:150]
                
                # Avoid inserting exact duplicate names in the catalog
                if nombre_clean not in seen_names:
                    seen_names.add(nombre_clean)
                    item = CatalogoBase(
                        nombre_item=nombre_clean,
                        tipo_item=current_tipo,
                        categoria=current_category[:100]  # Respect category column length
                    )
                    items_to_insert.append(item)

        if items_to_insert:
            db.session.bulk_save_objects(items_to_insert)
            db.session.commit()
            print(f"Seeded database successfully with {len(items_to_insert)} catalog items!")
        else:
            print("No items were extracted from the document.")

    except Exception as e:
        db.session.rollback()
        print(f"Error during seeding: {e}")


# ---------------------------------------------------------
# DUMP SEEDING (keeps the database in sync on fresh deploys)
# ---------------------------------------------------------

DUMP_FILENAME = "inventario_oaps_20261201_103251.sql"


def _maintenance_engine():
    """
    Engine pointing at the built-in 'postgres' maintenance database, which
    exists on every server, reusing the credentials from DATABASE_URI.
    """
    admin_url = make_url(DATABASE_URI).set(database="postgres")
    return create_engine(admin_url, isolation_level="AUTOCOMMIT")


def wait_for_database(retries=30, delay_seconds=2):
    """
    Blocks until the PostgreSQL server accepts connections. The check runs
    against the maintenance database so it also passes when the application
    database has not been created yet (pre-existing Docker volumes ignore
    POSTGRES_DB). Avoids the classic race where the web container starts
    before the db container has finished its own initialization.
    """
    engine = _maintenance_engine()
    last_error = None
    try:
        for attempt in range(1, retries + 1):
            try:
                with engine.connect() as connection:
                    connection.execute(text("SELECT 1"))
                print("Database server is reachable.")
                return
            except Exception as exc:
                last_error = exc
                print(f"Waiting for database ({attempt}/{retries})...")
                time.sleep(delay_seconds)
    finally:
        engine.dispose()
    raise RuntimeError(f"Database unavailable after {retries} attempts: {last_error}")


def ensure_database_exists():
    """
    Creates the application database when it is missing so a plain
    'docker compose up' works both on fresh volumes (POSTGRES_DB creates it)
    and on pre-existing volumes initialized under a different name.
    """
    target_name = make_url(DATABASE_URI).database
    if not target_name:
        return
    if not re.fullmatch(r"[A-Za-z0-9_]+", target_name):
        raise RuntimeError(f"Unsafe database name in DATABASE_URL: {target_name!r}")

    engine = _maintenance_engine()
    try:
        with engine.connect() as connection:
            exists = connection.execute(
                text("SELECT 1 FROM pg_database WHERE datname = :name"),
                {"name": target_name},
            ).scalar()
            if exists:
                print(f"Database '{target_name}' is present.")
            else:
                connection.execute(text(f'CREATE DATABASE "{target_name}"'))
                print(f"Created missing database '{target_name}'.")
    finally:
        engine.dispose()


def _decode_copy_value(raw):
    """Decodes one field from a pg_dump COPY text block ('\\N' means NULL)."""
    if raw == "\\N":
        return None
    decoded = []
    index = 0
    while index < len(raw):
        if raw[index] == "\\" and index + 1 < len(raw):
            mapped = {"n": "\n", "t": "\t", "r": "\r", "\\": "\\"}.get(raw[index + 1])
            if mapped is not None:
                decoded.append(mapped)
                index += 2
                continue
        decoded.append(raw[index])
        index += 1
    return "".join(decoded)


def seed_from_dump():
    """
    Imports the bundled PostgreSQL dump (DUMP_FILENAME) into an empty database.
    The schema is already created by db.create_all(); this routine only parses
    the COPY blocks of the dump, inserts their rows and advances the id
    sequences. It runs on every start and is idempotent: if the catalog already
    has data it does nothing, so restarting or redeploying never duplicates
    or overwrites production data.
    """
    if CatalogoBase.query.first() is not None:
        print("Database already contains catalog records. Skipping dump import.")
        return

    dump_path = os.path.join(app.root_path, DUMP_FILENAME)
    if not os.path.exists(dump_path):
        raise RuntimeError(
            f"Seed dump not found at '{dump_path}'. "
            "The image was built without the database file; deploy cannot sync."
        )

    print(f"Empty database detected. Importing data from {DUMP_FILENAME} ...")
    copy_pattern = re.compile(r"^COPY public\.(\w+) \(([^)]+)\) FROM stdin;$")

    try:
        with open(dump_path, "r", encoding="utf-8") as dump_file:
            lines = dump_file.readlines()

        imported = {}
        index = 0
        while index < len(lines):
            match = copy_pattern.match(lines[index].rstrip("\r\n"))
            if not match:
                index += 1
                continue

            table_name = match.group(1)
            columns = [column.strip() for column in match.group(2).split(",")]
            index += 1

            # Collect the tab-separated rows until the "\." terminator.
            data_rows = []
            while index < len(lines) and lines[index].rstrip("\r\n") != "\\.":
                data_rows.append(lines[index].rstrip("\r\n"))
                index += 1
            index += 1  # skip the "\." line

            if not data_rows:
                continue

            placeholders = ", ".join(f":{column}" for column in columns)
            insert_statement = text(
                f'INSERT INTO public.{table_name} '
                f'({", ".join(columns)}) VALUES ({placeholders})'
            )

            for data_row in data_rows:
                values = data_row.split("\t")
                if len(values) != len(columns):
                    continue
                parameters = {
                    column: _decode_copy_value(value)
                    for column, value in zip(columns, values)
                }
                db.session.execute(insert_statement, parameters)

            imported[table_name] = len(data_rows)

        if not imported:
            raise RuntimeError(f"No COPY data blocks found in dump '{DUMP_FILENAME}'.")

        # Restart the sequences so future inserts do not collide with the
        # explicit ids coming from the dump.
        for table_name in imported:
            db.session.execute(text(
                f"SELECT setval("
                f"pg_get_serial_sequence('public.{table_name}', 'id'), "
                f"COALESCE((SELECT MAX(id) FROM public.{table_name}), 1))"
            ))

        db.session.commit()
        print(f"Database imported successfully from dump: {imported}")
    except Exception as exc:
        db.session.rollback()
        print(f"ERROR importing dump into database: {exc}")
        raise


# ---------------------------------------------------------
# FLASK HTTP ROUTES
# ---------------------------------------------------------

@app.route("/")
def dashboard():
    """
    Displays the dashboard containing:
    1. Current stock in Inventory (including items with stock = 0 to show tracking)
    2. History of dispatches (Solicitudes)
    Supports search filtering by text (item name), dates, origin, type, and category.
    """
    # Get filter parameters from query parameters
    search_query = request.args.get("search", "").strip()
    start_date_str = request.args.get("fecha_inicio", "").strip()
    end_date_str = request.args.get("fecha_fin", "").strip()
    item_type = request.args.get("tipo", "").strip()
    origin = request.args.get("origen", "").strip()
    
    # 1. Base Query for Inventory Stock Table
    inv_query = db.session.query(Inventario).join(CatalogoBase)
    
    if search_query:
        inv_query = inv_query.filter(CatalogoBase.nombre_item.ilike(f"%{search_query}%"))
    if item_type:
        inv_query = inv_query.filter(CatalogoBase.tipo_item == item_type)
        
    inventario_records = inv_query.order_by(CatalogoBase.nombre_item).all()

    # 2. Base Query for Dispatches (Solicitud) Table
    sol_query = db.session.query(Solicitud).join(Inventario).join(CatalogoBase)
    
    if search_query:
        sol_query = sol_query.filter(CatalogoBase.nombre_item.ilike(f"%{search_query}%"))
    if item_type:
        sol_query = sol_query.filter(CatalogoBase.tipo_item == item_type)
    if origin:
        sol_query = sol_query.filter(Solicitud.origen_ingreso == origin)
        
    if start_date_str:
        try:
            start_date = datetime.strptime(start_date_str, "%Y-%m-%d").date()
            sol_query = sol_query.filter(Solicitud.fecha_salida >= start_date)
        except ValueError:
            pass
            
    if end_date_str:
        try:
            end_date = datetime.strptime(end_date_str, "%Y-%m-%d").date()
            sol_query = sol_query.filter(Solicitud.fecha_salida <= end_date)
        except ValueError:
            pass
            
    solicitud_records = sol_query.order_by(Solicitud.fecha_salida.desc(), Solicitud.id.desc()).all()

    return render_template(
        "dashboard.html",
        inventario=inventario_records,
        solicitudes=solicitud_records,
        search=search_query,
        fecha_inicio=start_date_str,
        fecha_fin=end_date_str,
        tipo=item_type,
        origen=origin
    )


# ---------------------------------------------------------
# PDF REPORT (ENTRADAS, SALIDAS Y ESTADISTICAS)
# ---------------------------------------------------------

def _parse_report_date(value):
    """Parses a YYYY-MM-DD query string into a date object; returns None if empty/invalid."""
    try:
        return datetime.strptime(value, "%Y-%m-%d").date()
    except (ValueError, TypeError):
        return None


@app.route("/reporte/pdf")
def reporte_pdf():
    """
    Generates a downloadable PDF report containing:
    1. Entry details (Inventario) with derived units received per lot.
    2. Exit details (Solicitudes) with type and origin.
    3. Summary statistics: stock, units in/out, dispatches by origin and by item type,
       plus a bar chart of the top items by units dispatched.
    Honors the same filters as the dashboard (search, tipo, origen, fecha_inicio, fecha_fin).
    """
    search_query = request.args.get("search", "").strip()
    start_date = _parse_report_date(request.args.get("fecha_inicio", "").strip())
    end_date = _parse_report_date(request.args.get("fecha_fin", "").strip())
    item_type = request.args.get("tipo", "").strip()
    origin = request.args.get("origen", "").strip()

    # ---- Entries (Inventario) ----
    inv_query = db.session.query(Inventario).join(CatalogoBase)
    if search_query:
        inv_query = inv_query.filter(CatalogoBase.nombre_item.ilike(f"%{search_query}%"))
    if item_type:
        inv_query = inv_query.filter(CatalogoBase.tipo_item == item_type)
    if start_date:
        inv_query = inv_query.filter(Inventario.fecha_entrada >= start_date)
    if end_date:
        inv_query = inv_query.filter(Inventario.fecha_entrada <= end_date)
    inventario = inv_query.order_by(CatalogoBase.nombre_item).all()

    # ---- Exits (Solicitudes) ----
    sol_query = db.session.query(Solicitud).join(Inventario).join(CatalogoBase)
    if search_query:
        sol_query = sol_query.filter(CatalogoBase.nombre_item.ilike(f"%{search_query}%"))
    if item_type:
        sol_query = sol_query.filter(CatalogoBase.tipo_item == item_type)
    if origin:
        sol_query = sol_query.filter(Solicitud.origen_ingreso == origin)
    if start_date:
        sol_query = sol_query.filter(Solicitud.fecha_salida >= start_date)
    if end_date:
        sol_query = sol_query.filter(Solicitud.fecha_salida <= end_date)
    solicitudes = sol_query.order_by(Solicitud.fecha_salida.desc(), Solicitud.id.desc()).all()

    # ---- Historical dispatched units per inventory lot (all time, for units-in derivation) ----
    dispatched = dict(
        db.session.query(Solicitud.inventario_id, func.sum(Solicitud.cantidad_entregada))
        .group_by(Solicitud.inventario_id)
        .all()
    )

    # ---- Statistics ----
    total_items = len(inventario)
    stock_total = sum(item.stock_disponible for item in inventario)
    units_in_total = sum(
        item.stock_disponible + dispatched.get(item.id, 0) for item in inventario
    )
    units_out_total = sum(sol.cantidad_entregada for sol in solicitudes)
    dispatch_count = len(solicitudes)
    dispatch_donaciones = [s for s in solicitudes if s.origen_ingreso == "Donacion"]
    dispatch_compras = [s for s in solicitudes if s.origen_ingreso == "Compra"]

    stats_by_type = {}
    for item in inventario:
        entry = stats_by_type.setdefault(
            item.catalogo.tipo_item,
            {"items": 0, "stock": 0, "units_in": 0},
        )
        entry["items"] += 1
        entry["stock"] += item.stock_disponible
        entry["units_in"] += item.stock_disponible + dispatched.get(item.id, 0)
    for sol in solicitudes:
        entry = stats_by_type.setdefault(
            sol.inventario.catalogo.tipo_item,
            {"items": 0, "stock": 0, "units_in": 0},
        )
        entry.setdefault("units_out", 0)
        entry["units_out"] += sol.cantidad_entregada
    for entry in stats_by_type.values():
        entry.setdefault("units_out", 0)

    # Top 8 items by units dispatched (for the bar chart)
    top_items = {}
    for sol in solicitudes:
        name = sol.inventario.catalogo.nombre_item
        top_items[name] = top_items.get(name, 0) + sol.cantidad_entregada
    top_items = sorted(top_items.items(), key=lambda kv: kv[1], reverse=True)[:8]

    # ---- Build PDF ----
    buf = BytesIO()
    doc = SimpleDocTemplate(
        buf,
        pagesize=letter,
        leftMargin=1.5 * cm,
        rightMargin=1.5 * cm,
        topMargin=1.5 * cm,
        bottomMargin=1.5 * cm,
        title="Reporte de Inventario FONPESCA",
    )

    styles = getSampleStyleSheet()
    style_title = ParagraphStyle(
        "ReportTitle", parent=styles["Title"],
        fontName="Helvetica-Bold", fontSize=16, textColor=colors.HexColor("#1e3a8a"),
        alignment=TA_CENTER, spaceAfter=4,
    )
    style_subtitle = ParagraphStyle(
        "ReportSubtitle", parent=styles["Normal"],
        fontName="Helvetica", fontSize=9, textColor=colors.HexColor("#64748b"),
        alignment=TA_CENTER, spaceAfter=12,
    )
    style_section = ParagraphStyle(
        "ReportSection", parent=styles["Heading2"],
        fontName="Helvetica-Bold", fontSize=12, textColor=colors.HexColor("#1e3a8a"),
        spaceBefore=14, spaceAfter=6, alignment=TA_LEFT,
    )
    style_cell = ParagraphStyle(
        "ReportCell", parent=styles["Normal"],
        fontName="Helvetica", fontSize=7.5, leading=9,
    )
    style_cell_bold = ParagraphStyle(
        "ReportCellBold", parent=style_cell, fontName="Helvetica-Bold",
    )

    header_bg = colors.HexColor("#1e3a8a")
    row_alt = colors.HexColor("#f1f5f9")

    def make_table(headers, rows, col_widths=None):
        """Builds a styled table with a navy header and alternating row colors."""
        data = [[Paragraph(h, style_cell_bold) for h in headers]]
        for row in rows:
            data.append([Paragraph(str(cell), style_cell) for cell in row])
        table = Table(data, colWidths=col_widths, repeatRows=1)
        table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, 0), header_bg),
            ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
            ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
            ("FONTSIZE", (0, 0), (-1, -1), 7.5),
            ("ALIGN", (0, 0), (-1, 0), "CENTER"),
            ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
            ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#cbd5e1")),
            ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, row_alt]),
            ("TOPPADDING", (0, 0), (-1, -1), 4),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
            ("LEFTPADDING", (0, 0), (-1, -1), 5),
            ("RIGHTPADDING", (0, 0), (-1, -1), 5),
        ]))
        return table

    def fmt(value):
        return f"{value:,}".replace(",", ".")

    story = []

    # ---- Header ----
    story.append(Paragraph("Reporte de Inventario: Entradas, Salidas y Estadísticas", style_title))
    filter_bits = []
    if search_query:
        filter_bits.append(f"Ítem: {search_query}")
    if item_type:
        filter_bits.append(f"Tipo: {item_type}")
    if origin:
        filter_bits.append(f"Origen: {origin}")
    if start_date:
        filter_bits.append(f"Desde: {start_date.strftime('%d/%m/%Y')}")
    if end_date:
        filter_bits.append(f"Hasta: {end_date.strftime('%d/%m/%Y')}")
    filters_text = " | ".join(filter_bits) if filter_bits else "Sin filtros (todo el período)"
    story.append(Paragraph(
        f"FONPESCA — Control de Inventario<br/>"
        f"Generado el {datetime.now().strftime('%d/%m/%Y %H:%M')} — Filtros: {filters_text}",
        style_subtitle,
    ))

    # ---- Section 1: General statistics ----
    story.append(Paragraph("1. Estadísticas Generales", style_section))
    stats_rows = [
        ["Ítems con movimiento en el período", fmt(total_items)],
        ["Stock disponible actual (unidades)", fmt(stock_total)],
        ["Unidades totales recibidas (entradas)", fmt(units_in_total)],
        ["Unidades totales despachadas (salidas)", fmt(units_out_total)],
        ["Despachos registrados", fmt(dispatch_count)],
        ["Despachos por Donación", f"{len(dispatch_donaciones)} ({fmt(sum(s.cantidad_entregada for s in dispatch_donaciones))} und.)"],
        ["Despachos por Compra", f"{len(dispatch_compras)} ({fmt(sum(s.cantidad_entregada for s in dispatch_compras))} und.)"],
    ]
    story.append(make_table(["Concepto", "Valor"], stats_rows, col_widths=[11 * cm, 6 * cm]))

    # ---- Section 2: Statistics by item type ----
    story.append(Paragraph("2. Estadísticas por Tipo de Ítem", style_section))
    type_rows = []
    for type_name in sorted(stats_by_type):
        entry = stats_by_type[type_name]
        type_rows.append([
            type_name,
            fmt(entry["items"]),
            fmt(entry["stock"]),
            fmt(entry["units_in"]),
            fmt(entry["units_out"]),
        ])
    if type_rows:
        story.append(make_table(
            ["Tipo", "Ítems", "Stock Actual", "Unidades Entradas", "Unidades Salidas"],
            type_rows,
            col_widths=[4 * cm, 2.2 * cm, 3.6 * cm, 3.6 * cm, 3.6 * cm],
        ))
    else:
        story.append(Paragraph("Sin datos para el período seleccionado.", style_cell))

    # ---- Section 3: Bar chart (top items by units dispatched) ----
    story.append(Paragraph("3. Top Ítems por Unidades Despachadas", style_section))
    if top_items:
        drawing = Drawing(480, 190)
        chart = VerticalBarChart()
        chart.x = 45
        chart.y = 30
        chart.height = 130
        chart.width = 420
        chart.data = [[value for _, value in top_items]]
        chart.categoryAxis.categoryNames = [
            (name if len(name) <= 18 else name[:17] + "…") for name, _ in top_items
        ]
        chart.categoryAxis.labels.angle = 30
        chart.categoryAxis.labels.dx = -8
        chart.categoryAxis.labels.dy = -6
        chart.categoryAxis.labels.fontSize = 6.5
        chart.valueAxis.valueMin = 0
        chart.valueAxis.labels.fontSize = 7
        chart.bars[0].fillColor = colors.HexColor("#2563eb")
        chart.bars[0].strokeColor = None
        chart.barSpacing = 2
        drawing.add(chart)
        drawing.add(String(240, 178, "Unidades despachadas", fontName="Helvetica-Bold",
                           fontSize=8, fillColor=colors.HexColor("#0f172a"), textAnchor="middle"))
        story.append(drawing)
    else:
        story.append(Paragraph("Sin despachos registrados en el período seleccionado.", style_cell))

    # ---- Section 4: Entry details ----
    story.append(Paragraph("4. Detalle de Entradas", style_section))
    if inventario:
        entry_rows = []
        for item in inventario:
            entry_rows.append([
                item.catalogo.nombre_item,
                item.catalogo.tipo_item,
                item.catalogo.categoria,
                item.fecha_entrada.strftime("%d/%m/%Y"),
                fmt(item.stock_disponible + dispatched.get(item.id, 0)),
                fmt(item.stock_disponible),
            ])
        story.append(make_table(
            ["Ítem", "Tipo", "Categoría", "Última Entrada", "Unidades Entradas", "Stock Actual"],
            entry_rows,
            col_widths=[4.6 * cm, 2.3 * cm, 3.6 * cm, 2.4 * cm, 2.4 * cm, 2.2 * cm],
        ))
    else:
        story.append(Paragraph("No hay entradas registradas con los filtros aplicados.", style_cell))

    # ---- Section 5: Exit details ----
    story.append(Paragraph("5. Detalle de Salidas", style_section))
    if solicitudes:
        exit_rows = []
        for sol in solicitudes:
            exit_rows.append([
                sol.fecha_salida.strftime("%d/%m/%Y"),
                sol.inventario.catalogo.nombre_item,
                sol.inventario.catalogo.tipo_item,
                fmt(sol.cantidad_entregada),
                sol.origen_ingreso,
                sol.nombre_beneficiario or "-",
                sol.cedula_rif or "-",
            ])
        story.append(make_table(
            ["Fecha", "Ítem", "Tipo", "Cant.", "Origen", "Beneficiario", "Cédula/RIF"],
            exit_rows,
            col_widths=[2.1 * cm, 4.4 * cm, 2.3 * cm, 1.5 * cm, 2 * cm, 3.1 * cm, 2.1 * cm],
        ))
    else:
        story.append(Paragraph("No hay salidas registradas con los filtros aplicados.", style_cell))

    doc.build(story)
    buf.seek(0)

    filename = f"reporte_inventario_{datetime.now().strftime('%Y%m%d_%H%M%S')}.pdf"
    return send_file(
        buf,
        mimetype="application/pdf",
        as_attachment=True,
        download_name=filename,
    )


@app.route("/ingresos", methods=["GET", "POST"])
def nuevo_ingreso():
    """
    Renders and processes the new stock receipt form.
    Utilizes Select2 AJAX autocomplete from CatalogoBase.
    If the item is already present in Inventory, it increments its stock_disponible.
    Otherwise, it creates a new record in Inventory.
    """
    if request.method == "POST":
        catalogo_id = request.form.get("catalogo_id")
        cantidad_str = request.form.get("cantidad")
        fecha_entrada_str = request.form.get("fecha_entrada")
        
        # Validation
        if not catalogo_id or not cantidad_str or not fecha_entrada_str:
            flash("Todos los campos marcados con asterisco (*) son obligatorios.", "danger")
            return redirect(url_for("nuevo_ingreso"))
            
        try:
            cantidad = int(cantidad_str)
            if cantidad <= 0:
                flash("La cantidad ingresada debe ser un número entero mayor que cero.", "danger")
                return redirect(url_for("nuevo_ingreso"))
        except ValueError:
            flash("Cantidad no válida.", "danger")
            return redirect(url_for("nuevo_ingreso"))
            
        try:
            fecha_entrada = datetime.strptime(fecha_entrada_str, "%Y-%m-%d").date()
        except ValueError:
            flash("Formato de fecha de entrada no válido.", "danger")
            return redirect(url_for("nuevo_ingreso"))

        # Check if item catalogue exists
        item_cat = db.session.get(CatalogoBase, int(catalogo_id))
        if not item_cat:
            flash("El ítem seleccionado no existe en el catálogo base.", "danger")
            return redirect(url_for("nuevo_ingreso"))

        # Process logic
        existing_inv = Inventario.query.filter_by(catalogo_id=item_cat.id).first()
        if existing_inv:
            existing_inv.stock_disponible += cantidad
            # Update the date to the latest entry
            existing_inv.fecha_entrada = fecha_entrada
            flash(f"Entrada registrada: Se añadieron {cantidad} unidades a '{item_cat.nombre_item}'.", "success")
        else:
            new_inv = Inventario(
                catalogo_id=item_cat.id,
                fecha_entrada=fecha_entrada,
                stock_disponible=cantidad
            )
            db.session.add(new_inv)
            flash(f"Entrada registrada: Se creó el inventario para '{item_cat.nombre_item}' con {cantidad} unidades.", "success")
            
        try:
            db.session.commit()
            return redirect(url_for("dashboard"))
        except Exception as e:
            db.session.rollback()
            flash(f"Error en base de datos al registrar ingreso: {e}", "danger")
            return redirect(url_for("nuevo_ingreso"))

    # GET Method: Render form with default date
    today_str = datetime.today().strftime("%Y-%m-%d")
    return render_template("ingreso.html", today=today_str)


@app.route("/egresos", methods=["GET", "POST"])
def nuevo_egreso():
    """
    Renders and processes the stock dispatch/output form.
    Supports two modes of dispatch based on the POST form_type:
    1. 'individual': Dispatches a single medicine/supply and generates a single acta if it is a donation.
    2. 'multiple': Dispatches a batch list of medicines/supplies in a single transaction and generates a single combined acta.
    """
    if request.method == "POST":
        form_type = request.form.get("form_type", "individual")
        
        # -----------------------------------------------------------------
        # MODE 1: MULTIPLE DISPATCHES
        # -----------------------------------------------------------------
        if form_type == "multiple":
            origen_ingreso = request.form.get("origen_ingreso")
            fecha_salida_str = request.form.get("fecha_salida")
            inventario_ids = request.form.getlist("inventario_id[]")
            cantidades_str = request.form.getlist("cantidad_entregada[]")
            
            # Beneficiary details (mandatory for Donacion, optional for Compra)
            nombre_beneficiario = request.form.get("nombre_beneficiario", "").strip()
            cedula_rif = request.form.get("cedula_rif", "").strip()
            domicilio = request.form.get("domicilio", "").strip()
            estado = request.form.get("estado", "").strip()
            
            if not origen_ingreso or not fecha_salida_str or not inventario_ids or not cantidades_str:
                flash("Todos los campos marcados con asterisco (*) son obligatorios.", "danger")
                return redirect(url_for("nuevo_egreso"))
                
            if len(inventario_ids) != len(cantidades_str):
                flash("Error: Inconsistencia en la lista de medicamentos seleccionados.", "danger")
                return redirect(url_for("nuevo_egreso"))
                
            try:
                fecha_salida = datetime.strptime(fecha_salida_str, "%Y-%m-%d").date()
            except ValueError:
                flash("Formato de fecha de salida no válido.", "danger")
                return redirect(url_for("nuevo_egreso"))
                
            if not nombre_beneficiario or not cedula_rif or not domicilio or not estado:
                flash("Todos los datos del beneficiario son obligatorios para registrar el despacho.", "danger")
                return redirect(url_for("nuevo_egreso"))

            # Step 1: Validate stock for all items atomically
            items_to_dispatch = []
            for i in range(len(inventario_ids)):
                inv_id_str = inventario_ids[i]
                qty_str = cantidades_str[i]
                
                if not inv_id_str or not qty_str:
                    flash("Debe seleccionar un medicamento y su cantidad para cada fila.", "danger")
                    return redirect(url_for("nuevo_egreso"))
                    
                try:
                    qty = int(qty_str)
                    if qty <= 0:
                        flash("Las cantidades deben ser números enteros mayores que cero.", "danger")
                        return redirect(url_for("nuevo_egreso"))
                except ValueError:
                    flash("Las cantidades ingresadas no son válidas.", "danger")
                    return redirect(url_for("nuevo_egreso"))
                    
                inv_item = db.session.get(Inventario, int(inv_id_str))
                if not inv_item:
                    flash("Uno de los medicamentos seleccionados no existe en el inventario.", "danger")
                    return redirect(url_for("nuevo_egreso"))
                    
                if inv_item.stock_disponible < qty:
                    flash(f"Error: La cantidad solicitada ({qty}) supera el stock disponible ({inv_item.stock_disponible}) para '{inv_item.catalogo.nombre_item}'.", "danger")
                    return redirect(url_for("nuevo_egreso"))
                    
                items_to_dispatch.append((inv_item, qty))

            if not items_to_dispatch:
                flash("Debe agregar al menos un medicamento a la lista de egreso.", "danger")
                return redirect(url_for("nuevo_egreso"))

            # Step 2: Create Solicitud records and subtract stock
            solicitudes_created = []
            for inv_item, qty in items_to_dispatch:
                inv_item.stock_disponible -= qty
                sol = Solicitud(
                    origen_ingreso=origen_ingreso,
                    fecha_salida=fecha_salida,
                    inventario_id=inv_item.id,
                    cantidad_entregada=qty,
                    nombre_beneficiario=nombre_beneficiario if nombre_beneficiario else None,
                    cedula_rif=cedula_rif if cedula_rif else None,
                    domicilio=domicilio if domicilio else None,
                    estado=estado if estado else None
                )
                solicitudes_created.append(sol)
                db.session.add(sol)
                
            try:
                # Flush to generate database IDs
                db.session.flush()
                
                # Document generation for multiple donation
                if origen_ingreso == "Donacion" and solicitudes_created:
                    docx_template_path = convert_legacy_doc()
                    if not docx_template_path or not os.path.exists(docx_template_path):
                        flash("No se pudo iniciar el proceso de conversión de actas. Verifique la plantilla.", "warning")
                    else:
                        try:
                            doc = DocxTemplate(docx_template_path)
                            
                            # Prepare multi-line description of items
                            details = [f"- {inv.catalogo.nombre_item} (Cantidad: {q})" for inv, q in items_to_dispatch]
                            descripcion_medicamento = "\n".join(details)
                            total_qty = sum(q for _, q in items_to_dispatch)
                            
                            context = {
                                "nombre_beneficiario": nombre_beneficiario,
                                "cedula_rif": cedula_rif,
                                "domicilio": domicilio,
                                "estado": estado,
                                "descripcion_medicamento": descripcion_medicamento,
                                "cantidad": total_qty
                            }
                            
                            doc.render(context)
                            
                            actas_dir = os.path.join(app.root_path, "static", "actas")
                            os.makedirs(actas_dir, exist_ok=True)
                            
                            first_id = solicitudes_created[0].id
                            filename = f"acta_donacion_multiple_{first_id}.docx"
                            dest_path = os.path.join(actas_dir, filename)
                            doc.save(dest_path)
                            
                            # Update all solicitudes in the group with the path to the same combined certificate
                            for sol in solicitudes_created:
                                sol.ruta_acta_donacion = f"static/actas/{filename}"
                                
                        except Exception as doc_error:
                            flash(f"Error generando el acta de donación múltiple: {doc_error}", "warning")
                            
                db.session.commit()
                flash(f"Despacho múltiple registrado: Se entregaron {len(items_to_dispatch)} tipos de medicamentos con éxito.", "success")
                return redirect(url_for("dashboard"))
                
            except Exception as e:
                db.session.rollback()
                flash(f"Error en base de datos al registrar egreso múltiple: {e}", "danger")
                return redirect(url_for("nuevo_egreso"))

        # -----------------------------------------------------------------
        # MODE 2: INDIVIDUAL DISPATCH
        # -----------------------------------------------------------------
        else:
            origen_ingreso = request.form.get("origen_ingreso")
            inventario_id = request.form.get("inventario_id")
            cantidad_entregada_str = request.form.get("cantidad_entregada")
            fecha_salida_str = request.form.get("fecha_salida")
            
            # Beneficiary details (mandatory for Donacion, optional for Compra)
            nombre_beneficiario = request.form.get("nombre_beneficiario", "").strip()
            cedula_rif = request.form.get("cedula_rif", "").strip()
            domicilio = request.form.get("domicilio", "").strip()
            estado = request.form.get("estado", "").strip()

            # Validation
            if not origen_ingreso or not inventario_id or not cantidad_entregada_str or not fecha_salida_str:
                flash("Todos los campos marcados con asterisco (*) son obligatorios.", "danger")
                return redirect(url_for("nuevo_egreso"))

            if origen_ingreso not in ["Compra", "Donacion"]:
                flash("Origen de ingreso no válido.", "danger")
                return redirect(url_for("nuevo_egreso"))

            try:
                cantidad_entregada = int(cantidad_entregada_str)
                if cantidad_entregada <= 0:
                    flash("La cantidad a despachar debe ser un número entero mayor que cero.", "danger")
                    return redirect(url_for("nuevo_egreso"))
            except ValueError:
                flash("Cantidad a entregar no válida.", "danger")
                return redirect(url_for("nuevo_egreso"))

            try:
                fecha_salida = datetime.strptime(fecha_salida_str, "%Y-%m-%d").date()
            except ValueError:
                flash("Formato de fecha de salida no válido.", "danger")
                return redirect(url_for("nuevo_egreso"))

            # Retrieve inventory item
            inv_item = db.session.get(Inventario, int(inventario_id))
            if not inv_item:
                flash("El inventario seleccionado no existe.", "danger")
                return redirect(url_for("nuevo_egreso"))

            # Validate stock
            if inv_item.stock_disponible < cantidad_entregada:
                flash(f"Error: La cantidad solicitada ({cantidad_entregada}) supera el stock disponible ({inv_item.stock_disponible}) para '{inv_item.catalogo.nombre_item}'.", "danger")
                return redirect(url_for("nuevo_egreso"))

            # Additional validation for Beneficiary
            if not nombre_beneficiario or not cedula_rif or not domicilio or not estado:
                flash("Todos los datos del beneficiario son obligatorios para registrar el despacho.", "danger")
                return redirect(url_for("nuevo_egreso"))

            # Process logic
            inv_item.stock_disponible -= cantidad_entregada

            # Create Solicitud record
            solicitud = Solicitud(
                origen_ingreso=origen_ingreso,
                fecha_salida=fecha_salida,
                inventario_id=inv_item.id,
                cantidad_entregada=cantidad_entregada,
                nombre_beneficiario=nombre_beneficiario if nombre_beneficiario else None,
                cedula_rif=cedula_rif if cedula_rif else None,
                domicilio=domicilio if domicilio else None,
                estado=estado if estado else None
            )
            
            # Save to DB first to generate an ID
            try:
                db.session.add(solicitud)
                db.session.flush()  # Generates the ID for document naming
                
                # Document generation for Donation
                if origen_ingreso == "Donacion":
                    # Ensure converted .docx template is available
                    docx_template_path = convert_legacy_doc()
                    if not docx_template_path or not os.path.exists(docx_template_path):
                        flash("No se pudo iniciar el proceso de conversión de actas. Verifique la plantilla.", "warning")
                    else:
                        try:
                            # Load template
                            doc = DocxTemplate(docx_template_path)
                            
                            # Prepare context
                            context = {
                                "nombre_beneficiario": nombre_beneficiario,
                                "cedula_rif": cedula_rif,
                                "domicilio": domicilio,
                                "estado": estado,
                                "descripcion_medicamento": inv_item.catalogo.nombre_item,
                                "cantidad": cantidad_entregada
                            }
                            
                            # Render template
                            doc.render(context)
                            
                            # Ensure static/actas exists
                            actas_dir = os.path.join(app.root_path, "static", "actas")
                            os.makedirs(actas_dir, exist_ok=True)
                            
                            # Save path
                            filename = f"acta_donacion_{solicitud.id}.docx"
                            dest_path = os.path.join(actas_dir, filename)
                            doc.save(dest_path)
                            
                            # Register in DB (relative route for web access)
                            solicitud.ruta_acta_donacion = f"static/actas/{filename}"
                            
                        except Exception as doc_error:
                            flash(f"Error generando el acta de donación: {doc_error}", "warning")
                            # Proceed with output registration anyway

                db.session.commit()
                flash(f"Despacho registrado: Se entregaron {cantidad_entregada} unidades de '{inv_item.catalogo.nombre_item}'.", "success")
                return redirect(url_for("dashboard"))
                
            except Exception as e:
                db.session.rollback()
                flash(f"Error en base de datos al registrar egreso: {e}", "danger")
                return redirect(url_for("nuevo_egreso"))

    # GET Method: Render form with default date
    today_str = datetime.today().strftime("%Y-%m-%d")
    return render_template("egreso.html", today=today_str)


# ---------------------------------------------------------
# CATALOG BASE CRUD ROUTES
# ---------------------------------------------------------

@app.route("/catalogo")
def ver_catalogo():
    """
    Renders the list of all items in CatalogoBase, allowing administrators
    to search, add, edit, and delete them.
    """
    search_query = request.args.get("search", "").strip()
    item_type = request.args.get("tipo", "").strip()
    
    query = CatalogoBase.query
    if search_query:
        query = query.filter(
            (CatalogoBase.nombre_item.ilike(f"%{search_query}%")) |
            (CatalogoBase.categoria.ilike(f"%{search_query}%"))
        )
    if item_type:
        query = query.filter(CatalogoBase.tipo_item == item_type)
        
    items = query.order_by(CatalogoBase.nombre_item).all()
    return render_template(
        "catalogo.html",
        items=items,
        search=search_query,
        tipo=item_type
    )

@app.route("/catalogo/agregar", methods=["POST"])
def agregar_catalogo():
    """
    Creates a new item in the CatalogoBase table.
    """
    nombre_item = request.form.get("nombre_item", "").strip()
    tipo_item = request.form.get("tipo_item")
    categoria = request.form.get("categoria", "").strip()
    
    if not nombre_item or not tipo_item or not categoria:
        flash("Todos los campos del catálogo son obligatorios.", "danger")
        return redirect(url_for("ver_catalogo"))
        
    # Truncate and clean to comply with DB limits
    nombre_clean = nombre_item[:150]
    
    # Check for duplicates
    existing = CatalogoBase.query.filter_by(nombre_item=nombre_clean).first()
    if existing:
        flash(f"Error: Ya existe un medicamento o insumo con el nombre '{nombre_clean}'.", "danger")
        return redirect(url_for("ver_catalogo"))
        
    try:
        new_item = CatalogoBase(
            nombre_item=nombre_clean,
            tipo_item=tipo_item,
            categoria=categoria[:100]
        )
        db.session.add(new_item)
        db.session.commit()
        flash(f"Éxito: Se agregó '{nombre_clean}' al catálogo base.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Error al agregar ítem al catálogo: {e}", "danger")
        
    return redirect(url_for("ver_catalogo"))

@app.route("/catalogo/editar/<int:item_id>", methods=["POST"])
def editar_catalogo(item_id):
    """
    Updates an existing catalog item's properties.
    """
    item = db.session.get(CatalogoBase, item_id)
    if not item:
        flash("El ítem seleccionado no existe en el catálogo.", "danger")
        return redirect(url_for("ver_catalogo"))
        
    nombre_item = request.form.get("nombre_item", "").strip()
    tipo_item = request.form.get("tipo_item")
    categoria = request.form.get("categoria", "").strip()
    
    if not nombre_item or not tipo_item or not categoria:
        flash("Todos los campos son obligatorios para guardar cambios.", "danger")
        return redirect(url_for("ver_catalogo"))
        
    nombre_clean = nombre_item[:150]
    
    # Check duplicate names excluding this item
    existing = CatalogoBase.query.filter(
        CatalogoBase.nombre_item == nombre_clean,
        CatalogoBase.id != item_id
    ).first()
    if existing:
        flash(f"Error: Ya existe otro medicamento o insumo con el nombre '{nombre_clean}'.", "danger")
        return redirect(url_for("ver_catalogo"))
        
    try:
        item.nombre_item = nombre_clean
        item.tipo_item = tipo_item
        item.categoria = categoria[:100]
        db.session.commit()
        flash(f"Éxito: Se actualizaron los datos de '{nombre_clean}'.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Error al actualizar catálogo: {e}", "danger")
        
    return redirect(url_for("ver_catalogo"))

@app.route("/catalogo/eliminar/<int:item_id>", methods=["POST"])
def eliminar_catalogo(item_id):
    """
    Safely deletes a catalog item from CatalogoBase if no inventory records depend on it.
    """
    item = db.session.get(CatalogoBase, item_id)
    if not item:
        flash("El ítem seleccionado no existe.", "danger")
        return redirect(url_for("ver_catalogo"))
        
    # Check dependencies in Inventario
    dependency = Inventario.query.filter_by(catalogo_id=item_id).first()
    if dependency:
        flash(f"Restricción de Integridad: No se puede eliminar '{item.nombre_item}' del catálogo porque tiene lotes o existencias registradas en el Inventario actual. Elimine el stock primero.", "danger")
        return redirect(url_for("ver_catalogo"))
        
    try:
        db.session.delete(item)
        db.session.commit()
        flash(f"Éxito: Se eliminó '{item.nombre_item}' del catálogo institucional.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Error al eliminar ítem del catálogo: {e}", "danger")
        
    return redirect(url_for("ver_catalogo"))



# ---------------------------------------------------------
# INVENTORY STOCK CRUD ROUTES
# ---------------------------------------------------------

@app.route("/inventario")
def ver_inventario():
    """
    Renders the list of all stock items in Inventario, allowing administrators
    to search, edit, and delete their stock.
    """
    search_query = request.args.get("search", "").strip()
    item_type = request.args.get("tipo", "").strip()
    
    query = db.session.query(Inventario).join(CatalogoBase)
    if search_query:
        query = query.filter(
            (CatalogoBase.nombre_item.ilike(f"%{search_query}%")) |
            (CatalogoBase.categoria.ilike(f"%{search_query}%"))
        )
    if item_type:
        query = query.filter(CatalogoBase.tipo_item == item_type)
        
    items = query.order_by(CatalogoBase.nombre_item).all()
    return render_template(
        "inventario.html",
        items=items,
        search=search_query,
        tipo=item_type
    )

@app.route("/inventario/editar/<int:inv_id>", methods=["POST"])
def editar_inventario(inv_id):
    """
    Updates an existing inventory item's stock_disponible and fecha_entrada.
    """
    inv = db.session.get(Inventario, inv_id)
    if not inv:
        flash("El lote de inventario seleccionado no existe.", "danger")
        return redirect(url_for("ver_inventario"))
        
    stock_str = request.form.get("stock_disponible", "").strip()
    fecha_entrada_str = request.form.get("fecha_entrada", "").strip()
    
    if not stock_str or not fecha_entrada_str:
        flash("Todos los campos son obligatorios para guardar cambios.", "danger")
        return redirect(url_for("ver_inventario"))
        
    try:
        stock_disponible = int(stock_str)
        if stock_disponible < 0:
            flash("El stock disponible no puede ser menor que cero.", "danger")
            return redirect(url_for("ver_inventario"))
    except ValueError:
        flash("Cantidad de stock no válida.", "danger")
        return redirect(url_for("ver_inventario"))
        
    try:
        fecha_entrada = datetime.strptime(fecha_entrada_str, "%Y-%m-%d").date()
    except ValueError:
        flash("Formato de fecha no válido.", "danger")
        return redirect(url_for("ver_inventario"))
        
    try:
        inv.stock_disponible = stock_disponible
        inv.fecha_entrada = fecha_entrada
        db.session.commit()
        flash(f"Éxito: Se actualizó el stock de '{inv.catalogo.nombre_item}' a {stock_disponible} unidades.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Error al actualizar lote de inventario: {e}", "danger")
        
    return redirect(url_for("ver_inventario"))

@app.route("/inventario/eliminar/<int:inv_id>", methods=["POST"])
def eliminar_inventario(inv_id):
    """
    Safely deletes an inventory record if no dispatches (Solicitudes) depend on it.
    """
    inv = db.session.get(Inventario, inv_id)
    if not inv:
        flash("El lote de inventario seleccionado no existe.", "danger")
        return redirect(url_for("ver_inventario"))
        
    # Check if there are dispatches linked to this inventory item
    dependency = Solicitud.query.filter_by(inventario_id=inv_id).first()
    if dependency:
        flash(f"Restricción de Integridad: No se puede eliminar el stock de '{inv.catalogo.nombre_item}' porque ya tiene egresos o despachos registrados. Elimine primero los despachos vinculados para liberar la integridad transaccional.", "danger")
        return redirect(url_for("ver_inventario"))
        
    try:
        item_name = inv.catalogo.nombre_item
        db.session.delete(inv)
        db.session.commit()
        flash(f"Éxito: Se eliminaron las existencias de '{item_name}' del inventario.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Error al eliminar registro de inventario: {e}", "danger")
        
    return redirect(url_for("ver_inventario"))


# ---------------------------------------------------------
# SOLICITUD / DISPATCHES CRUD ROUTES
# ---------------------------------------------------------

@app.route("/solicitudes")
def ver_solicitudes():
    """
    Renders the history of dispatches/solicitudes, optionally filtered by origin ('Donacion' or 'Compra').
    Allows searching, filtering, and clicking to edit or delete dispatches.
    """
    search_query = request.args.get("search", "").strip()
    start_date_str = request.args.get("fecha_inicio", "").strip()
    end_date_str = request.args.get("fecha_fin", "").strip()
    item_type = request.args.get("tipo", "").strip()
    origin = request.args.get("origen", "").strip()
    
    query = db.session.query(Solicitud).join(Inventario).join(CatalogoBase)
    
    if search_query:
        query = query.filter(
            (CatalogoBase.nombre_item.ilike(f"%{search_query}%")) |
            (Solicitud.nombre_beneficiario.ilike(f"%{search_query}%")) |
            (Solicitud.cedula_rif.ilike(f"%{search_query}%"))
        )
    if item_type:
        query = query.filter(CatalogoBase.tipo_item == item_type)
    if origin:
        query = query.filter(Solicitud.origen_ingreso == origin)
        
    if start_date_str:
        try:
            start_date = datetime.strptime(start_date_str, "%Y-%m-%d").date()
            query = query.filter(Solicitud.fecha_salida >= start_date)
        except ValueError:
            pass
            
    if end_date_str:
        try:
            end_date = datetime.strptime(end_date_str, "%Y-%m-%d").date()
            query = query.filter(Solicitud.fecha_salida <= end_date)
        except ValueError:
            pass
            
    solicitudes = query.order_by(Solicitud.fecha_salida.desc(), Solicitud.id.desc()).all()
    return render_template(
        "solicitudes.html",
        solicitudes=solicitudes,
        search=search_query,
        fecha_inicio=start_date_str,
        fecha_fin=end_date_str,
        tipo=item_type,
        origen=origin
    )

@app.route("/solicitudes/editar/<int:sol_id>", methods=["POST"])
def editar_solicitud(sol_id):
    """
    Updates an existing dispatch record.
    Calculates stock difference dynamically and ensures sufficient stock is available.
    If it is a Donation, it regenerates the certificate automatically.
    """
    sol = db.session.get(Solicitud, sol_id)
    if not sol:
        flash("El registro de despacho no existe.", "danger")
        return redirect(url_for("ver_solicitudes"))
        
    fecha_salida_str = request.form.get("fecha_salida", "").strip()
    cantidad_str = request.form.get("cantidad_entregada", "").strip()
    nombre_beneficiario = request.form.get("nombre_beneficiario", "").strip()
    cedula_rif = request.form.get("cedula_rif", "").strip()
    domicilio = request.form.get("domicilio", "").strip()
    estado = request.form.get("estado", "").strip()
    
    if not fecha_salida_str or not cantidad_str:
        flash("Los campos de fecha de salida y cantidad entregada son obligatorios.", "danger")
        return redirect(url_for("ver_solicitudes", origen=sol.origen_ingreso))
        
    # Beneficiary validation: mandatory for all dispatches
    if not nombre_beneficiario or not cedula_rif or not domicilio or not estado:
        flash("Todos los datos del beneficiario son obligatorios para actualizar el despacho.", "danger")
        return redirect(url_for("ver_solicitudes", origen=sol.origen_ingreso))
        
    try:
        new_qty = int(cantidad_str)
        if new_qty <= 0:
            flash("La cantidad a entregar debe ser mayor que cero.", "danger")
            return redirect(url_for("ver_solicitudes", origen=sol.origen_ingreso))
    except ValueError:
        flash("Cantidad no válida.", "danger")
        return redirect(url_for("ver_solicitudes", origen=sol.origen_ingreso))
        
    try:
        fecha_salida = datetime.strptime(fecha_salida_str, "%Y-%m-%d").date()
    except ValueError:
        flash("Fecha no válida.", "danger")
        return redirect(url_for("ver_solicitudes", origen=sol.origen_ingreso))
        
    # Stock atomic adjustment logic
    inv = sol.inventario
    old_qty = sol.cantidad_entregada
    diff = new_qty - old_qty
    
    if inv.stock_disponible - diff < 0:
        flash(f"Error de Stock: No hay suficiente inventario para aumentar la cantidad de '{inv.catalogo.nombre_item}'. Stock disponible actual: {inv.stock_disponible}, se intentaba reducir adicionalmente: {diff} unidades.", "danger")
        return redirect(url_for("ver_solicitudes", origen=sol.origen_ingreso))
        
    try:
        # Commit transaction details
        inv.stock_disponible -= diff
        sol.fecha_salida = fecha_salida
        sol.cantidad_entregada = new_qty
        sol.nombre_beneficiario = nombre_beneficiario
        sol.cedula_rif = cedula_rif
        sol.domicilio = domicilio
        sol.estado = estado
        
        # If it is part of a multiple dispatch group, let's sync all other dispatches in the same group
        if sol.ruta_acta_donacion and "acta_donacion_multiple_" in sol.ruta_acta_donacion:
            group_sols = Solicitud.query.filter_by(ruta_acta_donacion=sol.ruta_acta_donacion).all()
            for s in group_sols:
                s.nombre_beneficiario = nombre_beneficiario
                s.cedula_rif = cedula_rif
                s.domicilio = domicilio
                s.estado = estado
        
        # Regenerate Document if it is a Donation
        if sol.origen_ingreso == "Donacion" and sol.ruta_acta_donacion:
            docx_template_path = convert_legacy_doc()
            if docx_template_path and os.path.exists(docx_template_path):
                try:
                    doc = DocxTemplate(docx_template_path)
                    
                    if "acta_donacion_multiple_" in sol.ruta_acta_donacion:
                        group_sols = Solicitud.query.filter_by(ruta_acta_donacion=sol.ruta_acta_donacion).all()
                        details = [f"- {s.inventario.catalogo.nombre_item} (Cantidad: {s.cantidad_entregada})" for s in group_sols]
                        descripcion_medicamento = "\n".join(details)
                        total_qty = sum(s.cantidad_entregada for s in group_sols)
                    else:
                        descripcion_medicamento = inv.catalogo.nombre_item
                        total_qty = new_qty
                        
                    context = {
                        "nombre_beneficiario": nombre_beneficiario,
                        "cedula_rif": cedula_rif,
                        "domicilio": domicilio,
                        "estado": estado,
                        "descripcion_medicamento": descripcion_medicamento,
                        "cantidad": total_qty
                    }
                    doc.render(context)
                    
                    dest_path = os.path.join(app.root_path, sol.ruta_acta_donacion)
                    doc.save(dest_path)
                except Exception as doc_error:
                    flash(f"Error regenerando el acta de donación física: {doc_error}", "warning")
                    
        db.session.commit()
        flash(f"Éxito: Se actualizó el despacho del ítem '{inv.catalogo.nombre_item}'.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Error al actualizar el despacho en base de datos: {e}", "danger")
        
    return redirect(url_for("ver_solicitudes", origen=sol.origen_ingreso))

@app.route("/solicitudes/eliminar/<int:sol_id>", methods=["POST"])
def eliminar_solicitud(sol_id):
    """
    Deletes a dispatch record, returns the inventory quantity back to Inventario.stock_disponible,
    and removes or updates associated Donation certificates properly.
    """
    sol = db.session.get(Solicitud, sol_id)
    if not sol:
        flash("El registro de despacho no existe.", "danger")
        return redirect(url_for("ver_solicitudes"))
        
    inv = sol.inventario
    qty = sol.cantidad_entregada
    origin = sol.origen_ingreso
    ruta_acta = sol.ruta_acta_donacion
    
    try:
        # Restore stock back to inventory
        inv.stock_disponible += qty
        
        # Document management for Donation
        if origin == "Donacion" and ruta_acta:
            # Check if this is a multiple dispatch group certificate
            if "acta_donacion_multiple_" in ruta_acta:
                group_sols = Solicitud.query.filter_by(ruta_acta_donacion=ruta_acta).all()
                if len(group_sols) > 1:
                    # Remove this solicitud, commit delete, then rebuild the multi-item document
                    db.session.delete(sol)
                    db.session.flush() # Temp commit inside transaction
                    
                    remaining_sols = Solicitud.query.filter_by(ruta_acta_donacion=ruta_acta).all()
                    
                    # Rebuild document
                    docx_template_path = convert_legacy_doc()
                    if docx_template_path and os.path.exists(docx_template_path):
                        try:
                            doc = DocxTemplate(docx_template_path)
                            details = [f"- {s.inventario.catalogo.nombre_item} (Cantidad: {s.cantidad_entregada})" for s in remaining_sols]
                            descripcion_medicamento = "\n".join(details)
                            total_qty = sum(s.cantidad_entregada for s in remaining_sols)
                            
                            ref_sol = remaining_sols[0]
                            context = {
                                "nombre_beneficiario": ref_sol.nombre_beneficiario,
                                "cedula_rif": ref_sol.cedula_rif,
                                "domicilio": ref_sol.domicilio,
                                "estado": ref_sol.estado,
                                "descripcion_medicamento": descripcion_medicamento,
                                "cantidad": total_qty
                            }
                            doc.render(context)
                            
                            dest_path = os.path.join(app.root_path, ruta_acta)
                            doc.save(dest_path)
                        except Exception as doc_error:
                            flash(f"Error actualizando acta grupal tras eliminación: {doc_error}", "warning")
                else:
                    # Last item in the group, delete file completely
                    file_path = os.path.join(app.root_path, ruta_acta)
                    if os.path.exists(file_path):
                        try:
                            os.remove(file_path)
                        except Exception as file_error:
                            print(f"Error removing file {file_path}: {file_error}")
                    db.session.delete(sol)
            else:
                # Individual dispatch, delete file completely
                file_path = os.path.join(app.root_path, ruta_acta)
                if os.path.exists(file_path):
                    try:
                        os.remove(file_path)
                    except Exception as file_error:
                        print(f"Error removing file {file_path}: {file_error}")
                db.session.delete(sol)
        else:
            # Regular dispatch delete
            db.session.delete(sol)
            
        db.session.commit()
        flash(f"Éxito: Se eliminó el registro de despacho y se reintegraron {qty} unidades de '{inv.catalogo.nombre_item}' al inventario de stock.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Error al eliminar despacho: {e}", "danger")
        
    return redirect(url_for("ver_solicitudes", origen=origin))



# ---------------------------------------------------------
# AJAX AUTOCOMPLETE JSON ENDPOINTS
# ---------------------------------------------------------

@app.route("/api/catalogo")
def api_catalogo():
    """
    Search endpoint in CatalogoBase for Select2 autocomplete in Ingresos.
    Returns JSON matching query parameter 'q'.
    """
    search_term = request.args.get("q", "").strip()
    if not search_term:
        items = CatalogoBase.query.order_by(CatalogoBase.nombre_item).limit(20).all()
    else:
        items = CatalogoBase.query.filter(
            CatalogoBase.nombre_item.ilike(f"%{search_term}%")
        ).order_by(CatalogoBase.nombre_item).limit(50).all()

    results = []
    for item in items:
        results.append({
            "id": item.id,
            "text": item.nombre_item,
            "tipo_item": item.tipo_item,
            "categoria": item.categoria
        })
    return jsonify({"results": results})


@app.route("/api/inventario")
def api_inventario():
    """
    Search endpoint in active Inventario (stock_disponible > 0)
    for Select2 autocomplete in Egresos.
    Returns JSON matching query parameter 'q'.
    """
    search_term = request.args.get("q", "").strip()
    
    # Base query: join Inventario and CatalogoBase where stock > 0
    query = db.session.query(Inventario).join(CatalogoBase).filter(Inventario.stock_disponible > 0)
    
    if search_term:
        query = query.filter(CatalogoBase.nombre_item.ilike(f"%{search_term}%"))
        
    items = query.order_by(CatalogoBase.nombre_item).limit(50).all()

    results = []
    for item in items:
        results.append({
            "id": item.id,
            "text": f"{item.catalogo.nombre_item} (Stock: {item.stock_disponible})",
            "stock": item.stock_disponible
        })
    return jsonify({"results": results})


@app.route("/api/beneficiario/<string:cedula_rif>")
def api_beneficiario(cedula_rif):
    """
    Search endpoint to find the most recent beneficiary details associated with a Cédula/RIF
    to enable smart auto-completion of Name, Address, and State.
    """
    cedula_clean = cedula_rif.strip()
    if not cedula_clean:
        return jsonify({"encontrado": False})
        
    sol = Solicitud.query.filter(
        Solicitud.cedula_rif.ilike(cedula_clean)
    ).order_by(Solicitud.fecha_salida.desc(), Solicitud.id.desc()).first()
    
    if sol:
        return jsonify({
            "encontrado": True,
            "nombre_beneficiario": sol.nombre_beneficiario,
            "domicilio": sol.domicilio,
            "estado": sol.estado
        })
    return jsonify({"encontrado": False})


# ---------------------------------------------------------
# APPLICATION INITIATION
# ---------------------------------------------------------

if __name__ == "__main__":
    # Create all database tables and run seeding within an application context
    with app.app_context():
        wait_for_database()
        ensure_database_exists()
        print("Initializing database tables...")
        db.create_all()
        print("Database tables initialized.")
        seed_from_dump()
        seed_database()

    # Cambiado para permitir conexiones externas desde Docker mapeando el host
    print("Starting Flask web server on http://0.0.0.0:5005 ...")
    app.run(host="0.0.0.0", port=5005, debug=True)  # <--- MODIFICA ESTA LÍNEA
