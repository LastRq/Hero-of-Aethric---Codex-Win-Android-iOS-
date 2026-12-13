# Registro de cambios — lastresources-codex

> Siguiendo la idea de un changelog legible. No inferir cambios sin revisar Git/código. Creado: 2026-12-13.

## No publicado

### Añadido
- `.github/workflows/ios.yml`: workflow de GitHub Actions en `macos-latest` para compilar iOS sin firma y empaquetar `LastResources-unsigned.ipa` (2026-12-13).
- `android/app/src/main/res/values/strings.xml` con `widget_description` requerido por `widget_lastresources_info.xml` (2026-12-13).
- Documentación inicial de proyecto en `docs/project/` (2026-12-13).

### Cambiado
- `ios/Runner/Info.plist`: agregadas claves `ITSAppUsesNonExemptEncryption` (`false`) y `LSApplicationQueriesSchemes` (`https`, `http`) tras auditoría iOS (2026-12-13).
- `android/gradle.properties`: agregado `kotlin.incremental=false` para evitar el error de bloqueo de caché incremental de Kotlin en Windows durante `assembleRelease` (2026-12-13).
- `android/app/build.gradle.kts`: habilitado `isCoreLibraryDesugaringEnabled = true` y agregada dependencia `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` requerida por `flutter_local_notifications` (2026-12-13).

### Corregido
- Sin correcciones verificadas aún.

### Eliminado
- Sin eliminaciones verificadas aún.

### Seguridad
- Sin cambios de seguridad verificados aún.

<!-- Para nuevas entradas indicar fecha ISO, alcance y efecto. No convertir esta plantilla en un historial ficticio. -->
