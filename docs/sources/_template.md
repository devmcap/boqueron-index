# Fuente: <nombre>

> Ficha que rellena el agente investigador de cada fuente. Copia este fichero como `docs/sources/<source_id>.md`.

## Resumen

- **source_id**:
- **Categoría**: carburantes | electricidad | vivienda | supermercados
- **Veredicto**: ✅ viable | ⚠️ viable con condiciones | ❌ descartada
- **Motivo del veredicto** (una frase):

## Acceso

- **URL / endpoint**:
- **Tipo**: API oficial | datos abiertos (descarga) | API no oficial | scraping de HTML
- **Autenticación** (¿hace falta clave?, ¿cómo se pide?):
- **Formato** (JSON, CSV, XML...) y ejemplo mínimo de respuesta:
- **Cómo filtrar a Málaga** (provincia, municipio, coordenadas...):

## Condiciones

- **Licencia o condiciones de uso** (enlace y cita literal de lo relevante):
- **robots.txt** (si aplica):
- **Límites de peticiones**:
- **Atribución obligatoria**:

## Datos

- **Frecuencia de actualización**:
- **Histórico disponible** (¿se puede descargar el pasado?):
- **Campos útiles** y cómo se mapean a `Observation` (item_id, category, price, unit, observed_at, location):
- **Problemas conocidos** (huecos, cambios de formato, datos raros):

## Prueba

- Comando o script usado para comprobarlo y fecha de la comprobación.
- Respuesta real guardada como fixture en: `src/boqueron/collectors/<source_id>/fixtures/`
