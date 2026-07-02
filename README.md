# BOLTRAIN DRIVE 🚚⚡

App del **chofer** del sistema de tracking de mercancía **Boltrain** (Bolivia).
Captura la ubicación GPS y la transmite en tiempo real al backend **FastAPI**
ya existente.

> Proyecto académico — **INF220 (Estructuras de Datos)** · **Fase 1**.

---

## ¿Qué hace?

1. El chofer inicia sesión con un **ID simple** (`chofer_id`) y el **tramo** que recorrerá.
2. Presiona **Iniciar viaje** → la app empieza a capturar el GPS.
3. Cada **~7 segundos** envía la ubicación al backend (también con la app en segundo plano).
4. Muestra el **estado del viaje** y un **indicador pulsante dorado** mientras transmite.
5. Presiona **Finalizar viaje** para detener.

Cada envío es un `POST http://<host>:<puerto>/location`:

```json
{ "chofer_id": "CHF-001", "tramo_id": "LP-CBBA-01", "lat": -16.5, "lng": -68.15, "timestamp": "2026-06-28T14:00:00Z" }
```

---

## Estructura

```
lib/
├── main.dart                      # Punto de entrada
├── theme/
│   └── app_theme.dart             # Paleta negro/dorado centralizada
├── models/
│   └── location_update.dart       # Modelo del payload /location
├── services/
│   ├── api_service.dart           # REST (Dio) + WebSocket
│   └── location_service.dart      # GPS + envío periódico
├── screens/
│   ├── login_screen.dart          # Login simple (chofer_id + tramo)
│   └── home_screen.dart           # Iniciar/Finalizar + estado
└── widgets/
    ├── rotating_globe_logo.dart   # 🌍 Logo: globo girando sobre su eje (sin assets)
    ├── globe_video_logo.dart      # 🌍 Logo alternativo en video (assets/video)
    └── transmission_indicator.dart# Punto pulsante dorado
android/app/src/main/AndroidManifest.xml  # Permisos
assets/images/  assets/video/             # Logo en imagen / video (opcional)
```

---

## Cómo correr

Este repo contiene el **esqueleto** (no la carpeta `android/` completa de Gradle).
Para generar el proyecto Android nativo y compilar el APK:

```bash
# 1. Generar el andamiaje de plataforma sobre estos archivos
flutter create .

# 2. Reaplicar el AndroidManifest.xml de este repo (flutter create lo sobrescribe)
#    -> vuelve a copiar/mergear android/app/src/main/AndroidManifest.xml

# 3. Dependencias
flutter pub get

# 4. Ejecutar en un dispositivo/emulador
flutter run

# 5. APK release
flutter build apk --release
```

### Apuntar al backend
En [lib/services/api_service.dart](lib/services/api_service.dart) ajusta `host` y `port`:
- **Emulador Android** → `10.0.2.2` (es el `localhost` de tu PC).
- **Dispositivo físico** → la IP LAN de tu PC (ej. `192.168.1.20`).

---

## El logo del globo 🌍

Los assets reales **ya están incluidos**:
- `assets/video/globo.mp4` → el **globo terráqueo girando sobre su eje**, usado
  como logo animado en la pantalla de **login** vía `GlobeVideoLogo`.
- `assets/images/boltrain_logo.png` → el **wordmark oficial** BOLTRAIN
  (negro/dorado), mostrado bajo el globo.

Alternativas disponibles en el código:
- `RotatingGlobeLogo`: globo dibujado con `CustomPainter` que gira sobre su eje
  (no necesita ningún archivo). Se usa en la pantalla **principal** por ser más
  liviano que reproducir video durante el tracking.
- `GlobeImageLogo`: rota una imagen estática (`assets/images/globo.png`).

---

## Notas de Fase 1
- Sin autenticación robusta ni base de datos local (fuera de alcance).
- El tracking en segundo plano usa `geolocator` + `Timer`; para producción se
  recomienda migrar a un **Foreground Service** o `flutter_background_geolocation`
  (permisos ya declarados en el Manifest).
