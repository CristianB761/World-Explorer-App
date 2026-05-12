# WorldExplorer – Guía del Mundo

## Fase 1 – Investigación de las APIs

### 1. ¿Qué endpoint de REST Countries utilizarás para buscar un país por su nombre? ¿Qué campos devuelve que sean relevantes para la app?

**Endpoint principal:**  
`https://restcountries.com/v3.1/name/{nombre}`

**Ejemplo de uso:**  
`https://restcountries.com/v3.1/name/spain`

**Campos relevantes del JSON:**

| Campo | Descripción |
|-------|-------------|
| `name.common` | Nombre común del país (ej. "Spain") |
| `name.official` | Nombre oficial (ej. "Kingdom of Spain") |
| `capital` | Lista de capitales |
| `region` / `subregion` | Región geográfica (ej. "Europe", "Southern Europe") |
| `population` | Número de habitantes |
| `flags.png` | URL de la bandera en formato PNG |
| `capitalInfo.latlng` | Coordenadas [latitud, longitud] de la capital |
| `languages` | Idiomas oficiales |
| `currencies` | Monedas |
| `timezones` | Lista de husos horarios |
| `borders` | Códigos ISO de países vecinos |
| `area` | Superficie en km² |

---

### 2. ¿Cómo se obtienen las coordenadas (latitud, longitud) de un país en REST Countries?

**Proceso:**

1. **Prioridad 1 – Coordenadas de la capital:**  
   Se extraen del campo `capitalInfo.latlng`. Es una lista con dos números: `[latitud, longitud]`.  
   Ejemplo: `"capitalInfo": { "latlng": [40.4167, -3.70325] }`

2. **Prioridad 2 – Coordenadas centrales del país (fallback):**  
   Si la capital no dispone de coordenadas, se utiliza el campo `latlng` a nivel de país.  
   Ejemplo: `"latlng": [40.0, -4.0]`

En la implementación, primero se intenta leer `capitalInfo.latlng`; si no existe o está vacío, se recurre a `latlng`. Si ninguna está disponible, se lanza una excepción informativa.

---

### 3. ¿Qué endpoint de Open‑Meteo utilizarás para obtener la meteorología actual? ¿Qué query parameters acepta?

**Endpoint:**  
`https://api.open-meteo.com/v1/forecast`

**Parámetros de consulta utilizados:**

| Parámetro | Valor | Propósito |
|-----------|-------|-----------|
| `latitude` | Número decimal (ej. 40.4167) | Latitud de la capital |
| `longitude` | Número decimal (ej. -3.70325) | Longitud de la capital |
| `current_weather` | `true` | Solicita datos del tiempo actual |
| `daily` | `temperature_2m_max,temperature_2m_min,weathercode` | Para previsión de 7 días (extensión E2) |
| `timezone` | `auto` | Ajuste automático de zona horaria |

**Ejemplo de petición para clima actual:**  
`https://api.open-meteo.com/v1/forecast?latitude=40.4167&longitude=-3.70325&current_weather=true`

---

### 4. ¿Qué formato tiene la respuesta JSON de Open‑Meteo? Dibuja mentalmente su estructura.

**Estructura básica (solo clima actual):**

```json
{
  "latitude": 40.4167,
  "longitude": -3.70325,
  "current_weather": {
    "temperature": 18.5,
    "windspeed": 12.3,
    "weathercode": 2,
    "time": "2026-05-12T10:00"
  }
}
```

**Estructura con previsión diaria (extensión E2):**
```json
{
  "latitude": 40.4167,
  "longitude": -3.70325,
  "daily": {
    "time": ["2026-05-12", "2026-05-13", ...],
    "temperature_2m_max": [22.1, 23.5, ...],
    "temperature_2m_min": [12.3, 13.1, ...],
    "weathercode": [0, 1, ...]
  }
}
```

**Significado de los weathercode:**
- `0` → Despejado
- `1,2,3` → Parcialmente nublado
- `45,48` → Niebla
- `51-67` → Lluvia
- `71-77` → Nieve
- `80-82` → Chubascos
- `95-99` → Tormenta

La aplicación traduce estos códigos a textos e iconos en castellano.