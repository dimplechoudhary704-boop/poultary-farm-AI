from datetime import datetime, date, timedelta

from sqlalchemy import select, func, or_
from sqlalchemy.exc import IntegrityError

from database import SessionLocal
from models import Activity, Chicken, ChickenBatch, EggProduction, FeedStock, User, Vaccination


def create_user(full_name: str, email: str, password_hash: str) -> User:
    with SessionLocal() as session:
        user = User(full_name=full_name, email=email, password_hash=password_hash)
        session.add(user)
        session.commit()
        session.refresh(user)
        return user


def get_user_by_email(email: str) -> User | None:
    with SessionLocal() as session:
        return session.scalar(select(User).filter_by(email=email))


def get_user_by_id(user_id: int) -> User | None:
    with SessionLocal() as session:
        return session.get(User, user_id)


def create_chicken(tag: str, breed: str, sex: str, status: str = 'active', hatch_date = None, notes: str | None = None, owner_id: int | None = None) -> Chicken:
    with SessionLocal() as session:
        chicken = Chicken(
            tag=tag,
            breed=breed,
            sex=sex,
            status=status,
            hatch_date=hatch_date,
            notes=notes,
            owner_id=owner_id,
        )
        session.add(chicken)
        session.commit()
        session.refresh(chicken)
        return chicken


def get_chickens() -> list[Chicken]:
    with SessionLocal() as session:
        return session.scalars(select(Chicken)).all()


def update_chicken(chicken_id: int, **updates) -> Chicken | None:
    with SessionLocal() as session:
        chicken = session.get(Chicken, chicken_id)
        if not chicken:
            return None
        for field, value in updates.items():
            setattr(chicken, field, value)
        session.commit()
        session.refresh(chicken)
        return chicken


def delete_chicken(chicken_id: int) -> bool:
    with SessionLocal() as session:
        chicken = session.get(Chicken, chicken_id)
        if not chicken:
            return False
        session.delete(chicken)
        session.commit()
        return True


def create_chicken_batch(batch_id: str, breed: str, quantity: int, age: int, weight: float, health_status: str, arrival_date, ) -> ChickenBatch:
    with SessionLocal() as session:
        batch = ChickenBatch(
            batch_id=batch_id,
            breed=breed,
            quantity=quantity,
            age=age,
            weight=weight,
            health_status=health_status,
            arrival_date=arrival_date,
        )
        session.add(batch)
        session.commit()
        session.refresh(batch)
        return batch


def get_chicken_batches(query: str | None = None) -> list[ChickenBatch]:
    with SessionLocal() as session:
        stmt = select(ChickenBatch)
        if query:
            like_value = f"%{query.strip().lower()}%"
            stmt = stmt.filter(
                or_(
                    func.lower(ChickenBatch.batch_id).like(like_value),
                    func.lower(ChickenBatch.breed).like(like_value),
                    func.lower(ChickenBatch.health_status).like(like_value),
                )
            )
        return session.scalars(stmt.order_by(ChickenBatch.batch_id.asc())).all()


def get_chicken_batch(batch_id: str) -> ChickenBatch | None:
    with SessionLocal() as session:
        return session.scalar(select(ChickenBatch).filter_by(batch_id=batch_id))


def update_chicken_batch(batch_id: str, **updates) -> ChickenBatch | None:
    with SessionLocal() as session:
        batch = session.scalar(select(ChickenBatch).filter_by(batch_id=batch_id))
        if not batch:
            return None
        for field, value in updates.items():
            setattr(batch, field, value)
        session.commit()
        session.refresh(batch)
        return batch


def delete_chicken_batch(batch_id: str) -> bool:
    with SessionLocal() as session:
        batch = session.scalar(select(ChickenBatch).filter_by(batch_id=batch_id))
        if not batch:
            return False
        session.delete(batch)
        session.commit()
        return True


def create_egg_production(date_value, eggs_count: int) -> EggProduction:
    with SessionLocal() as session:
        egg = EggProduction(
            date=date_value,
            eggs_count=eggs_count,
        )
        session.add(egg)
        session.commit()
        session.refresh(egg)
        return egg


def update_egg_production(record_id: int, date_value=None, eggs_count=None) -> EggProduction | None:
    with SessionLocal() as session:
        egg = session.get(EggProduction, record_id)
        if not egg:
            return None
        if date_value is not None:
            egg.date = date_value
        if eggs_count is not None:
            egg.eggs_count = eggs_count
        session.commit()
        session.refresh(egg)
        return egg


def delete_egg_production(record_id: int) -> bool:
    with SessionLocal() as session:
        egg = session.get(EggProduction, record_id)
        if not egg:
            return False
        session.delete(egg)
        session.commit()
        return True


def get_egg_production() -> list[EggProduction]:
    with SessionLocal() as session:
        return session.scalars(select(EggProduction).order_by(EggProduction.date.desc())).all()


def get_weekly_egg_production() -> list[EggProduction]:
    from datetime import date, timedelta

    with SessionLocal() as session:
        end_date = date.today()
        start_date = end_date - timedelta(days=6)
        return session.scalars(
            select(EggProduction)
            .filter(EggProduction.date >= start_date)
            .order_by(EggProduction.date.asc())
        ).all()


def get_monthly_egg_report() -> dict:
    from datetime import date

    with SessionLocal() as session:
        today = date.today()
        month_start = today.replace(day=1)
        records = session.scalars(
            select(EggProduction)
            .filter(EggProduction.date >= month_start)
            .order_by(EggProduction.date.asc())
        ).all()

        total = sum(record.eggs_count for record in records)
        daily = [record.to_dict() for record in records]
        return {
            'total_eggs': total,
            'daily': daily,
        }


def create_feed_stock(feed_type: str, quantity_kg: float, cost: float | None = None, purchase_date=None, notes: str | None = None) -> FeedStock:
    with SessionLocal() as session:
        feed = FeedStock(
            feed_type=feed_type,
            quantity_kg=quantity_kg,
            cost=cost,
            purchase_date=purchase_date or datetime.utcnow(),
            notes=notes,
            consumed=False,
        )
        session.add(feed)
        session.commit()
        session.refresh(feed)
        return feed


def consume_feed_stock(feed_id: int, amount_kg: float) -> FeedStock | None:
    with SessionLocal() as session:
        feed = session.get(FeedStock, feed_id)
        if not feed:
            return None
        if feed.consumed:
            return feed

        feed.quantity_kg = max(feed.quantity_kg - amount_kg, 0.0)
        if feed.quantity_kg <= 0.0:
            feed.quantity_kg = 0.0
            feed.consumed = True
        session.commit()
        session.refresh(feed)
        return feed


def get_feed_stock() -> list[FeedStock]:
    with SessionLocal() as session:
        return session.scalars(select(FeedStock).order_by(FeedStock.purchase_date.desc())).all()


def get_low_stock_feed(threshold: float = 100.0) -> list[FeedStock]:
    with SessionLocal() as session:
        return session.scalars(
            select(FeedStock)
            .filter(FeedStock.quantity_kg <= threshold)
            .order_by(FeedStock.quantity_kg.asc())
        ).all()


def update_feed_stock(feed_id: int, **updates) -> FeedStock | None:
    with SessionLocal() as session:
        feed = session.get(FeedStock, feed_id)
        if not feed:
            return None

        if 'quantity_kg' in updates and updates['quantity_kg'] is not None:
            feed.quantity_kg = float(updates['quantity_kg'])
            feed.consumed = feed.quantity_kg <= 0.0

        if 'feed_type' in updates and updates['feed_type'] is not None:
            feed.feed_type = updates['feed_type']
        if 'cost' in updates:
            feed.cost = float(updates['cost']) if updates['cost'] is not None else None
        if 'purchase_date' in updates and updates['purchase_date'] is not None:
            feed.purchase_date = updates['purchase_date']
        if 'notes' in updates:
            feed.notes = updates['notes']

        session.commit()
        session.refresh(feed)
        return feed


def delete_feed_stock(feed_id: int) -> bool:
    with SessionLocal() as session:
        feed = session.get(FeedStock, feed_id)
        if not feed:
            return False
        session.delete(feed)
        session.commit()
        return True


def get_total_feed_stock() -> float:
    with SessionLocal() as session:
        records = session.scalars(select(FeedStock)).all()
        return sum(item.quantity_kg for item in records)


def get_total_birds() -> int:
    with SessionLocal() as session:
        total = session.scalar(select(func.sum(ChickenBatch.quantity)))
        return int(total or 0)


def get_total_batches() -> int:
    with SessionLocal() as session:
        total = session.scalar(select(func.count()).select_from(ChickenBatch))
        return int(total or 0)


def get_total_eggs() -> int:
    with SessionLocal() as session:
        total = session.scalar(select(func.sum(EggProduction.eggs_count)))
        return int(total or 0)


def get_ai_insights() -> dict:
    from datetime import date, timedelta

    with SessionLocal() as session:
        today = date.today()
        current_week_start = today - timedelta(days=6)
        previous_week_start = current_week_start - timedelta(days=7)
        previous_week_end = current_week_start - timedelta(days=1)

        current_week_total = session.scalar(
            select(func.coalesce(func.sum(EggProduction.eggs_count), 0))
            .filter(EggProduction.date >= current_week_start, EggProduction.date <= today)
        ) or 0
        previous_week_total = session.scalar(
            select(func.coalesce(func.sum(EggProduction.eggs_count), 0))
            .filter(EggProduction.date >= previous_week_start, EggProduction.date <= previous_week_end)
        ) or 0

        feed_stock = session.scalar(
            select(func.coalesce(func.sum(FeedStock.quantity_kg), 0))
        ) or 0.0

        insights = []
        if previous_week_total == 0 and current_week_total > 0:
            insights.append('Farm performance is improving')
        elif current_week_total > previous_week_total:
            insights.append('Farm performance is improving')
        elif current_week_total < previous_week_total:
            insights.append('Check bird health and feed quality')
        else:
            insights.append('Egg production is stable')

        if feed_stock < 100.0:
            insights.append('Feed stock is low')
        elif feed_stock > 500.0:
            insights.append('Feed inventory is healthy')

        return {
            'current_week_total_eggs': int(current_week_total),
            'previous_week_total_eggs': int(previous_week_total),
            'feed_stock_kg': float(feed_stock),
            'insights': insights,
        }


def get_daily_report(report_date):
    from datetime import date

    with SessionLocal() as session:
        egg_records = session.scalars(
            select(EggProduction).filter(EggProduction.date == report_date).order_by(EggProduction.date.asc())
        ).all()
        feed_items = session.scalars(select(FeedStock)).all()
        batch_count = session.scalar(select(func.count()).select_from(ChickenBatch))

        daily_feed_purchased = sum(
            item.quantity_kg for item in feed_items
            if item.purchase_date.date() == report_date
        )
        low_stock = [item.to_dict() for item in feed_items if item.quantity_kg <= 10.0]

        return {
            'report_type': 'daily',
            'period': report_date.isoformat(),
            'eggs_total': sum(item.eggs_count for item in egg_records),
            'egg_entries': [item.to_dict() for item in egg_records],
            'feed_stock_kg': sum(item.quantity_kg for item in feed_items),
            'feed_purchased_kg': daily_feed_purchased,
            'batch_count': int(batch_count or 0),
            'low_stock_items': low_stock,
        }


def get_range_report(start_date, end_date, report_type: str = 'range', threshold: float = 10.0) -> dict:
    with SessionLocal() as session:
        egg_records = session.scalars(
            select(EggProduction)
            .filter(EggProduction.date >= start_date, EggProduction.date <= end_date)
            .order_by(EggProduction.date.asc())
        ).all()
        feed_items = session.scalars(select(FeedStock)).all()
        batch_count = session.scalar(select(func.count()).select_from(ChickenBatch))

        day_count = (end_date - start_date).days + 1
        eggs_total = sum(item.eggs_count for item in egg_records)
        eggs_by_day = {}
        for item in egg_records:
            eggs_by_day.setdefault(item.date.isoformat(), 0)
            eggs_by_day[item.date.isoformat()] += item.eggs_count

        return {
            'report_type': report_type,
            'period_start': start_date.isoformat(),
            'period_end': end_date.isoformat(),
            'eggs_total': eggs_total,
            'egg_daily_breakdown': [{'date': date_key, 'eggs': count} for date_key, count in eggs_by_day.items()],
            'average_daily_eggs': eggs_total / max(day_count, 1),
            'feed_stock_kg': sum(item.quantity_kg for item in feed_items),
            'feed_purchased_kg': sum(
                item.quantity_kg for item in feed_items
                if start_date <= item.purchase_date.date() <= end_date
            ),
            'batch_count': int(batch_count or 0),
            'low_stock_items': [item.to_dict() for item in feed_items if item.quantity_kg <= threshold],
        }


def get_weekly_report(start_date, end_date):
    return get_range_report(start_date, end_date, report_type='weekly')


def get_monthly_report(year: int, month: int):
    start_date = date(year, month, 1)
    if month == 12:
        end_date = date(year + 1, 1, 1) - timedelta(days=1)
    else:
        end_date = date(year, month + 1, 1) - timedelta(days=1)
    return get_range_report(start_date, end_date, report_type='monthly')


def create_vaccination(chicken_id: int, vaccine_name: str, dose: str | None = None, administered_at: datetime | None = None, next_due: datetime | None = None, notes: str | None = None) -> Vaccination:
    with SessionLocal() as session:
        vaccination = Vaccination(
            chicken_id=chicken_id,
            vaccine_name=vaccine_name,
            dose=dose,
            administered_at=administered_at or datetime.utcnow(),
            next_due=next_due,
            notes=notes,
        )
        session.add(vaccination)
        session.commit()
        session.refresh(vaccination)
        return vaccination


def get_vaccinations(chicken_id: int | None = None) -> list[Vaccination]:
    with SessionLocal() as session:
        query = select(Vaccination)
        if chicken_id is not None:
            query = query.filter_by(chicken_id=chicken_id)
        return session.scalars(query).all()


def create_activity(description: str, category: str, status: str = 'pending', user_id: int | None = None, notes: str | None = None, activity_date: datetime | None = None) -> Activity:
    with SessionLocal() as session:
        activity = Activity(
            description=description,
            category=category,
            status=status,
            user_id=user_id,
            notes=notes,
            activity_date=activity_date or datetime.utcnow(),
        )
        session.add(activity)
        session.commit()
        session.refresh(activity)
        return activity


def get_activities(user_id: int | None = None) -> list[Activity]:
    with SessionLocal() as session:
        query = select(Activity)
        if user_id is not None:
            query = query.filter_by(user_id=user_id)
        return session.scalars(query).all()
