from database import engine, init_db
from models import EggProduction
from sqlalchemy import inspect


if __name__ == '__main__':
    inspector = inspect(engine)
    if inspector.has_table('egg_production'):
        EggProduction.__table__.drop(bind=engine, checkfirst=True)
    init_db()
    print('SQLite database initialized and tables created.')
