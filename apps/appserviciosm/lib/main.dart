import 'package:firebase_core/firebase_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AppServiciosM());
}

enum UserRole { admin, client, professional }

class SessionState extends ChangeNotifier {
  UserRole _role = UserRole.client;

  UserRole get role => _role;

  void updateRole(UserRole role) {
    _role = role;
    notifyListeners();
  }
}

class AppServiciosM extends StatelessWidget {
  const AppServiciosM({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionState(),
      child: MaterialApp(
        title: 'Servicios M',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
          useMaterial3: true,
        ),
        home: const RoleAwareHome(),
      ),
    );
  }
}

class RoleAwareHome extends StatelessWidget {
  const RoleAwareHome({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.watch<SessionState>().role;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900 || kIsWeb;
        final child = role == UserRole.admin
            ? AdminDashboard(isWide: isWide)
            : MobileShell(isWide: isWide, role: role);
        return Stack(
          children: [
            child,
            Positioned(
              top: 12,
              right: 12,
              child: Material(
                elevation: 3,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Rol: '),
                      const RoleSwitcher(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key, required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: isWide ? null : const Drawer(child: AdminSidebar()),
      body: SafeArea(
        child: Row(
          children: [
            if (isWide) const AdminSidebar(),
            const VerticalDivider(width: 1),
            const Expanded(
              child: AdminContent(),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      color: Colors.purple.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DrawerHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Panel Administración', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Gestión de documentos'),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.approval),
            title: const Text('Aprobar documentos'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.payments),
            title: const Text('Pagos pendientes'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.insights),
            title: const Text('Métricas de ingresos'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class AdminContent extends StatelessWidget {
  const AdminContent({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Documentos'),
              Tab(text: 'Pagos'),
              Tab(text: 'Crecimiento'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                const DocumentApprovalView(),
                const PendingPaymentsView(),
                RevenueChart(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DocumentApprovalView extends StatelessWidget {
  const DocumentApprovalView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Card(
          child: ListTile(
            leading: Icon(Icons.insert_drive_file_outlined),
            title: Text('Identificación de profesional'),
            subtitle: Text('Verifica foto y documento antes de aprobar.'),
            trailing: Icon(Icons.chevron_right),
          ),
        ),
      ],
    );
  }
}

class PendingPaymentsView extends StatelessWidget {
  const PendingPaymentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final pending = [
      ('Andrea', 220.0),
      ('Lucía', 95.0),
    ];
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final item = pending[index];
        return ListTile(
          leading: const Icon(Icons.account_circle),
          title: Text(item.$1),
          subtitle: const Text('Pago en Stripe Connect'),
          trailing: Text('\$${item.$2.toStringAsFixed(2)}'),
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemCount: pending.length,
    );
  }
}

class RevenueChart extends StatelessWidget {
  RevenueChart({super.key});

  final List<BarChartGroupData> _bars = [
    BarChartGroupData(x: 0, barRods: [BarChartRodData(fromY: 0, toY: 5, color: Colors.purple)]),
    BarChartGroupData(x: 1, barRods: [BarChartRodData(fromY: 0, toY: 7, color: Colors.purple.shade200)]),
    BarChartGroupData(x: 2, barRods: [BarChartRodData(fromY: 0, toY: 9, color: Colors.purple.shade400)]),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          barGroups: _bars,
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) => Text('Mes ${(value + 1).toInt()}'),
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
          ),
        ),
      ),
    );
  }
}

class MobileShell extends StatefulWidget {
  const MobileShell({super.key, required this.isWide, required this.role});

  final bool isWide;
  final UserRole role;

  @override
  State<MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends State<MobileShell> {
  int _index = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const ServiceMapView(),
      IdentityBookingFlow(role: widget.role),
      const RealtimeChatView(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth > 700;
        return Scaffold(
          body: SafeArea(
            child: isTablet
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _index,
                        onDestinationSelected: (value) => setState(() => _index = value),
                        destinations: [
                          const NavigationRailDestination(icon: Icon(Icons.map), label: Text('Mapa')),
                          const NavigationRailDestination(icon: Icon(Icons.assignment), label: Text('Reserva')),
                          const NavigationRailDestination(icon: Icon(Icons.chat), label: Text('Chat')),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: _pages[_index]),
                    ],
                  )
                : _pages[_index],
          ),
          bottomNavigationBar: isTablet
              ? null
              : BottomNavigationBar(
                  currentIndex: _index,
                  onTap: (value) => setState(() => _index = value),
                  items: [
                    const BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Mapa'),
                    const BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Reserva'),
                    const BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
                  ],
                ),
        );
      },
    );
  }
}

class ServiceMapView extends StatefulWidget {
  const ServiceMapView({
    super.key,
    this.initialPosition = const LatLng(-12.0464, -77.0428),
    this.initialZoom = 12,
    this.enableMyLocation = false,
  });

  final LatLng initialPosition;
  final double initialZoom;
  final bool enableMyLocation;

  @override
  State<ServiceMapView> createState() => _ServiceMapViewState();
}

class _ServiceMapViewState extends State<ServiceMapView> {
  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: widget.initialPosition,
        zoom: widget.initialZoom,
      ),
      myLocationEnabled: widget.enableMyLocation,
      markers: {
        const Marker(markerId: MarkerId('pro'), position: LatLng(-12.05, -77.03), infoWindow: InfoWindow(title: 'Profesional')),
      },
    );
  }
}

class IdentityBookingFlow extends StatefulWidget {
  const IdentityBookingFlow({super.key, required this.role});

  final UserRole role;

  @override
  State<IdentityBookingFlow> createState() => _IdentityBookingFlowState();
}

class _IdentityBookingFlowState extends State<IdentityBookingFlow> {
  XFile? _document;

  Future<void> _pickDocument() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.camera);
    if (file != null) {
      setState(() => _document = file);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.verified_user),
          title: Text(widget.role == UserRole.professional ? 'Verificación profesional' : 'Identificación cliente'),
          subtitle: const Text('Sube foto con cámara o galería.'),
          trailing: ElevatedButton.icon(
            onPressed: _pickDocument,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Capturar'),
          ),
        ),
        if (_document != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('Archivo listo para subir: ${_document!.name}'),
          ),
        const SizedBox(height: 12),
        const ListTile(
          leading: Icon(Icons.schedule),
          title: Text('Flujo de reserva'),
          subtitle: Text('Selecciona horario, confirma precio y activa seguimiento.'),
        ),
      ],
    );
  }
}

class RealtimeChatView extends StatelessWidget {
  const RealtimeChatView({super.key});

  @override
  Widget build(BuildContext context) {
    final messages = [
      ('Clienta', 'Hola, ya voy en camino'),
      ('Profesional', 'Perfecto, te espero'),
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return Align(
          alignment: index.isEven ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: index.isEven ? Colors.purple.shade50 : Colors.purple.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(message.$2),
              ],
            ),
          ),
        );
      },
    );
  }
}

class RoleSwitcher extends StatelessWidget {
  const RoleSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    return DropdownButton<UserRole>(
      value: session.role,
      onChanged: (role) {
        if (role != null) session.updateRole(role);
      },
      items: [
        const DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
        const DropdownMenuItem(value: UserRole.client, child: Text('Clienta')),
        const DropdownMenuItem(value: UserRole.professional, child: Text('Profesional')),
      ],
    );
  }
}
