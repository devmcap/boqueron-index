"""Collectors: un subpaquete por fuente de datos.

Cada fuente vive en `collectors/<source_id>/` y expone una clase que cumple
`boqueron.core.models.Collector`. Para que el pipeline la encuentre, se añade
aquí al registro.
"""

from boqueron.core.models import Collector

REGISTRY: dict[str, type[Collector]] = {}
