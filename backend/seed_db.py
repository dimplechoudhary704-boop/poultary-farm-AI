from datetime import date, timedelta, datetime

from database import SessionLocal
from models import EggProduction, Chicken
from sqlalchemy import text, select


def seed_db():
    """Seed the database with one week of EggProduction sample data (Mon-Sun)."""
    # Sample values for Mon-Sun
    sample_values = [8200, 8500, 8300, 8600, 8800, 9000, 8642]

    # Find most recent Monday
    today = date.today()
    monday = today - timedelta(days=(today.weekday()))

    with SessionLocal() as session:
        # Ensure a chicken exists for foreign key (chicken_id NOT NULL in older DBs)
        chicken = session.scalars(select(Chicken).limit(1)).first()
        if chicken is None:
            # Create a seed chicken
            chicken = Chicken(tag='seed-chicken', breed='Mixed', sex='unknown', status='active')
            session.add(chicken)
            session.commit()

        # Clear existing egg production in the week range to avoid duplicates
        start_date = monday
        end_date = monday + timedelta(days=6)

        session.execute(
            text("DELETE FROM egg_production WHERE date >= :start AND date <= :end"),
            {'start': start_date.isoformat(), 'end': end_date.isoformat()}
        )

        # Determine if the DB has a chicken_id column in egg_production
        pragma_res = session.execute(text("PRAGMA table_info('egg_production')")).mappings().all()
        cols = [r['name'] for r in pragma_res]

        if 'chicken_id' in cols:
            # Build generic INSERT covering all columns present (except id)
            column_names = [r['name'] for r in pragma_res if r['name'] != 'id']
            insert_cols = ', '.join(column_names)
            insert_vals = ', '.join([':' + c for c in column_names])

            for i, val in enumerate(sample_values):
                d = monday + timedelta(days=i)
                # Prepare params for all known columns, providing sensible defaults for legacy required fields
                params = {}
                for col in column_names:
                    if col == 'date':
                        params[col] = d.isoformat()
                    elif col == 'eggs_count':
                        params[col] = val
                    elif col == 'chicken_id':
                        params[col] = chicken.id
                    elif col == 'produced_at':
                        params[col] = d.isoformat()
                    elif col == 'quantity':
                        params[col] = val
                    elif col == 'quality':
                        params[col] = 'good'
                    elif col == 'notes':
                        params[col] = ''
                    else:
                        params[col] = None

                session.execute(
                    text(f"INSERT INTO egg_production ({insert_cols}) VALUES ({insert_vals})"),
                    params
                )
        else:
            # Use ORM inserts when schema matches models
            for i, val in enumerate(sample_values):
                d = monday + timedelta(days=i)
                ep = EggProduction(date=d, eggs_count=val)
                session.add(ep)

        session.commit()


if __name__ == '__main__':
    seed_db()
    print('Seeded egg production sample data for Mon-Sun')
