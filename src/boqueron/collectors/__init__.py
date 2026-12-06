"""Collectors: one subpackage per data source.

Each source lives in `collectors/<source_id>/` and exposes a class that satisfies
`boqueron.core.models.Collector`. Register it here so the pipeline can find it.
"""

from boqueron.core.models import Collector

REGISTRY: dict[str, type[Collector]] = {}
