"""Contrato común de todos los collectors.

Este fichero es la frontera entre los collectors y el resto del sistema.
Cambiarlo afecta a todos los agentes que trabajan en paralelo: cualquier
modificación necesita la aprobación del tech lead (ver CLAUDE.md).
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime
from decimal import Decimal
from typing import Any, Protocol, runtime_checkable


@dataclass(frozen=True, slots=True)
class Point:
    """Coordenadas WGS84 (las de cualquier GPS o Google Maps)."""

    lat: float
    lon: float

    def __post_init__(self) -> None:
        if not -90 <= self.lat <= 90:
            raise ValueError(f"Latitud fuera de rango: {self.lat}")
        if not -180 <= self.lon <= 180:
            raise ValueError(f"Longitud fuera de rango: {self.lon}")


@dataclass(frozen=True, slots=True)
class RawSnapshot:
    """Respuesta original de una fuente, tal cual llegó.

    Se guarda siempre antes de parsear, para poder reprocesarla si el parser cambia.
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
    """Un precio observado de un elemento en un momento concreto."""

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
            raise TypeError("price debe ser Decimal, nunca float (evita errores de redondeo)")
        if self.price < 0:
            raise ValueError(f"Precio negativo: {self.price}")
        for name in ("source_id", "item_id", "category", "unit"):
            if not getattr(self, name):
                raise ValueError(f"{name} no puede estar vacío")


@runtime_checkable
class Collector(Protocol):
    """Lo que implementa cada fuente de datos.

    - `fetch` es la única parte que usa la red.
    - `parse` es pura: misma entrada, misma salida. Se testea con fixtures grabadas.
    - Ningún collector escribe en la base de datos; de eso se encarga `pipeline`.
    """

    source_id: str

    def fetch(self) -> RawSnapshot: ...

    def parse(self, raw: RawSnapshot) -> list[Observation]: ...


def _require_utc(value: datetime, name: str) -> None:
    if value.tzinfo is None or value.utcoffset() is None or value.utcoffset().total_seconds() != 0:
        raise ValueError(f"{name} debe ser un datetime en UTC con zona horaria")
