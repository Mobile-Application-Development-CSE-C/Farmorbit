import 'package:flutter/material.dart';
import 'models/booking_model.dart';
import 'models/machinery_model.dart';
import 'models/notification_model.dart';
import 'models/user_model.dart';
import 'screens/background_processing_panel.dart';
import 'screens/delivery_tracking_screen.dart';
import 'screens/farm_map_widget.dart';
import 'screens/gps_location_screen.dart';
import 'screens/nearby_machinery_screen.dart';
import 'screens/notifications_panel.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/booking_service.dart';
import 'services/local_notification_manager.dart';
import 'services/location_service.dart';
import 'services/machinery_service.dart';
import 'services/notification_service.dart';
import 'package:latlong2/latlong.dart';

const Color forest = Color(0xFF183D2A);
const Color green = Color(0xFF245C3A);
const Color cream = Color(0xFFF7F8F2);
const Color paleGreen = Color(0xFFEAF1E7);
const Color gold = Color(0xFFE6A83B);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LocalNotificationManager.init();
  runApp(const FarmOrbitApp());
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'confirmed':
      return green;
    case 'completed':
      return const Color(0xFF1F6E8C);
    case 'rejected':
    case 'cancelled':
      return Colors.red.shade700;
    default:
      return Colors.orange.shade800;
  }
}

Color _statusBgColor(String status) {
  switch (status.toLowerCase()) {
    case 'confirmed':
      return paleGreen;
    case 'completed':
      return const Color(0xFFE0F2F7);
    case 'rejected':
    case 'cancelled':
      return const Color(0xFFFCE8E6);
    default:
      return const Color(0xFFFFF3E0);
  }
}

void _showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red.shade700 : forest,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2.3, color: Colors.white),
      );
}

class FarmOrbitApp extends StatelessWidget {
  const FarmOrbitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FarmOrbit',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        appBarTheme: const AppBarTheme(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E8DE)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: green, width: 1.5),
          ),
        ),
      ),
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  @override
  void initState() {
    super.initState();
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    final user = await AuthService.restoreSession();
    if (!mounted || user == null) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
            user.isFarmer ? const DashboardPage() : const OwnerDashboardPage(),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandHeader(),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: forest,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SMART AGRICULTURE PLATFORM',
                      style: TextStyle(
                        color: Color(0xFFD9E9DC),
                        letterSpacing: 1.1,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Grow More.\nShare Smarter.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 35,
                        height: 1.15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Access the right farming machinery at the right time. Connect with equipment owners and make every farming season productive.',
                      style: TextStyle(color: Color(0xFFD9E9DC), height: 1.6),
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: Icon(Icons.agriculture, size: 105, color: gold),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: forest,
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        ),
                        child: const Text(
                          'Get Started  →',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Why FarmOrbit?',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: forest,
                ),
              ),
              const SizedBox(height: 14),
              const FeatureCard(
                icon: Icons.agriculture,
                title: 'Smart Machinery Sharing',
                description: 'Discover farming equipment available for rent.',
              ),
              const FeatureCard(
                icon: Icons.currency_rupee,
                title: 'Affordable Rentals',
                description: 'Reduce equipment costs with flexible rentals.',
              ),
              const FeatureCard(
                icon: Icons.calendar_month,
                title: 'Easy Booking',
                description: 'Plan and manage your machinery bookings.',
              ),
              const SizedBox(height: 18),
              const Center(
                child: Text(
                  'Empowering Farmers. Growing Together. 🌱',
                  style: TextStyle(color: Color(0xFF55715B)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: green,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.agriculture, color: Colors.white, size: 27),
        ),
        const SizedBox(width: 10),
        const Text(
          'FarmOrbit',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: green,
          ),
        ),
      ]);
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE6EBDD)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: paleGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: green, size: 25),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: forest,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ]),
      );
}

class LoginPage extends StatefulWidget {
  final String initialRole;
  const LoginPage({super.key, this.initialRole = 'Farmer'});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late String _role;
  bool _obscure = true;
  bool _remember = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await AuthService.login(
        email: _email.text.trim(),
        password: _password.text,
        expectedRole: _role == 'Farmer' ? 'farmer' : 'owner',
        rememberMe: _remember,
      );
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
      return;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
    if (!mounted) return;
    _showSnack(context, 'Welcome back, ${AuthService.currentUser?.fullName ?? _role}!');
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _role == 'Farmer' ? const DashboardPage() : const OwnerDashboardPage(),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(23),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                const Center(
                  child: Icon(Icons.agriculture, size: 58, color: green),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'Welcome Back!',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: forest,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                const Center(
                  child: Text(
                    'Login to continue your FarmOrbit journey',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 30),
                const Text('I am a', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _roleChoice('Farmer', Icons.person)),
                  const SizedBox(width: 12),
                  Expanded(child: _roleChoice('Owner', Icons.agriculture)),
                ]),
                const SizedBox(height: 22),
                const Text('Email Address'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Enter your email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) {
                    if (v == null ||
                        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(v.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                const Text('Password'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.length < 6) {
                      return 'Password must contain at least 6 characters';
                    }
                    return null;
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _remember,
                  onChanged: (v) => setState(() => _remember = v ?? false),
                  title: const Text(
                    'Remember me',
                    style: TextStyle(fontSize: 13),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: green,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: forest),
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading ? const _ButtonSpinner() : const Text('Login'),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text("Don't have an account? "),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RegisterPage(initialRole: _role),
                          ),
                        ),
                        child: const Text(
                          'Register',
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleChoice(String role, IconData icon) {
    final selected = _role == role;
    return InkWell(
      onTap: () => setState(() => _role = role),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected ? paleGreen : Colors.white,
          border: Border.all(
            color: selected ? green : Colors.black12,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          Icon(icon, color: green),
          const SizedBox(height: 5),
          Text(
            role,
            style: const TextStyle(fontWeight: FontWeight.bold, color: forest),
          ),
        ]),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  final String initialRole;
  const RegisterPage({super.key, this.initialRole = 'Farmer'});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  late String _role;
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await AuthService.register(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        role: _role == 'Farmer' ? 'farmer' : 'owner',
        phoneNumber: _phone.text.trim(),
        location: _location.text.trim(),
      );
      if (!mounted) return;
      _showSnack(context, 'Account created. You can now log in.');
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Create Account')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(23),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Join FarmOrbit 🌱',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: forest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your account and start growing together.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 25),
                  const Text('Full Name'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(
                      hintText: 'Enter your full name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 2) {
                        return 'Enter your full name (at least 2 characters)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 17),
                  const Text('Email Address'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Enter your email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) => v == null ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(v.trim())
                        ? 'Enter a valid email'
                        : null,
                  ),
                  const SizedBox(height: 17),
                  const Text('Choose Account Type'),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    initialValue: _role,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.agriculture),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Farmer', child: Text('Farmer')),
                      DropdownMenuItem(
                        value: 'Owner',
                        child: Text('Machinery Owner'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _role = v);
                    },
                  ),
                  const SizedBox(height: 17),
                  const Text('Phone Number (optional)'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: 'Enter your phone number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 17),
                  const Text('Location (optional)'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _location,
                    decoration: const InputDecoration(
                      hintText: 'Enter your village / area',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 17),
                  const Text('Password'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _password,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      hintText: 'Create a password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => v == null || v.length < 6
                        ? 'Password must contain at least 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: forest),
                      onPressed: _isLoading ? null : _register,
                      child: _isLoading
                          ? const _ButtonSpinner()
                          : const Text('Create Account'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

// ============================================================================
// FARMER DASHBOARD
// ============================================================================
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selected = 0;
  String _category = 'All';
  String _query = '';
  List<MachineryModel> _machines = [];
  List<BookingModel> _bookings = [];
  int _unreadNotifications = 0;
  bool _loadingMachinery = true;
  String? _machineryError;

  final List<String> _menu = const [
    'Overview',
    'Find Machinery',
    'Smart Recommendation',
    'My Bookings',
    'Group Rental',
    'Find Operators',
    'Transport Coordination',
    'Cost Estimator',
    'Notifications',
    'My Profile',
    'Background Processing',
    'GPS Location',
    'Nearby Machinery',
  ];

  static const List<IconData> _farmerIcons = [
    Icons.dashboard_outlined,
    Icons.agriculture,
    Icons.auto_awesome,
    Icons.calendar_month,
    Icons.groups_outlined,
    Icons.person_search,
    Icons.local_shipping_outlined,
    Icons.calculate_outlined,
    Icons.notifications_none,
    Icons.person_outline,
    Icons.memory_rounded,
    Icons.location_on_outlined,
    Icons.near_me_outlined,
  ];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait([
      _loadMachinery(),
      _loadBookings(),
      _loadUnreadNotifications(),
    ]);
  }

  Future<void> _loadUnreadNotifications() async {
    try {
      final feed = await NotificationService.getMine();
      if (!mounted) return;
      setState(() => _unreadNotifications = feed.unreadCount);
    } on ApiException {
      // Keep last known count on transient failure.
    }
  }

  Future<void> _loadMachinery({String? category, String? search}) async {
    setState(() {
      _loadingMachinery = true;
      _machineryError = null;
    });
    try {
      final records = await MachineryService.getAvailable(
        category: category,
        search: search,
      );
      if (!mounted) return;
      setState(() {
        _machines = records;
        _loadingMachinery = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _machineryError = error.message;
        _loadingMachinery = false;
      });
    }
  }

  Future<void> _loadBookings() async {
    try {
      final records = await BookingService.getMine();
      if (!mounted) return;
      setState(() {
        _bookings = records;
      });
    } on ApiException {
      // Errors are surfaced inside the Bookings panel.
    }
  }

  Future<void> _openDetails(MachineryModel machine) async {
    final booked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MachineryDetailPage(machine: machine),
      ),
    );
    if (booked == true && mounted) {
      await Future.wait([_loadBookings(), _loadUnreadNotifications()]);
      setState(() => _selected = 3);
    }
  }

  int get _notificationCount => _unreadNotifications;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Farmer • ${_menu[_selected]}'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => setState(() => _selected = 8),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none),
                if (_notificationCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: gold,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$_notificationCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: forest,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _buildPage(),
    );
  }

  Widget _buildDrawer() {
    final user = AuthService.currentUser;
    return Drawer(
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 22),
          color: forest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: green, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                user?.fullName.isNotEmpty == true
                    ? user!.fullName
                    : 'Farmer Account',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (user != null && user.email.isNotEmpty)
                Text(
                  user.email,
                  style: const TextStyle(
                    color: Color(0xFFD9E9DC),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _menu.length,
            itemBuilder: (context, i) => ListTile(
              leading: Icon(
                _farmerIcons[i],
                color: _selected == i ? green : Colors.black54,
              ),
              title: Text(
                _menu[i],
                style: TextStyle(
                  fontWeight:
                      _selected == i ? FontWeight.bold : FontWeight.normal,
                  color: _selected == i ? green : Colors.black87,
                ),
              ),
              selected: _selected == i,
              selectedTileColor: paleGreen,
              onTap: () {
                setState(() => _selected = i);
                Navigator.pop(context);
              },
            ),
          ),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () async {
            await AuthService.logout();
            if (!mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LandingPage()),
              (_) => false,
            );
          },
        ),
      ]),
    );
  }

  Widget _buildPage() {
    switch (_selected) {
      case 0:
        return _overview();
      case 1:
        return _machineryPage();
      case 2:
        return _InputRecommendation(
          machines: _machines,
          loading: _loadingMachinery,
          onSelectMachine: _openDetails,
          onRefresh: _loadMachinery,
        );
      case 3:
        return _BookingPanel(
          isOwner: false,
          onChanged: () async {
            await Future.wait([_loadBookings(), _loadUnreadNotifications()]);
          },
        );
      case 4:
        return _groupRentalPage();
      case 5:
        return _operatorsPage();
      case 6:
        return _transportPage();
      case 7:
        return _CostEstimator(machines: _machines);
      case 8:
        return NotificationsPanel(
          onUnreadCountChanged: (count) {
            if (mounted) setState(() => _unreadNotifications = count);
          },
          onOpenNotification: _handleNotificationTap,
        );
      case 9:
        return _ProfilePage(onProfileUpdated: () => setState(() {}));
      case 10:
        return BackgroundProcessingPanel(
          liveMachinery: _machines,
          liveBookings: _bookings,
        );
      case 11:
        return GpsLocationPanel(
          onLocationSaved: () => setState(() {}),
        );
      default:
        return NearbyMachineryPanel(
          onSelectMachine: _openDetails,
        );
    }
  }

  Widget _overview() {
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [forest, green]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, Farmer! 🌱',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'What does your farm need today?',
                  style: TextStyle(color: Color(0xFFD9E9DC)),
                ),
                SizedBox(height: 18),
                Row(children: [
                  Icon(Icons.agriculture, color: gold, size: 42),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Find suitable machinery, compare rental costs and plan your farm work.',
                      style: TextStyle(color: Colors.white, height: 1.4),
                    ),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _quickAction('Find Machinery', Icons.agriculture, 1),
              _quickAction('Smart Match', Icons.auto_awesome, 2),
              _quickAction('My Bookings', Icons.calendar_month, 3),
              _quickAction('Group Rental', Icons.groups, 4),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Popular Machinery',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
          const SizedBox(height: 10),
          if (_loadingMachinery)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_machineryError != null)
            _loadError(_machineryError!, _loadMachinery)
          else if (_machines.isEmpty)
            const Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'No machinery is currently listed. Check back later.',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            )
          else
            ..._machines.take(3).map(_machineCard),
          const SizedBox(height: 10),
          const Text(
            'FarmOrbit helps farmers access equipment without the high cost of ownership.',
            style: TextStyle(color: Colors.black54, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(String title, IconData icon, int page) => InkWell(
        onTap: () => setState(() => _selected = page),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE5EBDD)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: green, size: 28),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: forest,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _machineryPage() {
    final filtered = _machines.where((m) {
      final categoryMatch = _category == 'All' || m.category == _category;
      final q = _query.trim().toLowerCase();
      final searchMatch = q.isEmpty ||
          m.name.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q) ||
          m.location.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q);
      return categoryMatch && searchMatch;
    }).toList();
    final categories = <String>{
      'All',
      'Tractor',
      'Harvester',
      'Tillage',
      'Spraying',
      ..._machines.map((item) => item.category),
    }.toList();

    return RefreshIndicator(
      onRefresh: () => _loadMachinery(),
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Find the right equipment',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Search available machinery from MongoDB listings and compare daily rates.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 18),
          TextField(
            decoration: InputDecoration(
              hintText: 'Search by name, description, or location...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _query = ''),
                    )
                  : null,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: categories
                .map(
                  (c) => ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    selectedColor: const Color(0xFFDCE9D9),
                    onSelected: (_) => setState(() => _category = c),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          if (_loadingMachinery)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_machineryError != null)
            _loadError(_machineryError!, _loadMachinery)
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.all(25),
              child: Center(
                child: Column(children: [
                  const Icon(Icons.search_off, size: 42, color: Colors.black38),
                  const SizedBox(height: 8),
                  const Text('No machinery found. Try another search.'),
                  if (_category != 'All' || _query.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() {
                        _category = 'All';
                        _query = '';
                      }),
                      child: const Text('Clear filters'),
                    ),
                ]),
              ),
            )
          else
            ...filtered.map(_machineCard),
        ],
      ),
    );
  }

  Widget _machineCard(MachineryModel machine) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: const BorderSide(color: Color(0xFFE6EBDD)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => _openDetails(machine),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(machine.icon, color: green, size: 30),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      machine.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: forest,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${machine.category} • ${machine.location}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    if (machine.description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        machine.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      '₹${machine.pricePerDay.toStringAsFixed(0)} / day',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _openDetails(machine),
                child: const Text('View'),
              ),
            ]),
          ),
        ),
      );

  Widget _groupRentalPage() => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _sectionIntro(
            Icons.groups,
            'Group Rental Coordination',
            'Split rental costs on high-value machinery like harvesters and tractors with nearby farmers.',
          ),
          const SizedBox(height: 14),
          const Text(
            'Available Machinery for Shared Booking',
            style: TextStyle(fontWeight: FontWeight.bold, color: forest, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (_machines.isEmpty)
            const Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No available machinery listed yet.'),
              ),
            )
          else
            ..._machines.map(
              (m) => Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: paleGreen,
                    child: Icon(m.icon, color: green),
                  ),
                  title: Text(m.name),
                  subtitle: Text(
                    '₹${m.pricePerDay.toStringAsFixed(0)}/day • Est. ₹${(m.pricePerDay / 2).toStringAsFixed(0)} each (2 farmers) or ₹${(m.pricePerDay / 3).toStringAsFixed(0)} (3 farmers)',
                  ),
                  trailing: OutlinedButton(
                    onPressed: () => _openDetails(m),
                    child: const Text('Book'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          const Card(
            color: paleGreen,
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Tip: Mention co-renters in booking notes when submitting a request. Dedicated multi-farmer split-billing is planned as a future backend module.',
                style: TextStyle(color: forest, fontSize: 12),
              ),
            ),
          ),
        ],
      );

  Widget _operatorsPage() {
    final operatorBookings =
        _bookings.where((b) => b.operatorRequested).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _sectionIntro(
          Icons.person_search,
          'Agricultural Operator Requests',
          'Request a trained operator while booking machinery. Owners review operator requests together with your booking.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Your Bookings With Operator Requested',
          style: TextStyle(fontWeight: FontWeight.bold, color: forest, fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (operatorBookings.isEmpty)
          const Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'None of your bookings request an operator yet. Toggle "Request operator" when booking machinery.',
              ),
            ),
          )
        else
          ...operatorBookings.map(
            (b) => Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: paleGreen,
                  child: Icon(Icons.engineering, color: green),
                ),
                title: Text(b.machineryName),
                subtitle: Text(
                  '${_formatDate(b.startDate)} to ${_formatDate(b.endDate)} • ${b.status.toUpperCase()}',
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Card(
          color: paleGreen,
          elevation: 0,
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Note: A standalone operator directory is not yet stored in MongoDB. Operator requests are saved directly on each booking document.',
              style: TextStyle(color: forest, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _transportPage() {
    final transportBookings =
        _bookings.where((b) => b.transportRequested).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _sectionIntro(
          Icons.local_shipping,
          'Transport Coordination',
          'Request pickup or delivery assistance when booking equipment. Locations shown below come from live MongoDB listings.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Your Bookings With Transport Requested',
          style: TextStyle(fontWeight: FontWeight.bold, color: forest, fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (transportBookings.isEmpty)
          const Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'None of your bookings request transport yet. Toggle "Request transport" on the Machinery Details screen.',
              ),
            ),
          )
        else
          ...transportBookings.map(
            (b) => Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: paleGreen,
                  child: Icon(Icons.local_shipping, color: green),
                ),
                title: Text(b.machineryName),
                subtitle: Text(
                  'Location: ${b.machineryLocation.isEmpty ? 'Owner specified' : b.machineryLocation}\n${_formatDate(b.startDate)} to ${_formatDate(b.endDate)} • ${b.status.toUpperCase()}',
                ),
                isThreeLine: true,
              ),
            ),
          ),
      ],
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    if (notification.isBookingRelated) {
      setState(() => _selected = 3);
      return;
    }
    if (notification.isMachineryRelated) {
      final targetId = notification.relatedMachineryId;
      if (targetId != null && targetId.isNotEmpty) {
        final match = _machines.where((m) => m.id == targetId);
        if (match.isNotEmpty) {
          _openDetails(match.first);
          return;
        }
      }
      setState(() => _selected = 1);
    }
  }

  Widget _sectionIntro(IconData icon, String title, String description) =>
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE6EBDD)),
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: paleGreen,
            child: Icon(icon, color: green, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: forest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
        ]),
      );

  Widget _loadError(String message, Future<void> Function() retry) => Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
          TextButton.icon(
            onPressed: () => retry(),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      );
}

// ============================================================================
// MACHINERY DETAIL & BOOKING SCREEN
// ============================================================================
class MachineryDetailPage extends StatefulWidget {
  final MachineryModel machine;
  const MachineryDetailPage({super.key, required this.machine});

  @override
  State<MachineryDetailPage> createState() => _MachineryDetailPageState();
}

class _MachineryDetailPageState extends State<MachineryDetailPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  bool _operatorRequested = false;
  bool _transportRequested = false;
  final _notes = TextEditingController();
  final _destLat = TextEditingController();
  final _destLng = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final saved = AuthService.currentUser?.locationCoords;
    if (saved != null && saved.isValid) {
      _destLat.text = saved.latitude!.toStringAsFixed(6);
      _destLng.text = saved.longitude!.toStringAsFixed(6);
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    _destLat.dispose();
    _destLng.dispose();
    super.dispose();
  }

  int get _days {
    if (_startDate == null || _endDate == null) return 0;
    final diff = _endDate!.difference(_startDate!).inDays;
    return diff < 1 ? 1 : diff;
  }

  double get _baseTotal => _days * widget.machine.pricePerDay;

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
      helpText: 'Select rental start date',
    );
    if (picked == null) return;
    setState(() {
      _startDate = picked;
      if (_endDate == null || !_endDate!.isAfter(picked)) {
        _endDate = picked.add(const Duration(days: 1));
      }
    });
  }

  Future<void> _pickEnd() async {
    if (_startDate == null) {
      await _pickStart();
      if (_startDate == null || !mounted) return;
    }
    final minEnd = _startDate!.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate != null && _endDate!.isAfter(_startDate!)
          ? _endDate!
          : minEnd,
      firstDate: minEnd,
      lastDate: DateTime(_startDate!.year + 2),
      helpText: 'Select rental end date',
    );
    if (picked == null) return;
    setState(() => _endDate = picked);
  }

  Future<void> _submitBooking() async {
    if (_startDate == null || _endDate == null) {
      _showSnack(
        context,
        'Please select both start and end dates.',
        isError: true,
      );
      return;
    }
    final rawLat = _destLat.text.trim();
    final rawLng = _destLng.text.trim();
    double? destLat;
    double? destLng;
    if (rawLat.isNotEmpty || rawLng.isNotEmpty) {
      destLat = double.tryParse(rawLat);
      destLng = double.tryParse(rawLng);
      if (destLat == null ||
          destLng == null ||
          destLat < -90 ||
          destLat > 90 ||
          destLng < -180 ||
          destLng > 180) {
        _showSnack(
          context,
          'Enter valid delivery destination coordinates or leave both blank.',
          isError: true,
        );
        return;
      }
    }
    setState(() => _submitting = true);
    try {
      await BookingService.create(
        machineryId: widget.machine.id,
        startDate: _startDate!,
        endDate: _endDate!,
        operatorRequested: _operatorRequested,
        transportRequested: _transportRequested,
        notes: _notes.text.trim(),
        destinationLatitude: destLat,
        destinationLongitude: destLng,
      );
      if (!mounted) return;
      await LocalNotificationManager.show(
        title: 'Booking Request Submitted',
        body: 'Request sent for ${widget.machine.name}. You will be notified once the owner responds.',
        payload: 'booking_created',
      );
      if (!mounted) return;
      _showSnack(context, 'Booking request sent to the machinery owner.');
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.machine;
    return Scaffold(
      appBar: AppBar(title: Text(m.name)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: forest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(m.icon, size: 42, color: gold),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m.category} • ${m.location}',
                          style: const TextStyle(color: Color(0xFFD9E9DC)),
                        ),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${m.pricePerDay.toStringAsFixed(0)} / day',
                      style: const TextStyle(
                        color: gold,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Chip(
                      backgroundColor: m.availability
                          ? const Color(0xFFDCE9D9)
                          : Colors.orange.shade100,
                      label: Text(
                        m.availability ? 'AVAILABLE' : 'UNAVAILABLE',
                        style: TextStyle(
                          color: m.availability ? forest : Colors.orange.shade900,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE6EBDD)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: forest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    m.description.isEmpty
                        ? 'No additional description provided.'
                        : m.description,
                    style: const TextStyle(color: Colors.black87, height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    const Icon(Icons.location_on_outlined, size: 18, color: green),
                    const SizedBox(width: 6),
                    Text('Location: ${m.location}'),
                  ]),
                  if (m.ownerName.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.person_outline, size: 18, color: green),
                      const SizedBox(width: 6),
                      Text(
                        'Owner: ${m.ownerName}${m.ownerLocation.isNotEmpty ? ' (${m.ownerLocation})' : ''}',
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE6EBDD)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Book This Machinery',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: forest,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickStart,
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          _startDate == null
                              ? 'Start Date'
                              : _formatDate(_startDate!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickEnd,
                        icon: const Icon(Icons.event, size: 16),
                        label: Text(
                          _endDate == null ? 'End Date' : _formatDate(_endDate!),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _operatorRequested,
                    activeColor: green,
                    onChanged: (v) =>
                        setState(() => _operatorRequested = v ?? false),
                    title: const Text('Request an operator (discuss charges)'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _transportRequested,
                    activeColor: green,
                    onChanged: (v) =>
                        setState(() => _transportRequested = v ?? false),
                    title: const Text('Request transport / delivery'),
                  ),
                  TextField(
                    controller: _notes,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Optional notes (field details, group sharing, timing...)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Delivery Destination Coordinates (optional)',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: forest),
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _destLat,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        decoration: const InputDecoration(
                          labelText: 'Latitude',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _destLng,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        decoration: const InputDecoration(
                          labelText: 'Longitude',
                          isDense: true,
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  if (_days > 0)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: paleGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated Rental Cost: ₹${_baseTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: forest,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_days day(s) × ₹${m.pricePerDay.toStringAsFixed(0)}/day',
                            style: const TextStyle(color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Note: Transport and operator charges are excluded and agreed separately with the owner.',
                            style: TextStyle(fontSize: 11, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: forest),
                      onPressed: (!m.availability || _submitting)
                          ? null
                          : _submitBooking,
                      child: _submitting
                          ? const _ButtonSpinner()
                          : Text(
                              m.availability
                                  ? 'Send Booking Request'
                                  : 'Currently Unavailable',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SMART RECOMMENDATION
// ============================================================================
class _InputRecommendation extends StatefulWidget {
  final List<MachineryModel> machines;
  final bool loading;
  final Future<void> Function(MachineryModel machine) onSelectMachine;
  final Future<void> Function() onRefresh;
  const _InputRecommendation({
    required this.machines,
    required this.loading,
    required this.onSelectMachine,
    required this.onRefresh,
  });
  @override
  State<_InputRecommendation> createState() => _InputRecommendationState();
}

class _InputRecommendationState extends State<_InputRecommendation> {
  final _area = TextEditingController();
  final _location = TextEditingController();
  String _crop = 'Rice';
  String _task = 'Ploughing';
  List<MachineryModel>? _results;

  @override
  void dispose() {
    _area.dispose();
    _location.dispose();
    super.dispose();
  }

  void _recommend() {
    final areaVal = double.tryParse(_area.text.trim());
    if (areaVal == null || areaVal <= 0 || _location.text.trim().isEmpty) {
      _showSnack(
        context,
        'Enter a valid field size and location.',
        isError: true,
      );
      return;
    }

    final preferred = <String>{};
    switch (_task) {
      case 'Ploughing':
      case 'Sowing':
      case 'Transport':
        preferred.addAll(['tractor']);
        break;
      case 'Tillage':
        preferred.addAll(['tillage', 'rotavator', 'cultivator', 'tractor']);
        break;
      case 'Harvesting':
        preferred.addAll(['harvester', 'tractor']);
        break;
      case 'Spraying':
        preferred.addAll(['spraying', 'sprayer']);
        break;
    }
    final loc = _location.text.trim().toLowerCase();
    final scored = widget.machines.map((m) {
      int score = 0;
      final cat = m.category.toLowerCase();
      final name = m.name.toLowerCase();
      final desc = m.description.toLowerCase();
      if (preferred.any((p) => cat.contains(p) || name.contains(p))) score += 3;
      if (desc.contains(_task.toLowerCase()) ||
          desc.contains(_crop.toLowerCase())) {
        score += 2;
      }
      if (m.location.toLowerCase().contains(loc) ||
          loc.contains(m.location.toLowerCase())) {
        score += 2;
      }
      return (machine: m, score: score);
    }).toList();
    scored.sort((a, b) => b.score.compareTo(a.score));
    setState(() {
      _results = scored.where((e) => e.score > 0).map((e) => e.machine).toList();
    });
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Smart Field-to-Machine Match',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Enter your field details to match against real available machinery.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            const Text('Crop'),
            const SizedBox(height: 7),
            DropdownButtonFormField<String>(
              initialValue: _crop,
              items: ['Rice', 'Wheat', 'Sugarcane', 'Cotton', 'Maize', 'Other']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _crop = v);
              },
            ),
            const SizedBox(height: 15),
            const Text('Field size (acres)'),
            const SizedBox(height: 7),
            TextField(
              controller: _area,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: 'e.g. 2.5',
                prefixIcon: Icon(Icons.landscape),
              ),
            ),
            const SizedBox(height: 15),
            const Text('Required work'),
            const SizedBox(height: 7),
            DropdownButtonFormField<String>(
              initialValue: _task,
              items: [
                'Ploughing',
                'Tillage',
                'Sowing',
                'Harvesting',
                'Spraying',
                'Transport',
              ]
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _task = v);
              },
            ),
            const SizedBox(height: 15),
            const Text('Farm location'),
            const SizedBox(height: 7),
            TextField(
              controller: _location,
              decoration: const InputDecoration(
                hintText: 'Enter village / area',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: forest),
                onPressed: widget.loading ? null : _recommend,
                child: const Text('Find Suitable Machinery'),
              ),
            ),
            if (_results != null) ...[
              const SizedBox(height: 22),
              Text(
                _results!.isEmpty
                    ? 'No exact match found in current listings.'
                    : 'Recommended Machinery (${_results!.length})',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: forest,
                ),
              ),
              const SizedBox(height: 10),
              if (_results!.isEmpty && widget.machines.isNotEmpty)
                const Text(
                  'Try browsing Find Machinery to view all available listings.',
                  style: TextStyle(color: Colors.black54),
                )
              else
                ..._results!.map(
                  (m) => Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: paleGreen,
                        child: Icon(m.icon, color: green),
                      ),
                      title: Text(
                        m.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${m.category} • ${m.location}\n₹${m.pricePerDay.toStringAsFixed(0)} / day',
                      ),
                      isThreeLine: true,
                      trailing: OutlinedButton(
                        onPressed: () => widget.onSelectMachine(m),
                        child: const Text('View'),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      );
}

// ============================================================================
// COST ESTIMATOR (daily & optional separate transport/operator charges)
// ============================================================================
class _CostEstimator extends StatefulWidget {
  final List<MachineryModel> machines;
  const _CostEstimator({required this.machines});
  @override
  State<_CostEstimator> createState() => _CostEstimatorState();
}

class _CostEstimatorState extends State<_CostEstimator> {
  final _duration = TextEditingController(text: '2');
  final _rate = TextEditingController(text: '800');
  final _transport = TextEditingController(text: '0');
  final _operator = TextEditingController(text: '0');
  bool _perDay = true;
  String? _selectedMachineId;
  double? _rentalTotal;
  double? _transportCost;
  double? _operatorCost;

  @override
  void dispose() {
    _duration.dispose();
    _rate.dispose();
    _transport.dispose();
    _operator.dispose();
    super.dispose();
  }

  void _calculate() {
    final d = double.tryParse(_duration.text.trim());
    final r = double.tryParse(_rate.text.trim());
    final t = double.tryParse(_transport.text.trim()) ?? 0;
    final o = double.tryParse(_operator.text.trim()) ?? 0;
    if (d == null || r == null || d <= 0 || r < 0 || t < 0 || o < 0) {
      _showSnack(
        context,
        'Enter valid duration, rate, and optional charges.',
        isError: true,
      );
      return;
    }
    setState(() {
      _rentalTotal = d * r;
      _transportCost = t;
      _operatorCost = o;
    });
  }

  @override
  Widget build(BuildContext context) {
    final grandTotal =
        (_rentalTotal ?? 0) + (_transportCost ?? 0) + (_operatorCost ?? 0);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Transparent Cost Estimator',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: forest,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Calculate an approximate machinery rental amount before booking. Optional transport and operator charges are listed separately.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 16),
        if (widget.machines.isNotEmpty) ...[
          const Text('Load rate from listed machinery (optional)'),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: _selectedMachineId,
            hint: const Text('Select machinery'),
            items: widget.machines
                .map(
                  (m) => DropdownMenuItem(
                    value: m.id,
                    child: Text(
                      '${m.name} (₹${m.pricePerDay.toStringAsFixed(0)}/day)',
                    ),
                  ),
                )
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              final found = widget.machines.firstWhere((m) => m.id == id);
              setState(() {
                _selectedMachineId = id;
                _perDay = true;
                _rate.text = found.pricePerDay.toStringAsFixed(0);
              });
            },
          ),
          const SizedBox(height: 16),
        ],
        Row(children: [
          ChoiceChip(
            label: const Text('Daily Rate'),
            selected: _perDay,
            selectedColor: const Color(0xFFDCE9D9),
            onSelected: (_) => setState(() => _perDay = true),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Hourly Rate'),
            selected: !_perDay,
            selectedColor: const Color(0xFFDCE9D9),
            onSelected: (_) => setState(() => _perDay = false),
          ),
        ]),
        const SizedBox(height: 16),
        Text(_perDay ? 'Rental duration (days)' : 'Rental duration (hours)'),
        const SizedBox(height: 7),
        TextField(
          controller: _duration,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.schedule),
            hintText: _perDay ? 'Number of days' : 'Number of hours',
          ),
        ),
        const SizedBox(height: 14),
        Text(_perDay ? 'Rate per day (₹)' : 'Rate per hour (₹)'),
        const SizedBox(height: 7),
        TextField(
          controller: _rate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.currency_rupee),
            hintText: _perDay ? 'Daily rate' : 'Hourly rate',
          ),
        ),
        const SizedBox(height: 14),
        const Text('Transport charge (₹, optional)'),
        const SizedBox(height: 7),
        TextField(
          controller: _transport,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.local_shipping_outlined),
            hintText: '0',
          ),
        ),
        const SizedBox(height: 14),
        const Text('Operator charge (₹, optional)'),
        const SizedBox(height: 7),
        TextField(
          controller: _operator,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.engineering),
            hintText: '0',
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: forest),
            onPressed: _calculate,
            child: const Text('Calculate Estimate'),
          ),
        ),
        if (_rentalTotal != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE6EBDD)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cost Breakdown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: forest,
                  ),
                ),
                const SizedBox(height: 10),
                _costRow('Base machinery rental', _rentalTotal!),
                _costRow('Transport charge (separate)', _transportCost ?? 0),
                _costRow('Operator charge (separate)', _operatorCost ?? 0),
                const Divider(height: 18),
                _costRow('Estimated Grand Total', grandTotal, bold: true),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _costRow(String label, double value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: bold ? forest : Colors.black87,
              ),
            ),
            Text(
              '₹${value.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                color: bold ? green : Colors.black87,
                fontSize: bold ? 16 : 14,
              ),
            ),
          ],
        ),
      );
}

// ============================================================================
// OWNER DASHBOARD
// ============================================================================
class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({super.key});
  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  int _selected = 0;
  List<MachineryModel> _ownerMachinery = [];
  List<BookingModel> _ownerBookings = [];
  int _unreadNotifications = 0;
  bool _loadingMachinery = true;
  bool _loadingBookings = true;
  String? _machineryError;
  String? _bookingsError;

  final List<String> _menu = const [
    'Overview',
    'My Machinery',
    'Add Machinery',
    'Booking Requests',
    'Availability',
    'Returns & Condition',
    'Maintenance',
    'Repair Network',
    'Earnings',
    'Notifications',
    'My Profile',
    'Background Processing',
    'GPS Location',
  ];

  static const List<IconData> _ownerIcons = [
    Icons.dashboard_outlined,
    Icons.agriculture,
    Icons.add_circle_outline,
    Icons.assignment_outlined,
    Icons.event_available,
    Icons.fact_check_outlined,
    Icons.build_outlined,
    Icons.handyman,
    Icons.currency_rupee,
    Icons.notifications_none,
    Icons.person_outline,
    Icons.memory_rounded,
    Icons.location_on_outlined,
  ];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait([
      _loadMine(),
      _loadOwnerBookings(),
      _loadUnreadNotifications(),
    ]);
  }

  Future<void> _loadUnreadNotifications() async {
    try {
      final feed = await NotificationService.getMine();
      if (!mounted) return;
      setState(() => _unreadNotifications = feed.unreadCount);
    } on ApiException {
      // Keep last known count on transient failure.
    }
  }

  Future<void> _loadOwnerBookings() async {
    setState(() {
      _loadingBookings = true;
      _bookingsError = null;
    });
    try {
      final records = await BookingService.getMine();
      if (!mounted) return;
      setState(() {
        _ownerBookings = records;
        _loadingBookings = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _bookingsError = error.message;
        _loadingBookings = false;
      });
    }
  }

  Future<void> _loadMine() async {
    setState(() {
      _loadingMachinery = true;
      _machineryError = null;
    });
    try {
      final records = await MachineryService.getMine();
      if (!mounted) return;
      setState(() {
        _ownerMachinery = records;
        _loadingMachinery = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _machineryError = error.message;
        _loadingMachinery = false;
      });
    }
  }

  int get _pendingCount =>
      _ownerBookings.where((b) => b.status == 'pending').length;

  int get _overdueCount => _ownerBookings.where((b) => b.isOverdue).length;

  double get _confirmedRevenue => _ownerBookings
      .where((b) => b.status == 'confirmed' || b.status == 'completed')
      .fold(0, (sum, b) => sum + b.totalCost);

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text('Owner • ${_menu[_selected]}'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => setState(() => _selected = 9),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none),
                if (_unreadNotifications > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: gold,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$_unreadNotifications',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: forest,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(children: [
          Container(
            width: double.infinity,
            color: forest,
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.agriculture, color: green, size: 32),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.fullName.isNotEmpty == true
                      ? user!.fullName
                      : 'Machinery Owner',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                if (user != null && user.email.isNotEmpty)
                  Text(
                    user.email,
                    style: const TextStyle(
                      color: Color(0xFFD9E9DC),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _menu.length,
              itemBuilder: (_, i) => ListTile(
                leading: Icon(
                  _ownerIcons[i],
                  color: _selected == i ? green : Colors.black54,
                ),
                title: Text(
                  _menu[i],
                  style: TextStyle(
                    color: _selected == i ? green : Colors.black87,
                    fontWeight:
                        _selected == i ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                selected: _selected == i,
                selectedTileColor: paleGreen,
                onTap: () {
                  setState(() => _selected = i);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              final navigator = Navigator.of(context);
              await AuthService.logout();
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LandingPage()),
                (_) => false,
              );
            },
          ),
        ]),
      ),
      body: _ownerBody(),
    );
  }

  Widget _ownerBody() {
    switch (_selected) {
      case 0:
        return RefreshIndicator(
          onRefresh: _loadAll,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: forest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${AuthService.currentUser?.fullName.split(' ').first ?? 'Owner'}! 🚜',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Manage machinery, rental requests and equipment condition from one place.',
                      style: TextStyle(color: Color(0xFFD9E9DC), height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: _OwnerStat(
                    title: 'Listed Machines',
                    value: _loadingMachinery ? '…' : '${_ownerMachinery.length}',
                    icon: Icons.agriculture,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _OwnerStat(
                    title: 'Pending Requests',
                    value: _loadingBookings
                        ? '…'
                        : (_bookingsError == null ? '$_pendingCount' : '!'),
                    icon: Icons.assignment,
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: _OwnerStat(
                    title: 'Confirmed Earnings',
                    value: _loadingBookings
                        ? '…'
                        : '₹${_confirmedRevenue.toStringAsFixed(0)}',
                    icon: Icons.currency_rupee,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _OwnerStat(
                    title: 'Overdue Returns',
                    value: _loadingBookings ? '…' : '$_overdueCount',
                    icon: Icons.warning_amber_rounded,
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              _ownerAction('Add new machinery', Icons.add_circle_outline, 2),
              _ownerAction('Review booking requests', Icons.assignment_outlined, 3),
              _ownerAction('Manage availability', Icons.event_available, 4),
              _ownerAction('Returns & condition', Icons.fact_check_outlined, 5),
              _ownerAction('View earnings & utilisation', Icons.currency_rupee, 8),
            ],
          ),
        );
      case 1:
        return _ownerMachineryPage();
      case 2:
        return _AddMachineryPage(
          onSaved: () async {
            await _loadMine();
            if (mounted) setState(() => _selected = 1);
          },
        );
      case 3:
        return _BookingPanel(
          isOwner: true,
          onChanged: () async {
            await Future.wait([
              _loadOwnerBookings(),
              _loadUnreadNotifications(),
            ]);
          },
        );
      case 4:
        return _availabilityPage();
      case 5:
        return _returnsPage();
      case 6:
        return _maintenancePage();
      case 7:
        return _repairNetworkPage();
      case 8:
        return _earningsPage();
      case 9:
        return NotificationsPanel(
          onUnreadCountChanged: (count) {
            if (mounted) setState(() => _unreadNotifications = count);
          },
          onOpenNotification: (notification) {
            if (notification.isBookingRelated) {
              setState(() => _selected = 3);
            } else if (notification.isMachineryRelated) {
              setState(() => _selected = 1);
            }
          },
        );
      case 10:
        return _ProfilePage(onProfileUpdated: () => setState(() {}));
      case 11:
        return BackgroundProcessingPanel(
          liveMachinery: _ownerMachinery,
          liveBookings: _ownerBookings,
        );
      default:
        return GpsLocationPanel(
          onLocationSaved: () => setState(() {}),
        );
    }
  }

  Widget _ownerMachineryPage() {
    if (_loadingMachinery) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_machineryError != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_machineryError!, textAlign: TextAlign.center),
          TextButton(onPressed: _loadMine, child: const Text('Retry')),
        ]),
      );
    }
    if (_ownerMachinery.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.agriculture, size: 50, color: green),
          const SizedBox(height: 10),
          const Text('You have not listed any machinery yet.'),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: forest),
            onPressed: () => setState(() => _selected = 2),
            child: const Text('Add Your First Machine'),
          ),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadMine,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your machinery listings',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: forest,
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: forest),
                onPressed: () => setState(() => _selected = 2),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._ownerMachinery.map(
            (machine) => Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE6EBDD)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      CircleAvatar(
                        backgroundColor: paleGreen,
                        child: Icon(machine.icon, color: green),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              machine.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: forest,
                              ),
                            ),
                            Text(
                              '${machine.category} • ${machine.location}',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '₹${machine.pricePerDay.toStringAsFixed(0)} / day',
                              style: const TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        backgroundColor: machine.availability
                            ? paleGreen
                            : Colors.orange.shade100,
                        label: Text(
                          machine.availability ? 'Available' : 'Paused',
                          style: TextStyle(
                            color: machine.availability
                                ? green
                                : Colors.orange.shade900,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ]),
                    if (machine.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        machine.description,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _editMachine(machine),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Edit'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _setMachineLocation(machine),
                          icon: const Icon(Icons.pin_drop_outlined, size: 16),
                          label: Text(
                            machine.hasValidCoordinates
                                ? 'Update Location'
                                : 'Set Location',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _toggleAvailability(machine),
                          icon: Icon(
                            machine.availability
                                ? Icons.pause_circle_outline
                                : Icons.play_circle_outline,
                            size: 16,
                          ),
                          label: Text(
                            machine.availability ? 'Mark Unavailable' : 'Make Available',
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                          ),
                          onPressed: () => _deleteMachine(machine),
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editMachine(MachineryModel machine) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditMachineryDialog(machine: machine),
    );
    if (saved == true) await _loadMine();
  }

  Future<void> _setMachineLocation(MachineryModel machine) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _MachineryLocationDialog(machine: machine),
    );
    if (saved == true) await _loadMine();
  }

  Future<void> _toggleAvailability(MachineryModel machine) async {
    final nextState = !machine.availability;
    try {
      await MachineryService.update(
        machine.id,
        availability: nextState,
      );
      await Future.wait([_loadMine(), _loadUnreadNotifications()]);
      await LocalNotificationManager.show(
        title: 'Machinery Availability Updated',
        body: nextState
            ? '${machine.name} is now available for rent.'
            : '${machine.name} is now marked unavailable.',
        payload: 'machinery_availability',
      );
      if (!mounted) return;
      _showSnack(
        context,
        nextState
            ? '${machine.name} is now available for rent.'
            : '${machine.name} is now marked unavailable.',
      );
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    }
  }

  Future<void> _deleteMachine(MachineryModel machine) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Machinery'),
        content: Text(
          'Delete "${machine.name}"? Machinery with booking history cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await MachineryService.delete(machine.id);
      await _loadMine();
      if (mounted) _showSnack(context, '${machine.name} deleted.');
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    }
  }

  Widget _availabilityPage() => RefreshIndicator(
        onRefresh: _loadMine,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Manage Availability',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Toggle whether farmers can discover and request each machine.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 14),
            if (_ownerMachinery.isEmpty)
              const Card(
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No machinery listed yet.'),
                ),
              )
            else
              ..._ownerMachinery.map(
                (m) => Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: SwitchListTile(
                    activeTrackColor: green,
                    title: Text(
                      m.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${m.category} • ${m.location} • ₹${m.pricePerDay.toStringAsFixed(0)}/day',
                    ),
                    value: m.availability,
                    onChanged: (_) => _toggleAvailability(m),
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _returnsPage() {
    final active = _ownerBookings
        .where((b) => b.status == 'confirmed')
        .toList();
    final returned = _ownerBookings
        .where((b) => b.status == 'completed')
        .toList();
    return RefreshIndicator(
      onRefresh: _loadOwnerBookings,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Returns & Condition Tracking',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Track overdue rentals and record machinery condition when returned.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 16),
          Text(
            'Active Rentals (${active.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, color: forest),
          ),
          const SizedBox(height: 8),
          if (active.isEmpty)
            const Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No confirmed rentals awaiting return.'),
              ),
            )
          else
            ...active.map(
              (b) => Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            b.machineryName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: forest,
                            ),
                          ),
                          if (b.isOverdue)
                            const Chip(
                              backgroundColor: Color(0xFFFCE8E6),
                              label: Text(
                                'OVERDUE',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Text('Farmer: ${b.farmerName}'),
                      Text(
                        '${_formatDate(b.startDate)} to ${_formatDate(b.endDate)}',
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: green),
                        onPressed: () => _recordReturn(b),
                        icon: const Icon(Icons.assignment_turned_in, size: 18),
                        label: const Text('Mark Returned & Log Condition'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Completed Returns (${returned.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, color: forest),
          ),
          const SizedBox(height: 8),
          if (returned.isEmpty)
            const Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No completed returns recorded yet.'),
              ),
            )
          else
            ...returned.map(
              (b) => Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: paleGreen,
                    child: Icon(Icons.task_alt, color: green),
                  ),
                  title: Text(b.machineryName),
                  subtitle: Text(
                    'Farmer: ${b.farmerName}\nCondition: ${b.conditionStatus.isEmpty ? 'Not logged' : b.conditionStatus.replaceAll('_', ' ')}${b.returnNotes.isNotEmpty ? '\nNotes: ${b.returnNotes}' : ''}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ),
          const SizedBox(height: 10),
          const Card(
            color: paleGreen,
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Note: Before/after photo uploads require cloud file storage (e.g., S3/Cloudinary) not yet configured in the backend.',
                style: TextStyle(color: forest, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _recordReturn(BookingModel booking) async {
    String condition = 'good';
    final notesController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Return: ${booking.machineryName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: condition,
                decoration:
                    const InputDecoration(labelText: 'Condition on return'),
                items: const [
                  DropdownMenuItem(value: 'good', child: Text('Good')),
                  DropdownMenuItem(
                    value: 'minor_wear',
                    child: Text('Minor Wear'),
                  ),
                  DropdownMenuItem(
                    value: 'needs_repair',
                    child: Text('Needs Repair'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => condition = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Return notes (optional)',
                  hintText: 'Hours used, fuel level, issues...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: forest),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save Return'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    try {
      await BookingService.updateStatus(
        booking.id,
        'completed',
        conditionStatus: condition,
        returnNotes: notesController.text.trim(),
      );
      await Future.wait([_loadOwnerBookings(), _loadUnreadNotifications()]);
      await LocalNotificationManager.show(
        title: 'Rental Completed',
        body: '${booking.machineryName} return logged (${condition.replaceAll('_', ' ')}).',
        payload: 'booking_completed',
      );
      if (mounted) _showSnack(context, 'Return logged and booking completed.');
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    }
  }

  Widget _maintenancePage() => RefreshIndicator(
        onRefresh: _loadMine,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Maintenance Tracker',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Track servicing status and repair notes directly in MongoDB.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 14),
            if (_ownerMachinery.isEmpty)
              const Card(
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No machinery listed yet.'),
                ),
              )
            else
              ..._ownerMachinery.map(
                (m) => Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: m.maintenanceStatus == 'operational'
                          ? paleGreen
                          : Colors.orange.shade100,
                      child: Icon(
                        Icons.build_outlined,
                        color: m.maintenanceStatus == 'operational'
                            ? green
                            : Colors.orange.shade900,
                      ),
                    ),
                    title: Text(
                      m.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Status: ${MachineryModel.maintenanceLabel(m.maintenanceStatus)}'
                      '${m.lastServicedAt != null ? '\nLast serviced: ${_formatDate(m.lastServicedAt!)}' : ''}'
                      '${m.serviceNotes.isNotEmpty ? '\nNotes: ${m.serviceNotes}' : ''}',
                    ),
                    isThreeLine: true,
                    trailing: OutlinedButton(
                      onPressed: () => _updateMaintenance(m),
                      child: const Text('Update'),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );

  Future<void> _updateMaintenance(MachineryModel machine) async {
    String status = machine.maintenanceStatus;
    final notesCtrl = TextEditingController(text: machine.serviceNotes);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Maintenance: ${machine.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration:
                    const InputDecoration(labelText: 'Maintenance status'),
                items: const [
                  DropdownMenuItem(
                    value: 'operational',
                    child: Text('Operational'),
                  ),
                  DropdownMenuItem(
                    value: 'maintenance_due',
                    child: Text('Maintenance Due'),
                  ),
                  DropdownMenuItem(
                    value: 'under_repair',
                    child: Text('Under Repair'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => status = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Service notes',
                  hintText: 'Oil change, blades checked, parts needed...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: forest),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    try {
      await MachineryService.update(
        machine.id,
        maintenanceStatus: status,
        serviceNotes: notesCtrl.text.trim(),
      );
      await _loadMine();
      if (mounted) _showSnack(context, 'Maintenance status updated.');
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    }
  }

  Widget _repairNetworkPage() {
    final flagged = _ownerMachinery
        .where((m) => m.maintenanceStatus != 'operational')
        .toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Repair Network',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: forest,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Equipment flagged for servicing or repair appears below.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 14),
        if (flagged.isEmpty)
          const Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('All your machinery is currently marked operational.'),
            ),
          )
        else
          ...flagged.map(
            (m) => Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF3E0),
                  child: Icon(Icons.handyman, color: Colors.orange),
                ),
                title: Text(m.name),
                subtitle: Text(
                  '${MachineryModel.maintenanceLabel(m.maintenanceStatus)}\n${m.serviceNotes.isEmpty ? 'No repair notes yet.' : m.serviceNotes}',
                ),
                isThreeLine: true,
                trailing: OutlinedButton(
                  onPressed: () => _updateMaintenance(m),
                  child: const Text('Log'),
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        const Card(
          color: paleGreen,
          elevation: 0,
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Note: External mechanic marketplace integration is planned as a future enhancement.',
              style: TextStyle(color: forest, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _earningsPage() {
    final pendingRevenue = _ownerBookings
        .where((b) => b.status == 'pending')
        .fold<double>(0, (sum, b) => sum + b.totalCost);
    final totalDays = _ownerBookings
        .where((b) => b.status == 'confirmed' || b.status == 'completed')
        .fold<int>(0, (sum, b) => sum + b.durationDays);

    final byMachine = <String, ({int count, int days, double revenue})>{};
    for (final b in _ownerBookings) {
      if (b.status != 'confirmed' && b.status != 'completed') continue;
      final existing =
          byMachine[b.machineryName] ?? (count: 0, days: 0, revenue: 0.0);
      byMachine[b.machineryName] = (
        count: existing.count + 1,
        days: existing.days + b.durationDays,
        revenue: existing.revenue + b.totalCost,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOwnerBookings,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Earnings & Utilisation',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Calculated live from confirmed and completed MongoDB bookings.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: _OwnerStat(
                title: 'Confirmed + Completed',
                value: '₹${_confirmedRevenue.toStringAsFixed(0)}',
                icon: Icons.currency_rupee,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OwnerStat(
                title: 'Pending Value',
                value: '₹${pendingRevenue.toStringAsFixed(0)}',
                icon: Icons.hourglass_top,
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: _OwnerStat(
                title: 'Total Booked Days',
                value: '$totalDays',
                icon: Icons.calendar_today,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OwnerStat(
                title: 'Total Requests',
                value: '${_ownerBookings.length}',
                icon: Icons.assignment,
              ),
            ),
          ]),
          const SizedBox(height: 18),
          const Text(
            'Breakdown by Machinery',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: forest,
            ),
          ),
          const SizedBox(height: 8),
          if (byMachine.isEmpty)
            const Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No confirmed or completed bookings yet.'),
              ),
            )
          else
            ...byMachine.entries.map(
              (e) => Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: paleGreen,
                    child: Icon(Icons.agriculture, color: green),
                  ),
                  title: Text(
                    e.key,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${e.value.count} booking(s) • ${e.value.days} day(s)',
                  ),
                  trailing: Text(
                    '₹${e.value.revenue.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: green,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _ownerAction(String title, IconData icon, int page) => Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          leading: Icon(icon, color: green),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => setState(() => _selected = page),
        ),
      );
}

class _OwnerStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _OwnerStat({
    required this.title,
    required this.value,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE6EBDD)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: green),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      );
}

class _AddMachineryPage extends StatefulWidget {
  final Future<void> Function() onSaved;
  const _AddMachineryPage({required this.onSaved});

  @override
  State<_AddMachineryPage> createState() => _AddMachineryPageState();
}

class _AddMachineryPageState extends State<_AddMachineryPage> {
  final _name = TextEditingController();
  final _rate = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  String _category = 'Tractor';
  bool _availability = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    _rate.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final price = double.tryParse(_rate.text.trim());
    if (_name.text.trim().length < 2 ||
        price == null ||
        price < 0 ||
        _location.text.trim().isEmpty) {
      _showSnack(
        context,
        'Enter machinery name (2+ chars), valid daily price, and location.',
        isError: true,
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      await MachineryService.create(
        name: _name.text.trim(),
        category: _category,
        description: _description.text.trim(),
        pricePerDay: price,
        location: _location.text.trim(),
        availability: _availability,
      );
      if (!mounted) return;
      _showSnack(context, 'Machinery listing saved to MongoDB.');
      _name.clear();
      _rate.clear();
      _description.clear();
      _location.clear();
      await widget.onSaved();
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Add Machinery',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
          const SizedBox(height: 17),
          const Text('Machinery name'),
          const SizedBox(height: 7),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              hintText: 'e.g. Mini Tractor',
              prefixIcon: Icon(Icons.agriculture),
            ),
          ),
          const SizedBox(height: 15),
          const Text('Category'),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: _category,
            items: ['Tractor', 'Harvester', 'Tillage', 'Spraying', 'Other']
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),
          const SizedBox(height: 15),
          const Text('Rental price per day (₹)'),
          const SizedBox(height: 7),
          TextField(
            controller: _rate,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: 'Enter daily price',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 15),
          const Text('Location'),
          const SizedBox(height: 7),
          TextField(
            controller: _location,
            decoration: const InputDecoration(
              hintText: 'Village / area',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 15),
          const Text('Description (optional)'),
          const SizedBox(height: 7),
          TextField(
            controller: _description,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Describe the machinery'),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeTrackColor: green,
            title: const Text('Available for immediate booking'),
            value: _availability,
            onChanged: (v) => setState(() => _availability = v),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: forest),
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const _ButtonSpinner()
                  : const Text('Save Machinery Details'),
            ),
          ),
        ],
      );
}

class _EditMachineryDialog extends StatefulWidget {
  final MachineryModel machine;
  const _EditMachineryDialog({required this.machine});

  @override
  State<_EditMachineryDialog> createState() => _EditMachineryDialogState();
}

class _EditMachineryDialogState extends State<_EditMachineryDialog> {
  late final TextEditingController _name;
  late final TextEditingController _rate;
  late final TextEditingController _location;
  late final TextEditingController _description;
  late String _category;
  late bool _availability;
  bool _saving = false;

  static const _categories = [
    'Tractor',
    'Harvester',
    'Tillage',
    'Spraying',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.machine.name);
    _rate = TextEditingController(
      text: widget.machine.pricePerDay.toStringAsFixed(0),
    );
    _location = TextEditingController(text: widget.machine.location);
    _description = TextEditingController(text: widget.machine.description);
    _category = _categories.contains(widget.machine.category)
        ? widget.machine.category
        : 'Other';
    _availability = widget.machine.availability;
  }

  @override
  void dispose() {
    _name.dispose();
    _rate.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final price = double.tryParse(_rate.text.trim());
    if (_name.text.trim().length < 2 ||
        price == null ||
        price < 0 ||
        _location.text.trim().isEmpty) {
      _showSnack(
        context,
        'Enter valid name, daily price, and location.',
        isError: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await MachineryService.update(
        widget.machine.id,
        name: _name.text.trim(),
        category: _category,
        pricePerDay: price,
        location: _location.text.trim(),
        description: _description.text.trim(),
        availability: _availability,
      );
      if (!mounted) return;
      _showSnack(context, 'Machinery updated.');
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Edit Machinery'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _rate,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Price per day (₹)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _location,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _description,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available'),
                value: _availability,
                onChanged: (v) => setState(() => _availability = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: forest),
            onPressed: _saving ? null : _save,
            child: _saving ? const _ButtonSpinner() : const Text('Save'),
          ),
        ],
      );
}

// ============================================================================
// MACHINERY LOCATION DIALOG (Owner)
// ============================================================================
class _MachineryLocationDialog extends StatefulWidget {
  final MachineryModel machine;
  const _MachineryLocationDialog({required this.machine});

  @override
  State<_MachineryLocationDialog> createState() =>
      _MachineryLocationDialogState();
}

class _MachineryLocationDialogState extends State<_MachineryLocationDialog> {
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  LatLng? _pin;
  bool _loadingGps = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.machine.hasValidCoordinates) {
      _pin = LatLng(widget.machine.latitude!, widget.machine.longitude!);
      _latCtrl.text = _pin!.latitude.toStringAsFixed(6);
      _lngCtrl.text = _pin!.longitude.toStringAsFixed(6);
    }
  }

  @override
  void dispose() {
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  Future<void> _useCurrentGps() async {
    setState(() => _loadingGps = true);
    try {
      final reading = await LocationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _pin = LatLng(reading.latitude, reading.longitude);
        _latCtrl.text = reading.latitude.toStringAsFixed(6);
        _lngCtrl.text = reading.longitude.toStringAsFixed(6);
      });
    } on LocationFailure catch (f) {
      if (mounted) _showSnack(context, f.message, isError: true);
    } finally {
      if (mounted) setState(() => _loadingGps = false);
    }
  }

  Future<void> _save() async {
    final lat = double.tryParse(_latCtrl.text.trim());
    final lng = double.tryParse(_lngCtrl.text.trim());
    if (lat == null ||
        lng == null ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      _showSnack(
        context,
        'Enter valid latitude (-90 to 90) and longitude (-180 to 180).',
        isError: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await MachineryService.updateLocation(
        widget.machine.id,
        latitude: lat,
        longitude: lng,
      );
      if (!mounted) return;
      _showSnack(context, 'Machinery location saved.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) _showSnack(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('Set Location: ${widget.machine.name}'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FarmMapWidget(
                  markers: [
                    if (_pin != null)
                      FarmMapMarker(
                        id: widget.machine.id,
                        point: _pin!,
                        label: widget.machine.name,
                        type: FarmMarkerType.availableMachinery,
                      ),
                  ],
                  selectedPoint: _pin,
                  height: 200,
                  onTapCoordinate: (pt) {
                    setState(() {
                      _pin = pt;
                      _latCtrl.text = pt.latitude.toStringAsFixed(6);
                      _lngCtrl.text = pt.longitude.toStringAsFixed(6);
                    });
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loadingGps ? null : _useCurrentGps,
                    icon: const Icon(Icons.my_location, size: 17),
                    label: Text(
                      _loadingGps ? 'Fetching GPS...' : 'Use My Current Location',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _latCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _lngCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        isDense: true,
                      ),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: forest),
            onPressed: _saving ? null : _save,
            child: _saving ? const _ButtonSpinner() : const Text('Save'),
          ),
        ],
      );
}

// ============================================================================
// BOOKINGS PANEL (Farmer history & Owner requests)
// ============================================================================
class _BookingPanel extends StatefulWidget {
  final bool isOwner;
  final Future<void> Function()? onChanged;
  const _BookingPanel({required this.isOwner, this.onChanged});

  @override
  State<_BookingPanel> createState() => _BookingPanelState();
}

class _BookingPanelState extends State<_BookingPanel> {
  List<BookingModel> _bookings = [];
  bool _loading = true;
  String? _error;
  String? _updatingId;
  String _statusFilter = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bookings = await BookingService.getMine();
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _update(String id, String status) async {
    setState(() => _updatingId = id);
    try {
      await BookingService.updateStatus(id, status);
      await LocalNotificationManager.show(
        title: 'Booking ${status[0].toUpperCase()}${status.substring(1)}',
        body: 'Booking status updated to ${status.toUpperCase()}.',
        payload: 'booking_$status',
      );
      await _load();
      if (widget.onChanged != null) await widget.onChanged!();
      if (mounted) _showSnack(context, 'Booking marked as $status.');
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _updatingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isOwner ? 'Booking Requests' : 'My Bookings';
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!, textAlign: TextAlign.center),
          TextButton(onPressed: _load, child: const Text('Retry')),
        ]),
      );
    }

    final statuses = [
      'All',
      'pending',
      'confirmed',
      'completed',
      'rejected',
      'cancelled',
    ];
    final filtered = _statusFilter == 'All'
        ? _bookings
        : _bookings.where((b) => b.status == _statusFilter).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: statuses
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          s == 'All'
                              ? 'All (${_bookings.length})'
                              : s.toUpperCase(),
                        ),
                        selected: _statusFilter == s,
                        selectedColor: const Color(0xFFDCE9D9),
                        onSelected: (_) => setState(() => _statusFilter = s),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  const Icon(Icons.calendar_month, size: 48, color: green),
                  const SizedBox(height: 10),
                  Text(
                    'No ${widget.isOwner ? 'booking requests' : 'bookings'} found.',
                  ),
                ]),
              ),
            )
          else
            ...filtered.map((booking) {
              final start = _formatDate(booking.startDate);
              final end = _formatDate(booking.endDate);
              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE6EBDD)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              booking.machineryName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: forest,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Chip(
                            backgroundColor: _statusBgColor(booking.status),
                            label: Text(
                              booking.status.toUpperCase(),
                              style: TextStyle(
                                color: _statusColor(booking.status),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (widget.isOwner) ...[
                        Text('Requested by: ${booking.farmerName}'),
                        if (booking.farmerPhone.isNotEmpty)
                          Text(
                            'Phone: ${booking.farmerPhone}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        if (booking.farmerEmail.isNotEmpty)
                          Text(
                            'Email: ${booking.farmerEmail}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                      ],
                      const SizedBox(height: 6),
                      Text('$start to $end (${booking.durationDays} day(s))'),
                      Text(
                        'Total: ₹${booking.totalCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),
                      if (booking.operatorRequested ||
                          booking.transportRequested ||
                          booking.isOverdue) ...[
                        const SizedBox(height: 6),
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          if (booking.operatorRequested)
                            const Chip(
                              avatar: Icon(Icons.engineering, size: 15),
                              label: Text(
                                'Operator requested',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          if (booking.transportRequested)
                            const Chip(
                              avatar: Icon(Icons.local_shipping, size: 15),
                              label: Text(
                                'Transport requested',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          if (booking.isOverdue)
                            const Chip(
                              backgroundColor: Color(0xFFFCE8E6),
                              label: Text(
                                'OVERDUE',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ]),
                      ],
                      if (booking.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Notes: ${booking.notes}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                      if (booking.status == 'completed' &&
                          (booking.conditionStatus.isNotEmpty ||
                              booking.returnNotes.isNotEmpty)) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Return: ${booking.conditionStatus.replaceAll('_', ' ')}'
                          '${booking.returnNotes.isNotEmpty ? ' • ${booking.returnNotes}' : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1F6E8C),
                          ),
                        ),
                      ],
                      if (widget.isOwner && booking.status == 'pending') ...[
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, children: [
                          FilledButton(
                            style:
                                FilledButton.styleFrom(backgroundColor: green),
                            onPressed: _updatingId == booking.id
                                ? null
                                : () => _update(booking.id, 'confirmed'),
                            child: const Text('Accept'),
                          ),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                            ),
                            onPressed: _updatingId == booking.id
                                ? null
                                : () => _update(booking.id, 'rejected'),
                            child: const Text('Reject'),
                          ),
                          if (_updatingId == booking.id)
                            const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ]),
                      ],
                      if (!widget.isOwner && booking.status == 'pending') ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                          ),
                          onPressed: _updatingId == booking.id
                              ? null
                              : () => _update(booking.id, 'cancelled'),
                          child: const Text('Cancel Request'),
                        ),
                      ],
                      if (booking.status == 'confirmed' ||
                          booking.status == 'completed') ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: forest,
                          ),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DeliveryTrackingScreen(
                                  booking: booking,
                                  isOwner: widget.isOwner,
                                ),
                              ),
                            );
                            await _load();
                            if (widget.onChanged != null) {
                              await widget.onChanged!();
                            }
                          },
                          icon: Icon(
                            widget.isOwner
                                ? Icons.local_shipping_outlined
                                : Icons.near_me_outlined,
                            size: 17,
                          ),
                          label: Text(
                            widget.isOwner
                                ? 'Dispatch & Track'
                                : 'Track Machinery',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ============================================================================
// PROFILE SCREEN (shared by Farmer and Owner)
// ============================================================================
class _ProfilePage extends StatefulWidget {
  final VoidCallback onProfileUpdated;
  const _ProfilePage({required this.onProfileUpdated});

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  UserModel? _user;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await AuthService.refreshProfile();
      if (!mounted) return;
      _user = user;
      _name.text = user.fullName;
      _phone.text = user.phoneNumber;
      _location.text = user.location;
      setState(() => _loading = false);
    } on ApiException catch (error) {
      if (!mounted) return;
      _user = AuthService.currentUser;
      if (_user != null) {
        _name.text = _user!.fullName;
        _phone.text = _user!.phoneNumber;
        _location.text = _user!.location;
      }
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2) {
      _showSnack(
        context,
        'Full name must be at least 2 characters.',
        isError: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = await AuthService.updateProfile(
        fullName: _name.text.trim(),
        phoneNumber: _phone.text.trim(),
        location: _location.text.trim(),
      );
      if (!mounted) return;
      setState(() => _user = updated);
      widget.onProfileUpdated();
      _showSnack(context, 'Profile saved to MongoDB.');
    } on ApiException catch (error) {
      if (mounted) _showSnack(context, error.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE6EBDD)),
          ),
          child: Row(children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: paleGreen,
              child: Icon(Icons.person, color: green, size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _user?.fullName ?? 'Account',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: forest,
                    ),
                  ),
                  Text(
                    _user?.email ?? '',
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Chip(
                    backgroundColor: paleGreen,
                    label: Text(
                      (_user?.role ?? '').toUpperCase(),
                      style: const TextStyle(
                        color: forest,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        const SizedBox(height: 18),
        const Text('Full Name'),
        const SizedBox(height: 7),
        TextField(
          controller: _name,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline)),
        ),
        const SizedBox(height: 14),
        const Text('Phone Number'),
        const SizedBox(height: 7),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.phone_outlined)),
        ),
        const SizedBox(height: 14),
        const Text('Location'),
        const SizedBox(height: 7),
        TextField(
          controller: _location,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: forest),
            onPressed: _saving ? null : _save,
            child: _saving ? const _ButtonSpinner() : const Text('Save Profile'),
          ),
        ),
      ],
    );
  }
}
