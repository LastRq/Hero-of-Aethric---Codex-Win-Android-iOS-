# AI Context Handoff — lastresources-codex

> Corte de contexto: 2026-12-13. Estado: **Pendiente de verificar contra código y Git**. No asumir que las secciones incompletas son hechos.

## Qué es este proyecto
- Objetivo y alcance: `last_resources` — Orna Guild Material Forecast, Celestial Towers & Codex (Flutter multiplataforma: Windows, Android, iOS).
- Usuarios o consumidores principales: Jugadores de Orna / Hero of Aethric.
- Estado general: Primer APK release generado tras configurar Flutter SDK y corregir build Android.

## Cómo orientarse en el repositorio
- Raíz y directorios principales: `lib/`, `test/`, `android/`, `ios/`, `windows/`, `assets/`, `tools/`, `docs/project/`.
- Puntos de entrada: `pubspec.yaml`, `lib/`, `android/app/build.gradle.kts`.
- Módulos y dependencias relevantes: Consultar `ARCHITECTURE.md` (pendiente de detallar).

## Puesta en marcha (comandos **comprobados**)
- Instalación: `flutter pub get` (Flutter `3.50.3`, Dart `^3.10.0`; requiere Modo de desarrollador en Windows para symlinks).
- Inicio: No comprobado en ejecución.
- Tests: No ejecutado (`flutter test` pendiente).
- Build: `flutter build apk` → genera `build\app\outputs\flutter-apk\app-release.apk` (95.8 MB). Para iOS: `.github/workflows/ios.yml` (`flutter build ios --release --no-codesign` en `macos-latest`).

## Trabajo más reciente
- Último cambio funcional identificado: Auditoría iOS (`Info.plist`), creación de `.github/workflows/ios.yml` y ajustes Android para APK release.
- Decisiones vigentes: Consultar `DECISIONS.md`.
- Estado actual y bloqueos: Consultar `PROJECT_STATE.md`.
- Resultados de pruebas: Consultar `TEST_REPORT.md`.

## Riesgos y precauciones
- Riesgos conocidos: Revisar `SECURITY.md` y `THREAT_MODEL.md`.
- Cambios que requieren revisión adicional: Pendiente de verificar.

## Próxima acción recomendada
1. Inspeccionar Git, código y pruebas reales.
2. Completar hechos pendientes con referencias comprobables.
3. Continuar desde `ROADMAP.md` y `PROJECT_STATE.md`.

## Mapa de documentación
`ARCHITECTURE.md` · `CHANGELOG.md` · `DECISIONS.md` · `DOMAIN_MODEL.md` · `PROJECT_STATE.md` · `ROADMAP.md` · `SECURITY.md` · `TECHNOLOGY_CHOICE.md` · `TEST_PLAN.md` · `TEST_REPORT.md` · `THREAT_MODEL.md`.
