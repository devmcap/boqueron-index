"""Shared contract for every collector.

This module is the boundary between the collectors and the rest of the system.
Changing it affects every agent working in parallel: any modification needs the
tech lead's approval (see CLAUDE.md).
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime
from decimal import Decimal
from typing import Any, Protocol, runtime_checkable


@dataclass(frozen=True, slots=True)
class Point:
    """WGS84 coordinates (the ones any GPS or Google Maps uses)."""

    lat: float
    lon: float

    def __post_init__(self) -> None:
        if not -90 <= self.lat <= 90:
            raise ValueError(f"Latitude out of range: {self.lat}")
        if not -180 <= self.lon <= 180:
            raise ValueError(f"Longitude out of range: {self.lon}")


@dataclass(frozen=True, slots=True)
class RawSnapshot:
    """Original response from a source, exactly as it arrived.

    It is always stored before parsing, so it can be reprocessed if the parser changes.
    """

    source_id: str
    url: str
    fetched_at: datetime
    content: bytes
    content_type: str = "application/json"

    def __post_init__(self) -> None:
        _require_utc(self.fetched_at, "fetched_at")


@dataclass(frozen=True, slots=True)
class Observation:
    """A price observed for one item at a specific moment."""

    source_id: str
    item_id: str
    item_name: str
    category: str
    price: Decimal
    unit: str
    observed_at: datetime
    location: Point | None = None
    extra: dict[str, Any] = field(default_factory=dict)

    def __post_init__(self) -> None:
        _require_utc(self.observed_at, "observed_at")
        if not isinstance(self.price, Decimal):
            raise TypeError("price must be a Decimal, never a float (avoids rounding errors)")
        if self.price < 0:
            raise ValueError(f"Negative price: {self.price}")
        for name in ("source_id", "item_id", "category", "unit"):
            if not getattr(self, name):
                raise ValueError(f"{name} cannot be empty")


@runtime_checkable
class Collector(Protocol):
    """What every data source implements.

    - `fetch` is the only part that touches the network.
    - `parse` is pure: same input, same output. It is tested with recorded fixtures.
    - No collector writes to the database; that is the pipeline's job.
    """

    source_id: str

    def fetch(self) -> RawSnapshot: ...

    def parse(self, raw: RawSnapshot) -> list[Observation]: ...


def _require_utc(value: datetime, name: str) -> None:
    if value.tzinfo is None or value.utcoffset() is None or value.utcoffset().total_seconds() != 0:
        raise ValueError(f"{name} must be a timezone-aware UTC datetime")
