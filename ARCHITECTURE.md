# Architecture Decision Records

## ADR-001: Monorepo Structure with Melos

**Status**: Accepted

**Context**: Need to manage multiple Flutter packages (mobile, web, shared) efficiently.

**Decision**: Use Melos for monorepo management with shared core package.

**Consequences**: 
- Easier dependency management
- Shared code reuse
- Simplified scripts for testing and building

## ADR-002: Firebase as Backend

**Status**: Accepted

**Context**: Need scalable, real-time backend with authentication and storage.

**Decision**: Use Firebase (Firestore, Auth, Storage, Functions, Hosting).

**Consequences**:
- Real-time data sync
- Reduced backend development time
- Vendor lock-in to Google Cloud Platform

## ADR-003: Stripe Connect for Payment Splitting

**Status**: Accepted

**Context**: Need automatic payment splitting between professionals and platform.

**Decision**: Use Stripe Connect with Express accounts for 85/15 split.

**Consequences**:
- Automatic splits handled by Stripe
- PCI compliance managed by Stripe
- Transaction fees apply

## ADR-004: Role-Based Access Control

**Status**: Accepted

**Context**: Need different permission levels for admin, professional, and client.

**Decision**: Implement RBAC in Firestore security rules with role field in user documents.

**Consequences**:
- Secure data access
- Simplified permission checking
- Rules complexity increases with features

## ADR-005: Event-Driven Cloud Functions

**Status**: Accepted

**Context**: Need to react to data changes (bookings, payments, messages).

**Decision**: Use Firestore triggers and HTTPS callable functions for business logic.

**Consequences**:
- Decoupled architecture
- Automatic scaling
- Cold start latency

## ADR-006: Flutter for Cross-Platform

**Status**: Accepted

**Context**: Need mobile (iOS/Android) and web admin panel from single codebase.

**Decision**: Use Flutter for all client applications.

**Consequences**:
- Code sharing between platforms
- Single development team
- Some platform-specific features may be limited

## ADR-007: Real-Time Chat with Firestore

**Status**: Accepted

**Context**: Need real-time messaging between clients and professionals.

**Decision**: Use Firestore real-time listeners for chat functionality.

**Consequences**:
- Simple implementation
- Real-time updates
- Higher Firestore read costs

## ADR-008: Google Maps for Location Services

**Status**: Accepted

**Context**: Need to show services on map and calculate distances.

**Decision**: Use Google Maps Platform for mobile app mapping.

**Consequences**:
- Rich mapping features
- Additional API costs
- Requires API key management
