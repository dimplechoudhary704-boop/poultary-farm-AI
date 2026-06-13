import os
from datetime import datetime, timedelta
from io import BytesIO

import bcrypt
import jwt
from flask import Flask, jsonify, request, send_file
from flask_cors import CORS
from sqlalchemy.exc import IntegrityError

from database import init_db
from crud import (
    create_chicken_batch,
    create_egg_production,
    create_feed_stock,
    delete_feed_stock,
    delete_egg_production,
    get_daily_report,
    get_monthly_report,
    get_weekly_report,
    get_total_birds,
    get_total_batches,
    get_total_eggs,
    get_total_feed_stock,
    get_ai_insights,
    create_user,
    consume_feed_stock,
    delete_chicken_batch,
    get_chicken_batches,
    get_chicken_batch,
    get_feed_stock,
    get_low_stock_feed,
    get_monthly_egg_report,
    get_user_by_email,
    get_weekly_egg_production,
    get_egg_production,
    update_chicken_batch,
    update_feed_stock,
    update_egg_production,
)
from ml_predictor import get_egg_predictions, get_feed_predictions

app = Flask(__name__)
CORS(app)
app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY', 'supersecretkey')

init_db()


@app.route('/')
def home():
    return jsonify({'message': 'Poultry Farm Backend Working'})


@app.route('/dashboard')
def dashboard():
    feed_items = get_feed_stock()
    total_feed = sum(item.quantity_kg for item in feed_items)

    return jsonify({
        'totalBirds': 12480,
        'eggsToday': 8642,
        'feedStock': f'{total_feed:.1f} kg',
        'revenue': '$12420',
    })


@app.route('/feed', methods=['GET'])
def list_feed():
    feed_items = get_feed_stock()
    return jsonify([
        {
            'id': item.id,
            'feed_type': item.feed_type,
            'quantity_kg': item.quantity_kg,
            'cost': item.cost,
            'purchase_date': item.purchase_date.isoformat(),
            'notes': item.notes,
            'consumed': item.consumed,
        }
        for item in feed_items
    ])


@app.route('/feed', methods=['POST'])
def add_feed():
    data = request.get_json() or {}
    feed_type = data.get('feed_type', '').strip()
    quantity = data.get('quantity')
    purchase_date = data.get('purchase_date')
    cost = data.get('cost')
    notes = data.get('notes', '').strip()

    if not feed_type or quantity is None or purchase_date is None:
        return jsonify({'error': 'feed_type, quantity, and purchase_date are required.'}), 400

    try:
        record = create_feed_stock(
            feed_type=feed_type,
            quantity_kg=float(quantity),
            cost=float(cost) if cost is not None else None,
            purchase_date=datetime.fromisoformat(purchase_date),
            notes=notes or None,
        )
    except ValueError:
        return jsonify({'error': 'Invalid numeric values or purchase_date.'}), 400

    return jsonify({
        'id': record.id,
        'feed_type': record.feed_type,
        'quantity_kg': record.quantity_kg,
        'cost': record.cost,
        'purchase_date': record.purchase_date.isoformat(),
        'notes': record.notes,
        'consumed': record.consumed,
    }), 201


@app.route('/feed/<int:feed_id>/consume', methods=['POST'])
def consume_feed(feed_id: int):
    data = request.get_json() or {}
    amount = data.get('amount')

    if amount is None:
        return jsonify({'error': 'amount is required.'}), 400

    try:
        record = consume_feed_stock(feed_id, float(amount))
    except ValueError:
        return jsonify({'error': 'Invalid amount.'}), 400

    if record is None:
        return jsonify({'error': 'Feed item not found.'}), 404

    return jsonify({
        'id': record.id,
        'feed_type': record.feed_type,
        'quantity_kg': record.quantity_kg,
        'cost': record.cost,
        'purchase_date': record.purchase_date.isoformat(),
        'notes': record.notes,
        'consumed': record.consumed,
    }), 200


@app.route('/feed/<int:feed_id>', methods=['PUT'])
def update_feed(feed_id: int):
    data = request.get_json() or {}
    updates = {}

    if 'feed_type' in data:
        updates['feed_type'] = data['feed_type'].strip()
    if 'quantity_kg' in data:
        updates['quantity_kg'] = float(data['quantity_kg'])
    if 'cost' in data:
        updates['cost'] = float(data['cost']) if data['cost'] is not None else None
    if 'purchase_date' in data:
        try:
            updates['purchase_date'] = datetime.fromisoformat(data['purchase_date'])
        except ValueError:
            return jsonify({'error': 'Invalid purchase_date format.'}), 400
    if 'notes' in data:
        updates['notes'] = data['notes']

    record = update_feed_stock(feed_id, **updates)
    if record is None:
        return jsonify({'error': 'Feed item not found.'}), 404

    return jsonify({
        'id': record.id,
        'feed_type': record.feed_type,
        'quantity_kg': record.quantity_kg,
        'cost': record.cost,
        'purchase_date': record.purchase_date.isoformat(),
        'notes': record.notes,
        'consumed': record.consumed,
    }), 200


@app.route('/feed/<int:feed_id>', methods=['DELETE'])
def delete_feed(feed_id: int):
    success = delete_feed_stock(feed_id)
    if not success:
        return jsonify({'error': 'Feed item not found.'}), 404
    return jsonify({'message': 'Feed stock deleted successfully.'}), 200


@app.route('/feed/low-stock', methods=['GET'])
def low_stock_feed():
    threshold = request.args.get('threshold', default='10.0')
    try:
        threshold_value = float(threshold)
    except ValueError:
        return jsonify({'error': 'Invalid threshold value.'}), 400

    records = get_low_stock_feed(threshold_value)
    return jsonify([
        {
            'id': item.id,
            'feed_type': item.feed_type,
            'quantity_kg': item.quantity_kg,
            'cost': item.cost,
            'purchase_date': item.purchase_date.isoformat(),
            'notes': item.notes,
            'consumed': item.consumed,
        }
        for item in records
    ])


@app.route('/production', methods=['GET'])
def list_production():
    records = get_egg_production()
    return jsonify([
        {
            'id': record.id,
            'date': record.date.isoformat(),
            'eggs_count': record.eggs_count,
        }
        for record in records
    ])


@app.route('/production', methods=['POST'])
def create_production():
    data = request.get_json() or {}
    date_value = data.get('date')
    eggs_count = data.get('eggs_count')

    if not date_value or eggs_count is None:
        return jsonify({'error': 'Date and eggs_count are required.'}), 400

    try:
        record = create_egg_production(
            date_value=datetime.fromisoformat(date_value).date(),
            eggs_count=int(eggs_count),
        )
    except ValueError:
        return jsonify({'error': 'Invalid date or eggs count.'}), 400

    return jsonify({
        'id': record.id,
        'date': record.date.isoformat(),
        'eggs_count': record.eggs_count,
    }), 201


@app.route('/production/<int:production_id>', methods=['PUT'])
def update_production(production_id: int):
    data = request.get_json() or {}
    updates = {}

    if 'date' in data:
        try:
            updates['date_value'] = datetime.fromisoformat(data['date']).date()
        except ValueError:
            return jsonify({'error': 'Invalid date format.'}), 400
    if 'eggs_count' in data:
        try:
            updates['eggs_count'] = int(data['eggs_count'])
        except ValueError:
            return jsonify({'error': 'Invalid eggs_count.'}), 400

    if not updates:
        return jsonify({'error': 'No update fields provided.'}), 400

    record = update_egg_production(production_id, **updates)
    if record is None:
        return jsonify({'error': 'Production record not found.'}), 404

    return jsonify({
        'id': record.id,
        'date': record.date.isoformat(),
        'eggs_count': record.eggs_count,
    }), 200


@app.route('/production/<int:production_id>', methods=['DELETE'])
def delete_production(production_id: int):
    success = delete_egg_production(production_id)
    if not success:
        return jsonify({'error': 'Production record not found.'}), 404
    return jsonify({'message': 'Production record deleted successfully.'}), 200


@app.route('/production/weekly', methods=['GET'])
def weekly_production():
    records = get_weekly_egg_production()
    return jsonify([record.to_dict() for record in records])


@app.route('/production/monthly', methods=['GET'])
def monthly_production():
    report = get_monthly_egg_report()
    return jsonify(report)


@app.route('/reports/daily', methods=['GET'])
def daily_report():
    date_value = request.args.get('date')
    if not date_value:
        return jsonify({'error': 'date query parameter is required. Use YYYY-MM-DD.'}), 400

    try:
        report_date = datetime.fromisoformat(date_value).date()
        report = get_daily_report(report_date)
    except ValueError:
        return jsonify({'error': 'Invalid date format. Use YYYY-MM-DD.'}), 400

    return jsonify(report)


@app.route('/reports/weekly', methods=['GET'])
def weekly_report():
    end_date = request.args.get('end')
    if end_date is None:
        end_date = datetime.utcnow().date().isoformat()
    try:
        end_date_parsed = datetime.fromisoformat(end_date).date()
        start_date = end_date_parsed - timedelta(days=6)
        report = get_weekly_report(start_date, end_date_parsed)
    except ValueError:
        return jsonify({'error': 'Invalid end date format. Use YYYY-MM-DD.'}), 400

    return jsonify(report)


@app.route('/reports/monthly', methods=['GET'])
def monthly_report():
    year = request.args.get('year')
    month = request.args.get('month')
    if not year or not month:
        return jsonify({'error': 'year and month query parameters are required.'}), 400

    try:
        report = get_monthly_report(int(year), int(month))
    except ValueError:
        return jsonify({'error': 'Invalid year or month values.'}), 400

    return jsonify(report)


@app.route('/reports/summary', methods=['GET'])
def reports_summary():
    return jsonify({
        'total_birds': get_total_birds(),
        'total_batches': get_total_batches(),
        'total_eggs': get_total_eggs(),
        'total_feed_kg': get_total_feed_stock(),
        'low_stock_threshold_kg': 100,
    })


@app.route('/ai-insights', methods=['GET'])
def ai_insights():
    return jsonify(get_ai_insights())


@app.route('/reports/export/pdf', methods=['GET'])
def export_report_pdf():
    report_type = request.args.get('type', 'daily')
    try:
        buffer, filename = _build_report_export(report_type, 'pdf')
        return send_file(
            buffer,
            as_attachment=True,
            download_name=filename,
            mimetype='application/pdf',
        )
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400


@app.route('/reports/export/excel', methods=['GET'])
def export_report_excel():
    report_type = request.args.get('type', 'daily')
    try:
        buffer, filename = _build_report_export(report_type, 'xlsx')
        return send_file(
            buffer,
            as_attachment=True,
            download_name=filename,
            mimetype='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        )
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400


def _parse_report_params(report_type):
    if report_type == 'daily':
        date_value = request.args.get('date')
        if not date_value:
            raise ValueError('date query parameter is required for daily report')
        return datetime.fromisoformat(date_value).date()
    if report_type == 'weekly':
        end_date = request.args.get('end')
        if end_date is None:
            end_date = datetime.utcnow().date().isoformat()
        end_date_parsed = datetime.fromisoformat(end_date).date()
        return (end_date_parsed - timedelta(days=6), end_date_parsed)
    if report_type == 'monthly':
        year = request.args.get('year')
        month = request.args.get('month')
        if not year or not month:
            raise ValueError('year and month query parameters are required for monthly report')
        return int(year), int(month)
    raise ValueError('Unsupported report type: ' + report_type)


def _build_report_export(report_type, export_format):
    if export_format not in ('pdf', 'xlsx'):
        raise ValueError('Unsupported export format: ' + export_format)

    if report_type == 'daily':
        report_date = request.args.get('date')
        if not report_date:
            raise ValueError('date query parameter is required for daily report export')
        report_data = get_daily_report(datetime.fromisoformat(report_date).date())
    elif report_type == 'weekly':
        end_date = request.args.get('end')
        if end_date is None:
            end_date = datetime.utcnow().date().isoformat()
        end_date_parsed = datetime.fromisoformat(end_date).date()
        report_data = get_weekly_report(end_date_parsed - timedelta(days=6), end_date_parsed)
    elif report_type == 'monthly':
        year = request.args.get('year')
        month = request.args.get('month')
        if not year or not month:
            raise ValueError('year and month query parameters are required for monthly report export')
        report_data = get_monthly_report(int(year), int(month))
    else:
        raise ValueError('Unsupported report type: ' + report_type)

    if export_format == 'pdf':
        buffer = _generate_pdf_report(report_data)
        filename = f"{report_type}_report_{datetime.utcnow().strftime('%Y%m%d_%H%M%S')}.pdf"
    else:
        buffer = _generate_excel_report(report_data)
        filename = f"{report_type}_report_{datetime.utcnow().strftime('%Y%m%d_%H%M%S')}.xlsx"

    buffer.seek(0)
    return buffer, filename


def _generate_pdf_report(report_data):
    from reportlab.lib.pagesizes import letter
    from reportlab.pdfgen import canvas

    buffer = BytesIO()
    pdf = canvas.Canvas(buffer, pagesize=letter)
    pdf.setFont('Helvetica-Bold', 16)
    pdf.drawString(40, 750, f"Poultry Farm {report_data['report_type'].capitalize()} Report")
    pdf.setFont('Helvetica', 10)
    pdf.drawString(40, 730, f"Period: {report_data.get('period', report_data.get('period_start', ''))}")
    pdf.drawString(40, 715, f"Batches: {report_data['batch_count']}")
    pdf.drawString(40, 700, f"Eggs Total: {report_data['eggs_total']}")
    pdf.drawString(40, 685, f"Feed Stock: {report_data['feed_stock_kg']} kg")
    pdf.drawString(40, 670, f"Feed Purchased: {report_data['feed_purchased_kg']} kg")
    pdf.drawString(40, 655, f"Low Stock Items: {len(report_data['low_stock_items'])}")

    y = 620
    pdf.setFont('Helvetica-Bold', 12)
    pdf.drawString(40, y, 'Egg Daily Breakdown:')
    y -= 18
    pdf.setFont('Helvetica', 10)
    for entry in report_data.get('egg_daily_breakdown', report_data.get('egg_entries', [])):
        if isinstance(entry, dict):
            label = entry.get('date', entry.get('period', ''))
            value = entry.get('eggs', entry.get('eggs_count', ''))
        else:
            label = str(entry)
            value = ''
        pdf.drawString(50, y, f"{label}: {value}")
        y -= 14
        if y < 60:
            pdf.showPage()
            y = 750

    pdf.showPage()
    pdf.save()
    buffer.seek(0)
    return buffer


def _generate_excel_report(report_data):
    from openpyxl import Workbook

    workbook = Workbook()
    sheet = workbook.active
    sheet.title = f"{report_data['report_type'].capitalize()} Report"

    sheet.append(['Report Type', report_data['report_type']])
    sheet.append(['Start', report_data.get('period_start', report_data.get('period', ''))])
    sheet.append(['End', report_data.get('period_end', report_data.get('period', report_data.get('period', '')))])
    sheet.append(['Batches', report_data['batch_count']])
    sheet.append(['Eggs Total', report_data['eggs_total']])
    sheet.append(['Feed Stock (kg)', report_data['feed_stock_kg']])
    sheet.append(['Feed Purchased (kg)', report_data['feed_purchased_kg']])
    sheet.append(['Low Stock Items', len(report_data['low_stock_items'])])
    sheet.append([])
    sheet.append(['Date', 'Eggs'])
    for entry in report_data.get('egg_daily_breakdown', report_data.get('egg_entries', [])):
        if isinstance(entry, dict):
            sheet.append([entry.get('date', ''), entry.get('eggs', entry.get('eggs_count', ''))])

    buffer = BytesIO()
    workbook.save(buffer)
    buffer.seek(0)
    return buffer


@app.route('/predict-eggs', methods=['GET'])
def predict_eggs():
    days = request.args.get('days', default='7', type=int)
    if days < 1 or days > 90:
        return jsonify({'error': 'days must be between 1 and 90'}), 400

    try:
        predictions = get_egg_predictions(days)
        return jsonify(predictions)
    except Exception as exc:
        return jsonify({'error': f'Prediction failed: {str(exc)}'}), 500


@app.route('/predict-feed', methods=['GET'])
def predict_feed():
    days = request.args.get('days', default='7', type=int)
    if days < 1 or days > 90:
        return jsonify({'error': 'days must be between 1 and 90'}), 400

    try:
        predictions = get_feed_predictions(days)
        return jsonify(predictions)
    except Exception as exc:
        return jsonify({'error': f'Prediction failed: {str(exc)}'}), 500


@app.route('/batches', methods=['GET'])
def list_batches():
    query = request.args.get('q', '').strip()
    batches = get_chicken_batches(query=query if query else None)
    return jsonify([
        {
            'batch_id': batch.batch_id,
            'breed': batch.breed,
            'quantity': batch.quantity,
            'age': batch.age,
            'weight': batch.weight,
            'health_status': batch.health_status,
            'arrival_date': batch.arrival_date.isoformat(),
        }
        for batch in batches
    ])


@app.route('/batches', methods=['POST'])
def create_batch():
    data = request.get_json() or {}
    batch_id = data.get('batch_id', '').strip()
    breed = data.get('breed', '').strip()
    quantity = data.get('quantity')
    age = data.get('age')
    weight = data.get('weight')
    health_status = data.get('health_status', '').strip()
    arrival_date = data.get('arrival_date', '').strip()

    if not batch_id or not breed or quantity is None or age is None or weight is None or not health_status or not arrival_date:
        return jsonify({'error': 'All batch fields are required.'}), 400

    try:
        batch = create_chicken_batch(
            batch_id=batch_id,
            breed=breed,
            quantity=int(quantity),
            age=int(age),
            weight=float(weight),
            health_status=health_status,
            arrival_date=datetime.fromisoformat(arrival_date).date(),
        )
    except IntegrityError:
        return jsonify({'error': 'Batch ID already exists.'}), 409
    except ValueError:
        return jsonify({'error': 'Invalid numeric or date values.'}), 400

    return jsonify({
        'batch_id': batch.batch_id,
        'breed': batch.breed,
        'quantity': batch.quantity,
        'age': batch.age,
        'weight': batch.weight,
        'health_status': batch.health_status,
        'arrival_date': batch.arrival_date.isoformat(),
    }), 201


@app.route('/batches/<string:batch_id>', methods=['PUT'])
def edit_batch(batch_id: str):
    data = request.get_json() or {}
    updates = {}

    if 'breed' in data:
        updates['breed'] = data['breed'].strip()
    if 'quantity' in data:
        updates['quantity'] = int(data['quantity'])
    if 'age' in data:
        updates['age'] = int(data['age'])
    if 'weight' in data:
        updates['weight'] = float(data['weight'])
    if 'health_status' in data:
        updates['health_status'] = data['health_status'].strip()
    if 'arrival_date' in data:
        updates['arrival_date'] = datetime.fromisoformat(data['arrival_date']).date()

    batch = update_chicken_batch(batch_id, **updates)
    if batch is None:
        return jsonify({'error': 'Batch not found.'}), 404

    return jsonify({
        'batch_id': batch.batch_id,
        'breed': batch.breed,
        'quantity': batch.quantity,
        'age': batch.age,
        'weight': batch.weight,
        'health_status': batch.health_status,
        'arrival_date': batch.arrival_date.isoformat(),
    }), 200


@app.route('/batches/<string:batch_id>', methods=['DELETE'])
def remove_batch(batch_id: str):
    if not delete_chicken_batch(batch_id):
        return jsonify({'error': 'Batch not found.'}), 404
    return jsonify({'message': 'Batch deleted.'}), 200


@app.route('/signup', methods=['POST'])
def signup():
    data = request.get_json() or {}
    full_name = data.get('full_name', '').strip()
    email = data.get('email', '').strip().lower()
    password = data.get('password', '')

    if not full_name or not email or not password:
        return jsonify({'error': 'Full name, email, and password are required.'}), 400

    password_hash = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')

    try:
        create_user(full_name=full_name, email=email, password_hash=password_hash)
    except IntegrityError:
        return jsonify({'error': 'A user with that email already exists.'}), 409

    return jsonify({'message': 'Signup successful.'}), 201


@app.route('/login', methods=['POST'])
def login():
    data = request.get_json() or {}
    email = data.get('email', '').strip().lower()
    password = data.get('password', '')

    if not email or not password:
        return jsonify({'error': 'Email and password are required.'}), 400

    user = get_user_by_email(email)
    if user is None or not bcrypt.checkpw(password.encode('utf-8'), user.password_hash.encode('utf-8')):
        return jsonify({'error': 'Invalid email or password.'}), 401

    payload = {
        'user_id': user.id,
        'email': user.email,
        'full_name': user.full_name,
        'exp': datetime.utcnow() + timedelta(days=7),
    }
    token = jwt.encode(payload, app.config['SECRET_KEY'], algorithm='HS256')

    return jsonify({
        'token': token,
        'user': {
            'id': user.id,
            'full_name': user.full_name,
            'email': user.email,
        },
    }), 200


if __name__ == '__main__':
    app.run(debug=True)
