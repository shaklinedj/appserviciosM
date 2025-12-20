# appserviciosM

Monorepo de referencia para un ecosistema de servicios de mujer a mujer con Flutter (iOS, Android y Web) y Firebase.

## Estructura
- `apps/appserviciosm/`: Aplicación Flutter unificada con navegación diferenciada (Admin Web / Cliente / Profesional).
- `firebase/firestore.rules`: Reglas de seguridad para Firestore.
- `functions/`: Cloud Functions en TypeScript con lógica de reparto 85/15 y Stripe Connect.

## Flutter (móvil y web)
- UI responsiva con `LayoutBuilder`: Sidebar para web, `BottomNavigationBar`/`NavigationRail` para móvil/tablet.
- Flujos:
- **Admin (Web)**: Aprobación de documentos, pagos pendientes, gráficas de ingresos (fl_chart).
- **Cliente/Profesional (Mobile)**: Mapa con Google Maps, flujo de reserva y chat en tiempo real (placeholder).
- Dependencias clave declaradas en `apps/appserviciosm/pubspec.yaml`: `firebase_core`, `cloud_firestore`, `firebase_auth`, `google_maps_flutter`, `fl_chart`, `image_picker`, `provider`.
- Configura `apps/appserviciosm/lib/firebase_options.dart` con tus credenciales de Firebase (web, Android e iOS) antes de ejecutar.

### Permisos móviles
- Android: `apps/appserviciosm/android/app/src/main/AndroidManifest.xml` incluye cámara, galería, ubicación y notificaciones.
- iOS: `apps/appserviciosm/ios/Runner/Info.plist` declara `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` y `NSLocationWhenInUseUsageDescription`.

### Ejecución (requiere Flutter instalado)
```bash
cd apps/appserviciosm
flutter pub get
flutter run -d chrome   # Panel web
flutter run -d android  # Móvil
flutter run -d ios      # iOS
```

## Cloud Functions (Stripe Connect 85/15)
- Archivo: `functions/src/index.ts`
- Trigger: `services/{serviceId}` al pasar a `completed` calcula 85% para la profesional y 15% comisión. Realiza `transfer` automático a la cuenta conectada de Stripe (`connectAccountId`).
- Configuración:
```bash
cd functions
npm install
firebase functions:config:set stripe.secret=sk_test_xxx
npm run build && firebase deploy --only functions
```

## Reglas de Firestore
- Profesionales solo leen servicios asignados.
- Clientas solo ven ubicación de la profesional cuando el servicio está activo.
- Solo admin accede a la colección `finances`.

## Hosting Web
- `firebase deploy --only hosting` (usar `apps/appserviciosm/build/web` tras `flutter build web`).
- Se recomienda adquirir dominio en Google Domains o Cloudflare (ej. `www.tuappmujeres.com`) y apuntarlo al Hosting de Firebase.

## Notas de lanzamiento (Diciembre 2025)
- Activar Firebase Hosting para el panel web.
- Configurar Stripe Connect para transferencias automáticas.
- Mantener verificaciones de identidad activando permisos de cámara/galería en producción.
