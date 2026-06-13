from datetime import datetime

from sqlalchemy import Boolean, Column, Date, DateTime, Float, ForeignKey, Integer, String, Text
from sqlalchemy.orm import relationship

from database import Base


class User(Base):
    __tablename__ = 'users'

    id = Column(Integer, primary_key=True, index=True)
    full_name = Column(String(120), nullable=False)
    email = Column(String(255), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)

    chickens = relationship('Chicken', back_populates='owner', cascade='all, delete-orphan')
    activities = relationship('Activity', back_populates='user', cascade='all, delete-orphan')


class Chicken(Base):
    __tablename__ = 'chickens'

    id = Column(Integer, primary_key=True, index=True)
    tag = Column(String(80), unique=True, nullable=False)
    breed = Column(String(120), nullable=False)
    sex = Column(String(16), nullable=False)
    hatch_date = Column(Date, nullable=True)
    status = Column(String(80), nullable=False, default='active')
    notes = Column(Text, nullable=True)
    owner_id = Column(Integer, ForeignKey('users.id'), nullable=True)

    owner = relationship('User', back_populates='chickens')
    vaccinations = relationship('Vaccination', back_populates='chicken', cascade='all, delete-orphan')


class ChickenBatch(Base):
    __tablename__ = 'chicken_batches'

    id = Column(Integer, primary_key=True, index=True)
    batch_id = Column(String(80), unique=True, nullable=False, index=True)
    breed = Column(String(120), nullable=False)
    quantity = Column(Integer, nullable=False)
    age = Column(Integer, nullable=False)
    weight = Column(Float, nullable=False)
    health_status = Column(String(120), nullable=False)
    arrival_date = Column(Date, nullable=False)


class EggProduction(Base):
    __tablename__ = 'egg_production'

    id = Column(Integer, primary_key=True, index=True)
    date = Column(Date, nullable=False)
    eggs_count = Column(Integer, nullable=False)

    def to_dict(self):
        return {
            'id': self.id,
            'date': self.date.isoformat(),
            'eggs_count': self.eggs_count,
        }


class FeedStock(Base):
    __tablename__ = 'feed_stock'

    id = Column(Integer, primary_key=True, index=True)
    feed_type = Column('item_name', String(120), nullable=False)
    quantity_kg = Column(Float, nullable=False)
    cost = Column('unit_cost', Float, nullable=True)
    purchase_date = Column('received_at', DateTime, default=datetime.utcnow, nullable=False)
    notes = Column(Text, nullable=True)
    consumed = Column(Boolean, default=False, nullable=False)

    def to_dict(self):
        return {
            'id': self.id,
            'feed_type': self.feed_type,
            'quantity_kg': self.quantity_kg,
            'cost': self.cost,
            'purchase_date': self.purchase_date.isoformat(),
            'notes': self.notes,
            'consumed': self.consumed,
        }


class Vaccination(Base):
    __tablename__ = 'vaccinations'

    id = Column(Integer, primary_key=True, index=True)
    chicken_id = Column(Integer, ForeignKey('chickens.id'), nullable=False)
    vaccine_name = Column(String(120), nullable=False)
    dose = Column(String(80), nullable=True)
    administered_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    next_due = Column(DateTime, nullable=True)
    notes = Column(Text, nullable=True)

    chicken = relationship('Chicken', back_populates='vaccinations')


class Activity(Base):
    __tablename__ = 'activities'

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey('users.id'), nullable=True)
    description = Column(Text, nullable=False)
    category = Column(String(120), nullable=False)
    activity_date = Column(DateTime, default=datetime.utcnow, nullable=False)
    status = Column(String(80), nullable=False, default='pending')
    notes = Column(Text, nullable=True)

    user = relationship('User', back_populates='activities')
