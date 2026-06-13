import numpy as np
import pandas as pd
from datetime import datetime, timedelta, date
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import MinMaxScaler
from sqlalchemy import select

from database import SessionLocal
from models import EggProduction, FeedStock, ChickenBatch


class EggProductionPredictor:
    def __init__(self):
        self.model = LinearRegression()
        self.scaler = MinMaxScaler()
        self.is_trained = False
        self.mean_eggs = 0
        self.last_train_date = None

    def _load_historical_data(self):
        """Load egg production history from database."""
        with SessionLocal() as session:
            records = session.scalars(
                select(EggProduction).order_by(EggProduction.date.asc())
            ).all()
            if not records:
                return None, None

            dates = [r.date for r in records]
            eggs = [r.eggs_count for r in records]

            # Convert dates to numeric features (days since first record)
            date_range = [(d - dates[0]).days for d in dates]
            return np.array(date_range).reshape(-1, 1), np.array(eggs)

    def train(self):
        """Train the egg production model."""
        X, y = self._load_historical_data()

        if X is None or len(X) < 2:
            # Not enough data, use fallback
            self.mean_eggs = 1000
            self.is_trained = False
            return False

        try:
            self.model.fit(X, y)
            self.mean_eggs = float(np.mean(y))
            self.is_trained = True
            self.last_train_date = datetime.utcnow()
            return True
        except Exception:
            return False

    def predict_next_days(self, days: int = 7) -> list[dict]:
        """Predict egg production for the next N days."""
        if not self.is_trained:
            self.train()

        predictions = []

        with SessionLocal() as session:
            latest_record = session.scalar(
                select(EggProduction).order_by(EggProduction.date.desc())
            )
            if latest_record is None:
                # No historical data, return estimates
                base_date = datetime.utcnow().date()
            else:
                base_date = latest_record.date

        for i in range(1, days + 1):
            future_date = base_date + timedelta(days=i)

            if self.is_trained and hasattr(self.model, 'coef_'):
                # Use regression prediction
                try:
                    with SessionLocal() as session:
                        oldest = session.scalar(
                            select(EggProduction).order_by(EggProduction.date.asc())
                        )
                        if oldest:
                            days_since_start = (future_date - oldest.date).days
                            predicted_eggs = self.model.predict([[days_since_start]])[0]
                            predicted_eggs = max(0, int(predicted_eggs))
                        else:
                            predicted_eggs = self.mean_eggs
                except Exception:
                    predicted_eggs = self.mean_eggs
            else:
                # Fallback: use mean
                predicted_eggs = self.mean_eggs

            predictions.append({
                'date': future_date.isoformat(),
                'predicted_eggs': int(predicted_eggs),
                'confidence': 0.75 if self.is_trained else 0.5,
            })

        return predictions


class FeedConsumptionPredictor:
    def __init__(self):
        self.model = LinearRegression()
        self.scaler = MinMaxScaler()
        self.is_trained = False
        self.mean_consumption = 0
        self.last_train_date = None

    def _load_historical_data(self):
        """Load feed consumption history from database."""
        with SessionLocal() as session:
            # Get feed stock records that were consumed
            records = session.scalars(
                select(FeedStock)
                .filter(FeedStock.consumed == True)
                .order_by(FeedStock.purchase_date.asc())
            ).all()
            if not records:
                return None, None

            dates = [r.purchase_date.date() for r in records]
            quantities = [r.quantity_kg for r in records]

            # Convert dates to numeric features (days since first record)
            if dates:
                date_range = [(d - dates[0]).days for d in dates]
                return np.array(date_range).reshape(-1, 1), np.array(quantities)
            return None, None

    def train(self):
        """Train the feed consumption model."""
        X, y = self._load_historical_data()

        if X is None or len(X) < 2:
            # Not enough data, use fallback
            self.mean_consumption = 50.0
            self.is_trained = False
            return False

        try:
            self.model.fit(X, y)
            self.mean_consumption = float(np.mean(y))
            self.is_trained = True
            self.last_train_date = datetime.utcnow()
            return True
        except Exception:
            return False

    def predict_next_days(self, days: int = 7) -> list[dict]:
        """Predict feed consumption for the next N days."""
        if not self.is_trained:
            self.train()

        predictions = []

        with SessionLocal() as session:
            latest_record = session.scalar(
                select(FeedStock)
                .filter(FeedStock.consumed == True)
                .order_by(FeedStock.purchase_date.desc())
            )
            if latest_record is None:
                base_date = datetime.utcnow().date()
            else:
                base_date = latest_record.purchase_date.date()

        for i in range(1, days + 1):
            future_date = base_date + timedelta(days=i)

            if self.is_trained and hasattr(self.model, 'coef_'):
                # Use regression prediction
                try:
                    with SessionLocal() as session:
                        oldest = session.scalar(
                            select(FeedStock)
                            .filter(FeedStock.consumed == True)
                            .order_by(FeedStock.purchase_date.asc())
                        )
                        if oldest:
                            days_since_start = (future_date - oldest.purchase_date.date()).days
                            predicted_feed = self.model.predict([[days_since_start]])[0]
                            predicted_feed = max(0.0, float(predicted_feed))
                        else:
                            predicted_feed = self.mean_consumption
                except Exception:
                    predicted_feed = self.mean_consumption
            else:
                # Fallback: use mean
                predicted_feed = self.mean_consumption

            predictions.append({
                'date': future_date.isoformat(),
                'predicted_kg': round(float(predicted_feed), 2),
                'confidence': 0.75 if self.is_trained else 0.5,
            })

        return predictions


# Global predictor instances
egg_predictor = EggProductionPredictor()
feed_predictor = FeedConsumptionPredictor()


def get_egg_predictions(days: int = 7) -> dict:
    """Get egg production predictions."""
    egg_predictor.train()
    predictions = egg_predictor.predict_next_days(days)
    return {
        'type': 'egg_production',
        'days': days,
        'predictions': predictions,
        'model_trained': egg_predictor.is_trained,
        'last_updated': egg_predictor.last_train_date.isoformat() if egg_predictor.last_train_date else None,
    }


def get_feed_predictions(days: int = 7) -> dict:
    """Get feed consumption predictions."""
    feed_predictor.train()
    predictions = feed_predictor.predict_next_days(days)
    return {
        'type': 'feed_consumption',
        'days': days,
        'predictions': predictions,
        'model_trained': feed_predictor.is_trained,
        'last_updated': feed_predictor.last_train_date.isoformat() if feed_predictor.last_train_date else None,
    }
