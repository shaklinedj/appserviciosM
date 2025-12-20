# AppServiciosM - Marketplace Mujer a Mujer

## 📱 Descripción

AppServiciosM es un marketplace Flutter monorepo diseñado para conectar mujeres profesionales con clientas que necesitan servicios. La plataforma ofrece intermediación segura de pagos, chat en tiempo real, geolocalización de servicios, y una arquitectura escalable basada en Firebase.

## 🏗️ Arquitectura del Sistema

### Backend Único Firebase Compartido
- **Firestore**: Base de datos en tiempo real con reglas de seguridad estrictas por rol
- **Cloud Functions**: Arquitectura event-driven para lógica de negocio
- **Firebase Auth**: Autenticación multi-rol (Admin, Professional, Client)
- **Firebase Storage**: Almacenamiento seguro de imágenes
- **Cloud Messaging**: Notificaciones push en tiempo real

### Modelo de Pagos
- **Stripe Connect**: Split automático de pagos
  - 85% para la profesional
  - 15% para la plataforma
- **Payment Intents**: Procesamiento seguro de pagos
- **Express Accounts**: Onboarding rápido para profesionales

### Arquitectura Multirol
1. **Admin**: Control total del sistema, gestión de usuarios, aprobación de profesionales
2. **Professional**: Publicación de servicios, gestión de reservas, chat con clientas
3. **Client**: Búsqueda de servicios, reservas, pagos, chat con profesionales

## 📦 Estructura del Monorepo

```
appserviciosM/
├── packages/
│   ├── mobile/                    # App móvil Flutter
│   │   ├── lib/
│   │   │   ├── main.dart
│   │   │   └── src/
│   │   │       ├── core/
│   │   │       │   ├── routing/   # Navegación
│   │   │       │   └── theme/     # Temas y estilos
│   │   │       └── features/
│   │   │           ├── auth/      # Autenticación
│   │   │           ├── home/      # Vista principal con mapa
│   │   │           ├── bookings/  # Gestión de reservas
│   │   │           ├── chat/      # Chat en tiempo real
│   │   │           └── profile/   # Perfil de usuario
│   │   └── pubspec.yaml
│   │
│   ├── web/                       # Panel web admin
│   │   ├── lib/
│   │   │   ├── main.dart
│   │   │   └── src/
│   │   │       ├── core/
│   │   │       └── features/
│   │   │           ├── dashboard/ # Dashboard principal
│   │   │           ├── users/     # Gestión de usuarios
│   │   │           ├── payments/  # Gestión de pagos
│   │   │           └── metrics/   # Métricas y analytics
│   │   └── pubspec.yaml
│   │
│   └── shared/                    # Paquetes compartidos
│       └── core/
│           ├── lib/
│           │   ├── src/
│           │   │   ├── models/    # Modelos de datos
│           │   │   ├── enums/     # Enumeraciones
│           │   │   └── constants/ # Constantes
│           │   └── appserviciosm_core.dart
│           └── pubspec.yaml
│
├── functions/                     # Cloud Functions
│   ├── src/
│   │   └── index.ts              # Funciones principales
│   ├── package.json
│   └── tsconfig.json
│
├── firebase.json                  # Configuración Firebase
├── firestore.rules               # Reglas de seguridad Firestore
├── firestore.indexes.json        # Índices de Firestore
├── storage.rules                 # Reglas de seguridad Storage
├── .firebaserc                   # Proyectos Firebase
└── melos.yaml                    # Configuración Melos

```

## 🔥 Firebase Configuration

### Firestore Collections

#### `users`
```typescript
{
  id: string;
  email: string;
  name: string;
  role: "admin" | "professional" | "client";
  phoneNumber?: string;
  photoUrl?: string;
  bio?: string;
  address?: string;
  latitude?: number;
  longitude?: number;
  stripeAccountId?: string;      // Professional only
  stripeAccountStatus?: string;  // Professional only
  rating?: number;               // Professional only
  reviewCount?: number;          // Professional only
  status?: string;               // Professional: pending/approved/rejected
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

#### `services`
```typescript
{
  id: string;
  professionalId: string;
  title: string;
  description: string;
  category: string;
  price: number;
  currency: string;
  durationMinutes: number;
  imageUrls: string[];
  address?: string;
  latitude?: number;
  longitude?: number;
  isActive: boolean;
  status: "pending" | "approved" | "rejected";
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

#### `bookings`
```typescript
{
  id: string;
  clientId: string;
  professionalId: string;
  serviceId: string;
  status: "pending" | "confirmed" | "paid" | "inProgress" | "completed" | "cancelled" | "refunded";
  scheduledDate: Timestamp;
  durationMinutes: number;
  price: number;
  currency: string;
  notes?: string;
  address?: string;
  latitude?: number;
  longitude?: number;
  chatId?: string;
  paymentId?: string;
  canReview: boolean;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

#### `payments`
```typescript
{
  id: string;
  bookingId: string;
  clientId: string;
  professionalId: string;
  amount: number;
  platformFee: number;          // 15%
  professionalAmount: number;   // 85%
  currency: string;
  status: "pending" | "processing" | "succeeded" | "failed" | "refunded";
  stripePaymentIntentId?: string;
  failureMessage?: string;
  createdAt: Timestamp;
}
```

#### `chats`
```typescript
{
  id: string;
  bookingId: string;
  participants: string[];
  participantInfo: {
    [userId: string]: {
      role: string;
      unreadCount: number;
    }
  };
  lastMessage?: string;
  lastMessageAt?: Timestamp;
  createdAt: Timestamp;
}
```

#### `messages` (subcollection of chats)
```typescript
{
  id: string;
  chatId: string;
  senderId: string;
  text: string;
  imageUrl?: string;
  type: "text" | "image" | "system";
  createdAt: Timestamp;
}
```

#### `reviews`
```typescript
{
  id: string;
  bookingId: string;
  clientId: string;
  professionalId: string;
  serviceId: string;
  rating: number;  // 1-5
  comment: string;
  status: "pending" | "approved" | "rejected";
  createdAt: Timestamp;
}
```

### Firestore Security Rules

Las reglas de seguridad implementan control de acceso basado en roles:

- **Admins**: Acceso completo a todas las colecciones
- **Professionals**: 
  - Pueden crear y gestionar sus propios servicios
  - Pueden leer y actualizar sus reservas
  - Acceso a chat de sus reservas
- **Clients**: 
  - Pueden crear reservas
  - Pueden leer sus propias reservas
  - Acceso a chat de sus reservas
  - Pueden crear reviews para servicios completados

## 🚀 Cloud Functions

### Payment Functions
- `createConnectAccount`: Crea cuenta Stripe Connect para profesionales
- `processBookingPayment`: Procesa pagos con split automático 85/15
- `handleStripeWebhook`: Maneja webhooks de Stripe

### Booking Functions
- `onBookingStatusChange`: Notificaciones cuando cambia estado de reserva
- `onBookingConfirmed`: Crea chat automáticamente al confirmar reserva

### Chat Functions
- `onMessageCreated`: Actualiza metadata del chat y envía notificaciones

### Analytics Functions
- `aggregateMetrics`: Agrega métricas diarias (usuarios, reservas, ingresos)

### Review Functions
- `onReviewCreated`: Actualiza rating promedio de profesionales

## 📱 Mobile App Features

### Mapa en Tiempo Real
- Visualización de servicios disponibles por ubicación
- Filtros por categoría, precio, distancia
- Markers interactivos con información del servicio

### Sistema de Reservas
- Calendario de disponibilidad
- Confirmación y gestión de estado
- Historial de reservas

### Chat en Tiempo Real
- Mensajes instantáneos entre cliente y profesional
- Soporte para imágenes
- Indicadores de mensajes no leídos
- Notificaciones push

### Pagos Integrados
- Integración con Stripe
- Métodos de pago guardados
- Historial de transacciones
- Recibos automáticos

## 💻 Web Admin Panel Features

### Dashboard
- Métricas en tiempo real
- KPIs principales (usuarios, reservas, ingresos)
- Gráficos de tendencias

### Gestión de Usuarios
- Listado completo de usuarios
- Aprobación de profesionales
- Gestión de roles y permisos
- Suspensión/activación de cuentas

### Gestión de Pagos
- Historial completo de transacciones
- Seguimiento de split de pagos
- Reportes de ingresos de plataforma
- Exportación de datos

### Métricas y Analytics
- Usuarios activos
- Tasa de conversión
- Ingresos por periodo
- Servicios más populares
- Ratings y reviews

## 🛠️ Setup Instructions

### Prerequisites
- Node.js 18+
- Flutter 3.10+
- Firebase CLI
- Melos (para gestión de monorepo)

### Installation

1. **Clone el repositorio**
```bash
git clone https://github.com/shaklinedj/appserviciosM.git
cd appserviciosM
```

2. **Configure Firebase**
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Create a new Firebase project
firebase projects:create appserviciosm

# Select the project
firebase use appserviciosm
```

3. **Configure Flutter Firebase**
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for Flutter apps
cd packages/mobile
flutterfire configure

cd ../web
flutterfire configure
```

4. **Setup Stripe**
- Crear cuenta en [Stripe](https://stripe.com)
- Habilitar Stripe Connect
- Configurar webhooks
- Agregar claves a Firebase Config:
```bash
firebase functions:config:set stripe.secret_key="sk_test_..."
firebase functions:config:set stripe.webhook_secret="whsec_..."
```

5. **Install Dependencies**
```bash
# Install Melos
dart pub global activate melos

# Bootstrap monorepo
melos bootstrap

# Install Cloud Functions dependencies
cd functions
npm install
```

6. **Deploy Firestore Rules**
```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only storage
```

7. **Deploy Cloud Functions**
```bash
firebase deploy --only functions
```

### Development

**Run Mobile App**
```bash
cd packages/mobile
flutter run
```

**Run Web App**
```bash
cd packages/web
flutter run -d chrome
```

**Work with Functions locally**
```bash
cd functions
npm run serve
```

## 🔒 Security Features

### Firestore Rules
- Control de acceso basado en roles estricto
- Validación de datos en escritura
- Prevención de escalada de privilegios

### Storage Rules
- Límites de tamaño de archivo (5MB)
- Validación de tipos de archivo
- Control de acceso por usuario

### Payment Security
- PCI compliance vía Stripe
- No se almacenan datos de tarjetas
- Split automático de pagos

### Authentication
- Firebase Authentication
- Verificación de email
- Password reset flow

## 📊 Escalabilidad

### Database Design
- Índices optimizados para queries frecuentes
- Denormalización estratégica para lectura rápida
- Paginación en todas las listas

### Cloud Functions
- Event-driven architecture
- Idempotencia en funciones críticas
- Retry logic con backoff exponencial

### Frontend
- Lazy loading de imágenes
- Paginación infinita
- Caché local con Firestore

## 🧪 Testing

```bash
# Run all tests
melos test

# Run mobile tests
cd packages/mobile
flutter test

# Run web tests
cd packages/web
flutter test

# Test Cloud Functions
cd functions
npm test
```

## 📦 Deployment

### Mobile Deployment

**Android**
```bash
cd packages/mobile
flutter build apk --release
flutter build appbundle --release
```

**iOS**
```bash
cd packages/mobile
flutter build ios --release
```

### Web Deployment
```bash
cd packages/web
flutter build web --release
firebase deploy --only hosting
```

### Functions Deployment
```bash
firebase deploy --only functions
```

## 🤝 Contributing

Las contribuciones son bienvenidas. Por favor:
1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 License

Este proyecto está bajo la licencia MIT.

## 👥 Authors

- Shakline DJ - Initial work

## 🙏 Acknowledgments

- Firebase por la infraestructura backend
- Stripe por el procesamiento de pagos
- Flutter por el framework multiplataforma