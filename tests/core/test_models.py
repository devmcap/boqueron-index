from datetime import UTC, datetime, timedelta, timezone
from decimal import Decimal

import pytest

from boqueron.core.models import Observation, Point, RawSnapshot

NOW = datetime(2026, 12, 6, 10, 0, tzinfo=UTC)


def make_observation(**overrides):
    data = {
        "source_id": "carburantes",
        "item_id": "estacion-1234",
        "item_name": "Gasolinera de prueba",
        "category": "gasolina95",
        "price": Decimal("1.539"),
        "unit": "EUR/l",
        "observed_at": NOW,
        "location": Point(36.7213, -4.4214),
    }
    data.update(overrides)
    return Observation(**data)


def test_valid_observation():
    obs = make_observation()
    assert obs.price == Decimal("1.539")
    assert obs.extra == {}


def test_price_must_be_decimal():
    with pytest.raises(TypeError):
        make_observation(price=1.539)


def test_price_cannot_be_negative():
    with pytest.raises(ValueError):
        make_observation(price=Decimal("-1"))


@pytest.mark.parametrize("field", ["source_id", "item_id", "category", "unit"])
def test_required_text_fields(field):
    with pytest.raises(ValueError):
        make_observation(**{field: ""})


def test_observed_at_must_be_utc():
    with pytest.raises(ValueError):
        make_observation(observed_at=datetime(2026, 12, 6, 10, 0))
    with pytest.raises(ValueError):
        make_observation(observed_at=NOW.astimezone(timezone(timedelta(hours=1))))


def test_point_validates_range():
    with pytest.raises(ValueError):
        Point(91, 0)
    with pytest.raises(ValueError):
        Point(0, 181)


def test_raw_snapshot_requires_utc():
    with pytest.raises(ValueError):
        RawSnapshot("pvpc", "https://example.org", datetime(2026, 12, 6), b"{}")
