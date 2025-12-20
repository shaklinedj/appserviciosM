# AppServiciosM - Marketplace Mujer a Mujer

## Guía de Configuración Rápida

### 1. Configurar Firebase Project

```bash
# 1. Crear proyecto en Firebase Console (https://console.firebase.google.com)
#    - Nombre: appserviciosm
#    - Habilitar Authentication (Email/Password)
#    - Crear base de datos Firestore
#    - Crear Storage bucket

# 2. Instalar Firebase CLI
npm install -g firebase-tools

# 3. Login
firebase login

# 4. Inicializar proyecto
firebase init
# Seleccionar:
# - Firestore
# - Functions
# - Hosting
# - Storage

# 5. Seleccionar proyecto existente o crear uno nuevo
```

### 2. Configurar Stripe Connect

```bash
# 1. Crear cuenta en https://stripe.com
# 2. Habilitar Stripe Connect en Dashboard
# 3. Configurar settings de Connect:
#    - Type: Express
#    - Business Type: Individual
#    - Capabilities: Payments, Transfers

# 4. Obtener API keys (Dashboard > Developers > API keys)
#    - Publishable key: pk_test_...
#    - Secret key: sk_test_...

# 5. Configurar webhook endpoint
#    URL: https://us-central1-appserviciosm.cloudfunctions.net/handleStripeWebhook
#    Events: payment_intent.succeeded, payment_intent.payment_failed

# 6. Guardar keys en Firebase Config
firebase functions:config:set \
  stripe.secret_key="sk_test_..." \
  stripe.publishable_key="pk_test_..." \
  stripe.webhook_secret="whsec_..."
```

### 3. Configurar Flutter Apps

```bash
# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurar Mobile App
cd packages/mobile
flutterfire configure --project=appserviciosm
# Esto genera firebase_options.dart con las credenciales

# Configurar Web App
cd ../web
flutterfire configure --project=appserviciosm --platforms=web
```

### 4. Setup Desarrollo Local

```bash
# Install Melos
dart pub global activate melos

# Bootstrap todos los packages
melos bootstrap

# Instalar dependencias de Functions
cd functions
npm install
cd ..
```

### 5. Deploy Inicial

```bash
# Deploy Firestore rules y indexes
firebase deploy --only firestore

# Deploy Storage rules
firebase deploy --only storage

# Deploy Functions
cd functions
npm run build
cd ..
firebase deploy --only functions

# Deploy Web Hosting (opcional)
cd packages/web
flutter build web --release
cd ../..
firebase deploy --only hosting
```

### 6. Crear Usuario Admin Inicial

```javascript
// Ejecutar en Firebase Console > Firestore
// 1. Crear usuario en Authentication con email/password
// 2. Copiar UID del usuario
// 3. Crear documento en collection 'users':

{
  id: "USER_UID_HERE",
  email: "admin@appserviciosm.com",
  name: "Admin",
  role: "admin",
  createdAt: firebase.firestore.Timestamp.now(),
  updatedAt: firebase.firestore.Timestamp.now()
}
```

### 7. Ejecutar Apps en Desarrollo

```bash
# Terminal 1 - Mobile App
cd packages/mobile
flutter run

# Terminal 2 - Web App
cd packages/web
flutter run -d chrome

# Terminal 3 - Functions Emulator (opcional)
cd functions
npm run serve
```

## Variables de Entorno Necesarias

### Firebase Functions Config
```bash
firebase functions:config:set \
  stripe.secret_key="sk_test_..." \
  stripe.publishable_key="pk_test_..." \
  stripe.webhook_secret="whsec_..."
```

### Mobile App (android/local.properties)
```properties
flutter.sdk=/path/to/flutter/sdk
```

### Web App Environment
No requiere variables adicionales - todo en firebase_options.dart

## Troubleshooting

### Error: Firebase not initialized
```bash
# Asegurarse de ejecutar flutterfire configure
cd packages/mobile
flutterfire configure
```

### Error: Stripe keys not found
```bash
# Verificar config de functions
firebase functions:config:get

# Si está vacío, configurar nuevamente
firebase functions:config:set stripe.secret_key="sk_test_..."
```

### Error: Firestore permission denied
```bash
# Verificar que las reglas están desplegadas
firebase deploy --only firestore:rules

# Verificar que el usuario tiene el rol correcto en Firestore
```

### Error: Function deployment fails
```bash
# Verificar versión de Node
node --version  # Debe ser 18+

# Limpiar y rebuild
cd functions
rm -rf node_modules
npm install
npm run build
firebase deploy --only functions
```

## Siguientes Pasos

1. ✅ Configurar Firebase Project
2. ✅ Configurar Stripe Connect
3. ✅ Deploy Firestore Rules
4. ✅ Deploy Cloud Functions
5. ✅ Crear usuario admin inicial
6. 🔄 Probar flujo completo:
   - Registro de profesional
   - Aprobación por admin
   - Publicación de servicio
   - Creación de reserva por cliente
   - Proceso de pago
   - Chat en tiempo real
7. 🔄 Configurar notificaciones push (FCM)
8. 🔄 Deploy a producción

## Recursos

- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Documentation](https://docs.flutter.dev)
- [Stripe Connect Guide](https://stripe.com/docs/connect)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started)
