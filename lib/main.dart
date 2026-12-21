import 'package:flutter/material.dart';

const Color forest = Color(0xFF183D2A);
const Color green = Color(0xFF245C3A);
const Color cream = Color(0xFFF7F8F2);
const Color paleGreen = Color(0xFFEAF1E7);
const Color gold = Color(0xFFE6A83B);

void main() => runApp(const FarmOrbitApp());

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

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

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
                    const Text('SMART AGRICULTURE PLATFORM',
                        style: TextStyle(color: Color(0xFFD9E9DC), letterSpacing: 1.1, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 22),
                    const Text('Grow More.\nShare Smarter.',
                        style: TextStyle(color: Colors.white, fontSize: 35, height: 1.15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    const Text(
                      'Access the right farming machinery at the right time. Connect with equipment owners and make every farming season productive.',
                      style: TextStyle(color: Color(0xFFD9E9DC), height: 1.6),
                    ),
                    const SizedBox(height: 24),
                    const Center(child: Icon(Icons.agriculture, size: 105, color: gold)),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: forest),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())),
                        child: const Text('Get Started  →', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text('Why FarmOrbit?', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: forest)),
              const SizedBox(height: 14),
              const FeatureCard(icon: Icons.agriculture, title: 'Smart Machinery Sharing', description: 'Discover farming equipment available for rent.'),
              const FeatureCard(icon: Icons.currency_rupee, title: 'Affordable Rentals', description: 'Reduce equipment costs with flexible rentals.'),
              const FeatureCard(icon: Icons.calendar_month, title: 'Easy Booking', description: 'Plan and manage your machinery bookings.'),
              const SizedBox(height: 18),
              const Center(child: Text('Empowering Farmers. Growing Together. 🌱', style: TextStyle(color: Color(0xFF55715B)))),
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
    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.agriculture, color: Colors.white, size: 27)),
    const SizedBox(width: 10),
    const Text('FarmOrbit', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: green)),
  ]);
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const FeatureCard({super.key, required this.icon, required this.title, required this.description});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 11),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE6EBDD))),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: paleGreen, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: green, size: 25)),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: forest)),
        const SizedBox(height: 5),
        Text(description, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ])),
    ]),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'Farmer';
  bool _obscure = true;
  bool _remember = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => _role == 'Farmer' ? const DashboardPage() : const OwnerDashboardPage(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(23),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 12),
          const Center(child: Icon(Icons.agriculture, size: 58, color: green)),
          const SizedBox(height: 12),
          const Center(child: Text('Welcome Back!', style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold, color: forest))),
          const SizedBox(height: 7),
          const Center(child: Text('Login to continue your FarmOrbit journey', style: TextStyle(color: Colors.black54))),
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
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Enter your email', prefixIcon: Icon(Icons.email_outlined)), validator: (v) {
            if (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'Enter a valid email address';
            return null;
          }),
          const SizedBox(height: 18),
          const Text('Password'),
          const SizedBox(height: 8),
          TextFormField(controller: _password, obscureText: _obscure, decoration: InputDecoration(hintText: 'Enter your password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure))), validator: (v) {
            if (v == null || v.length < 6) return 'Password must contain at least 6 characters';
            return null;
          }),
          CheckboxListTile(contentPadding: EdgeInsets.zero, value: _remember, onChanged: (v) => setState(() => _remember = v ?? false), title: const Text('Remember me', style: TextStyle(fontSize: 13)), controlAffinity: ListTileControlAffinity.leading, activeColor: green),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 52, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: forest), onPressed: _login, child: const Text('Login'))),
          const SizedBox(height: 20),
          Center(child: Wrap(alignment: WrapAlignment.center, children: [
            const Text("Don't have an account? "),
            GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())), child: const Text('Register', style: TextStyle(color: green, fontWeight: FontWeight.bold))),
          ])),
        ])),
      )),
    );
  }

  Widget _roleChoice(String role, IconData icon) {
    final selected = _role == role;
    return InkWell(
      onTap: () => setState(() => _role = role),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(color: selected ? paleGreen : Colors.white, border: Border.all(color: selected ? green : Colors.black12, width: selected ? 2 : 1), borderRadius: BorderRadius.circular(14)),
        child: Column(children: [Icon(icon, color: green), const SizedBox(height: 5), Text(role, style: const TextStyle(fontWeight: FontWeight.bold, color: forest))]),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'Farmer';
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create Account')),
    body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(23), child: Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Join FarmOrbit 🌱', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: forest)),
        const SizedBox(height: 8),
        const Text('Create your account and start growing together.', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 25),
        const Text('Full Name'),
        const SizedBox(height: 7),
        TextFormField(controller: _name, decoration: const InputDecoration(hintText: 'Enter your full name', prefixIcon: Icon(Icons.person_outline)), validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your name' : null),
        const SizedBox(height: 17),
        const Text('Email Address'),
        const SizedBox(height: 7),
        TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Enter your email', prefixIcon: Icon(Icons.email_outlined)), validator: (v) => v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? 'Enter a valid email' : null),
        const SizedBox(height: 17),
        const Text('Choose Account Type'),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(initialValue: _role, decoration: const InputDecoration(prefixIcon: Icon(Icons.agriculture)), items: const [
          DropdownMenuItem(value: 'Farmer', child: Text('Farmer')),
          DropdownMenuItem(value: 'Owner', child: Text('Machinery Owner')),
        ], onChanged: (v) { if (v != null) setState(() => _role = v); }),
        const SizedBox(height: 17),
        const Text('Password'),
        const SizedBox(height: 7),
        TextFormField(controller: _password, obscureText: _obscure, decoration: InputDecoration(hintText: 'Create a password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure))), validator: (v) => v == null || v.length < 6 ? 'Password must contain at least 6 characters' : null),
        const SizedBox(height: 25),
        SizedBox(width: double.infinity, height: 52, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: forest), onPressed: () {
          if (_formKey.currentState!.validate()) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration form validated for $_role. Database integration is the next step.')));
          }
        }, child: const Text('Create Account'))),
      ]),
    ))),
  );
}

// Farmer dashboard and its drawer navigation.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selected = 0;
  String _category = 'All';
  String _query = '';
  final List<Map<String, dynamic>> _machines = [
    {'name': 'Tractor', 'category': 'Tractor', 'price': '₹800 / hour', 'icon': Icons.agriculture, 'detail': 'For ploughing and field preparation'},
    {'name': 'Harvester', 'category': 'Harvester', 'price': '₹1,500 / hour', 'icon': Icons.precision_manufacturing, 'detail': 'For efficient crop harvesting'},
    {'name': 'Rotavator', 'category': 'Tillage', 'price': '₹500 / hour', 'icon': Icons.settings, 'detail': 'For soil preparation and tillage'},
    {'name': 'Cultivator', 'category': 'Tillage', 'price': '₹600 / hour', 'icon': Icons.handyman, 'detail': 'For loosening and aerating soil'},
  ];

  final List<String> _menu = ['Overview', 'Find Machinery', 'Smart Recommendation', 'My Bookings', 'Group Rental', 'Find Operators', 'Transport Coordination', 'Cost Estimator', 'Notifications', 'My Profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Farmer • ${_menu[_selected]}'), actions: [
        IconButton(tooltip: 'Notifications', onPressed: () => setState(() => _selected = 8), icon: const Icon(Icons.notifications_none)),
      ]),
      drawer: _buildDrawer(),
      body: _buildPage(),
    );
  }

  Widget _buildDrawer() => Drawer(
    child: Column(children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 48, 20, 22),
        color: forest,
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Icon(Icons.person, color: green, size: 32)),
          SizedBox(height: 12),
          Text('Farmer Account', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          Text('Welcome to FarmOrbit', style: TextStyle(color: Color(0xFFD9E9DC))),
        ]),
      ),
      Expanded(child: ListView.builder(itemCount: _menu.length, itemBuilder: (context, i) => ListTile(
        leading: Icon(_farmerIcons[i], color: _selected == i ? green : Colors.black54),
        title: Text(_menu[i], style: TextStyle(fontWeight: _selected == i ? FontWeight.bold : FontWeight.normal, color: _selected == i ? green : Colors.black87)),
        selected: _selected == i,
        selectedTileColor: paleGreen,
        onTap: () { setState(() => _selected = i); Navigator.pop(context); },
      ))),
      const Divider(height: 1),
      ListTile(leading: const Icon(Icons.logout), title: const Text('Logout'), onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LandingPage()), (_) => false)),
    ]),
  );

  static const List<IconData> _farmerIcons = [
    Icons.dashboard_outlined, Icons.agriculture, Icons.auto_awesome, Icons.calendar_month,
    Icons.groups_outlined, Icons.person_search, Icons.local_shipping_outlined, Icons.calculate_outlined,
    Icons.notifications_none, Icons.person_outline,
  ];

  Widget _buildPage() {
    switch (_selected) {
      case 0: return _overview();
      case 1: return _machineryPage();
      case 2: return _recommendationPage();
      case 3: return _simplePage('My Bookings', 'Your machinery booking requests and booking status will appear here.', Icons.calendar_month);
      case 4: return _simplePage('Group Rental', 'Coordinate with nearby farmers to share specialised machinery rental costs.', Icons.groups);
      case 5: return _simplePage('Find Operators', 'Discover trained agricultural machinery operators for your work.', Icons.person_search);
      case 6: return _simplePage('Transport Coordination', 'Coordinate machinery pickup and delivery with equipment owners.', Icons.local_shipping);
      case 7: return _costPage();
      case 8: return _simplePage('Notifications', 'Booking, return and maintenance alerts will appear here when notification services are connected.', Icons.notifications);
      default: return _simplePage('My Profile', 'Your farmer profile and field details will be managed here.', Icons.person);
    }
  }

  Widget _overview() => ListView(padding: const EdgeInsets.all(18), children: [
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [forest, green]), borderRadius: BorderRadius.circular(22)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Hello, Farmer! 🌱', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
        SizedBox(height: 7),
        Text('What does your farm need today?', style: TextStyle(color: Color(0xFFD9E9DC))),
        SizedBox(height: 18),
        Row(children: [
          Icon(Icons.agriculture, color: gold, size: 42),
          SizedBox(width: 12),
          Expanded(child: Text('Find suitable machinery, compare rental costs and plan your farm work.', style: TextStyle(color: Colors.white, height: 1.4))),
        ]),
      ]),
    ),
    const SizedBox(height: 20),
    const Text('Quick Actions', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: forest)),
    const SizedBox(height: 12),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.45, children: [
      _quickAction('Find Machinery', Icons.agriculture, 1),
      _quickAction('Smart Match', Icons.auto_awesome, 2),
      _quickAction('My Bookings', Icons.calendar_month, 3),
      _quickAction('Group Rental', Icons.groups, 4),
    ]),
    const SizedBox(height: 22),
    const Text('Popular Machinery', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: forest)),
    const SizedBox(height: 10),
    ..._machines.take(3).map(_machineCard),
    const SizedBox(height: 10),
    const Text('FarmOrbit helps farmers access equipment without the high cost of ownership.', style: TextStyle(color: Colors.black54, height: 1.5)),
  ]);

  Widget _quickAction(String title, IconData icon, int page) => InkWell(
    onTap: () => setState(() => _selected = page),
    borderRadius: BorderRadius.circular(17),
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE5EBDD))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: green, size: 28),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: forest)),
      ]),
    ),
  );

  Widget _machineryPage() {
    final filtered = _machines.where((m) {
      final categoryMatch = _category == 'All' || m['category'] == _category;
      final searchMatch = m['name'].toString().toLowerCase().contains(_query.toLowerCase());
      return categoryMatch && searchMatch;
    }).toList();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Find the right equipment', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: forest)),
      const SizedBox(height: 6),
      const Text('Search available sample machinery and compare hourly rates.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 18),
      TextField(decoration: const InputDecoration(hintText: 'Search machinery...', prefixIcon: Icon(Icons.search)), onChanged: (v) => setState(() => _query = v)),
      const SizedBox(height: 14),
      Wrap(spacing: 8, children: ['All', 'Tractor', 'Harvester', 'Tillage'].map((c) => ChoiceChip(label: Text(c), selected: _category == c, selectedColor: const Color(0xFFDCE9D9), onSelected: (_) => setState(() => _category = c))).toList()),
      const SizedBox(height: 16),
      if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(25), child: Center(child: Text('No machinery found. Try another search.'))),
      ...filtered.map(_machineCard),
    ]);
  }

  Widget _machineCard(Map<String, dynamic> item) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: Color(0xFFE6EBDD))),
    child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: paleGreen, borderRadius: BorderRadius.circular(13)), child: Icon(item['icon'] as IconData, color: green, size: 30)),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: forest)),
        const SizedBox(height: 4),
        Text(item['detail'], style: const TextStyle(fontSize: 11, color: Colors.black54)),
        const SizedBox(height: 5),
        Text(item['price'], style: const TextStyle(fontWeight: FontWeight.bold, color: green)),
      ])),
      const SizedBox(width: 5),
      OutlinedButton(onPressed: () => _showInfo('${item['name']} selected', 'This is sample machinery data. Booking and owner availability will be connected in a later experiment.'), child: const Text('View')),
    ])),
  );

  Widget _recommendationPage() => _InputRecommendation(onSubmit: (crop, area, task, location) {
    _showInfo('Recommendation details saved', 'Crop: $crop\nField size: $area acres\nWork: $task\nLocation: $location\n\nThe app interface is ready. Intelligent matching logic will be added after database integration.');
  });

  Widget _costPage() => _CostEstimator(onEstimate: (hours, rate) {
    _showInfo('Estimated rental cost', '₹${(hours * rate).toStringAsFixed(2)}\n\nThis estimate excludes transport and operator charges.');
  });

  Widget _simplePage(String title, String description, IconData icon) => ListView(padding: const EdgeInsets.all(20), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Column(children: [
      CircleAvatar(radius: 35, backgroundColor: paleGreen, child: Icon(icon, color: green, size: 35)),
      const SizedBox(height: 15),
      Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: forest)),
      const SizedBox(height: 9),
      Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, height: 1.5)),
      const SizedBox(height: 18),
      const Chip(avatar: Icon(Icons.construction, size: 17), label: Text('Feature interface planned')),
    ])),
  ]);

  void _showInfo(String title, String message) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    ));
  }
}

class _InputRecommendation extends StatefulWidget {
  final void Function(String crop, String area, String task, String location) onSubmit;
  const _InputRecommendation({required this.onSubmit});
  @override
  State<_InputRecommendation> createState() => _InputRecommendationState();
}

class _InputRecommendationState extends State<_InputRecommendation> {
  final _area = TextEditingController();
  final _location = TextEditingController();
  String _crop = 'Rice';
  String _task = 'Ploughing';
  @override
  void dispose() { _area.dispose(); _location.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Smart Field-to-Machine Match', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: forest)),
    const SizedBox(height: 7),
    const Text('Enter your field details to prepare a suitable machinery recommendation.', style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 18),
    const Text('Crop'),
    const SizedBox(height: 7),
    DropdownButtonFormField<String>(initialValue: _crop, items: ['Rice', 'Wheat', 'Sugarcane', 'Cotton', 'Maize', 'Other'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => _crop = v); }),
    const SizedBox(height: 15),
    const Text('Field size (acres)'),
    const SizedBox(height: 7),
    TextField(controller: _area, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'e.g. 2.5', prefixIcon: Icon(Icons.landscape))),
    const SizedBox(height: 15),
    const Text('Required work'),
    const SizedBox(height: 7),
    DropdownButtonFormField<String>(initialValue: _task, items: ['Ploughing', 'Tillage', 'Sowing', 'Harvesting', 'Spraying', 'Transport'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => _task = v); }),
    const SizedBox(height: 15),
    const Text('Farm location'),
    const SizedBox(height: 7),
    TextField(controller: _location, decoration: const InputDecoration(hintText: 'Enter village / area', prefixIcon: Icon(Icons.location_on_outlined))),
    const SizedBox(height: 20),
    SizedBox(height: 50, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: forest), onPressed: () {
      if (_area.text.trim().isEmpty || double.tryParse(_area.text.trim()) == null || _location.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid field size and location.')));
        return;
      }
      widget.onSubmit(_crop, _area.text.trim(), _task, _location.text.trim());
    }, child: const Text('Find Suitable Machinery'))),
  ]);
}

class _CostEstimator extends StatefulWidget {
  final void Function(double hours, double rate) onEstimate;
  const _CostEstimator({required this.onEstimate});
  @override
  State<_CostEstimator> createState() => _CostEstimatorState();
}

class _CostEstimatorState extends State<_CostEstimator> {
  final _hours = TextEditingController(text: '2');
  final _rate = TextEditingController(text: '800');
  @override
  void dispose() { _hours.dispose(); _rate.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Transparent Cost Estimator', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: forest)),
    const SizedBox(height: 8),
    const Text('Calculate an approximate machinery rental amount before booking.', style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 20),
    const Text('Rental duration (hours)'),
    const SizedBox(height: 7),
    TextField(controller: _hours, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixIcon: Icon(Icons.schedule), hintText: 'Number of hours')),
    const SizedBox(height: 16),
    const Text('Rate per hour (₹)'),
    const SizedBox(height: 7),
    TextField(controller: _rate, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixIcon: Icon(Icons.currency_rupee), hintText: 'Hourly rate')),
    const SizedBox(height: 20),
    SizedBox(height: 50, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: forest), onPressed: () {
      final h = double.tryParse(_hours.text);
      final r = double.tryParse(_rate.text);
      if (h == null || r == null || h <= 0 || r < 0) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid duration and rate.')));
        return;
      }
      widget.onEstimate(h, r);
    }, child: const Text('Calculate Total'))),
  ]);
}

// Owner dashboard is included so the existing Owner login role continues to work.
class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({super.key});
  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  int _selected = 0;
  final List<String> _menu = ['Overview', 'My Machinery', 'Add Machinery', 'Booking Requests', 'Availability', 'Returns & Condition', 'Maintenance', 'Repair Network', 'Earnings', 'Notifications', 'My Profile'];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Owner • ${_menu[_selected]}')),
    drawer: Drawer(child: Column(children: [
      Container(width: double.infinity, color: forest, padding: const EdgeInsets.fromLTRB(20, 48, 20, 22), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Icon(Icons.agriculture, color: green, size: 32)),
        SizedBox(height: 12),
        Text('Machinery Owner', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        Text('Manage your equipment', style: TextStyle(color: Color(0xFFD9E9DC))),
      ])),
      Expanded(child: ListView.builder(itemCount: _menu.length, itemBuilder: (_, i) => ListTile(
        leading: Icon(_ownerIcons[i], color: _selected == i ? green : Colors.black54),
        title: Text(_menu[i], style: TextStyle(color: _selected == i ? green : Colors.black87, fontWeight: _selected == i ? FontWeight.bold : FontWeight.normal)),
        selected: _selected == i, selectedTileColor: paleGreen,
        onTap: () { setState(() => _selected = i); Navigator.pop(context); },
      ))),
      const Divider(height: 1),
      ListTile(leading: const Icon(Icons.logout), title: const Text('Logout'), onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LandingPage()), (_) => false)),
    ])),
    body: _ownerBody(),
  );

  static const List<IconData> _ownerIcons = [
    Icons.dashboard_outlined, Icons.agriculture, Icons.add_circle_outline, Icons.assignment_outlined,
    Icons.event_available, Icons.fact_check_outlined, Icons.build_outlined, Icons.handyman,
    Icons.currency_rupee, Icons.notifications_none, Icons.person_outline,
  ];

  Widget _ownerBody() {
    if (_selected == 0) return ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Welcome, Equipment Owner! 🚜', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text('Manage machinery, rental requests and equipment condition from one place.', style: TextStyle(color: Color(0xFFD9E9DC), height: 1.4)),
      ])),
      const SizedBox(height: 18),
      const Row(children: [
        Expanded(child: _OwnerStat(title: 'Listed Machines', value: '04', icon: Icons.agriculture)),
        SizedBox(width: 10),
        Expanded(child: _OwnerStat(title: 'Requests', value: '02', icon: Icons.assignment)),
      ]),
      const SizedBox(height: 12),
      const Row(children: [
        Expanded(child: _OwnerStat(title: 'Active Rentals', value: '01', icon: Icons.event_available)),
        SizedBox(width: 10),
        Expanded(child: _OwnerStat(title: 'Maintenance', value: '01', icon: Icons.build)),
      ]),
      const SizedBox(height: 20),
      _ownerAction('Add new machinery', Icons.add_circle_outline, 2),
      _ownerAction('Review booking requests', Icons.assignment_outlined, 3),
      _ownerAction('Update availability', Icons.event_available, 4),
    ]);
    final descriptions = [
      '', 'View and manage the machinery listed under your owner account.',
      'Add equipment details, rental price and availability. Database saving will be added later.',
      'Review incoming booking requests and accept or reject them after booking logic is connected.',
      'Manage dates and time slots when your machinery can be rented.',
      'Record return status and before/after equipment condition.',
      'Maintain service history, maintenance dates and usage records.',
      'Find mechanics and repair support for your machinery.',
      'View rental income summaries after payment integration.',
      'Booking, return and service reminders will appear here after notifications are connected.',
      'Manage your owner account and contact information.',
    ];
    if (_selected == 2) return _AddMachineryPage();
    return ListView(padding: const EdgeInsets.all(20), children: [
      CircleAvatar(radius: 34, backgroundColor: paleGreen, child: Icon(_ownerIcons[_selected], color: green, size: 34)),
      const SizedBox(height: 15),
      Text(_menu[_selected], textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: forest)),
      const SizedBox(height: 10),
      Text(descriptions[_selected], textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, height: 1.5)),
      const SizedBox(height: 16),
      const Center(child: Chip(avatar: Icon(Icons.construction, size: 17), label: Text('Feature interface planned'))),
    ]);
  }

  Widget _ownerAction(String title, IconData icon, int page) => Card(color: Colors.white, elevation: 0, child: ListTile(leading: Icon(icon, color: green), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), trailing: const Icon(Icons.chevron_right), onTap: () => setState(() => _selected = page)));
}

class _OwnerStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _OwnerStat({required this.title, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE6EBDD))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: green),
    const SizedBox(height: 8),
    Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: forest)),
    Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
  ]));
}

class _AddMachineryPage extends StatefulWidget {
  @override
  State<_AddMachineryPage> createState() => _AddMachineryPageState();
}

class _AddMachineryPageState extends State<_AddMachineryPage> {
  final _name = TextEditingController();
  final _rate = TextEditingController();
  String _category = 'Tractor';
  @override
  void dispose() { _name.dispose(); _rate.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Add Machinery', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: forest)),
    const SizedBox(height: 17),
    const Text('Machinery name'),
    const SizedBox(height: 7),
    TextField(controller: _name, decoration: const InputDecoration(hintText: 'e.g. Mini Tractor', prefixIcon: Icon(Icons.agriculture))),
    const SizedBox(height: 15),
    const Text('Category'),
    const SizedBox(height: 7),
    DropdownButtonFormField<String>(initialValue: _category, items: ['Tractor', 'Harvester', 'Tillage', 'Spraying', 'Other'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => _category = v); }),
    const SizedBox(height: 15),
    const Text('Rental price per hour (₹)'),
    const SizedBox(height: 7),
    TextField(controller: _rate, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Enter hourly price', prefixIcon: Icon(Icons.currency_rupee))),
    const SizedBox(height: 20),
    SizedBox(height: 50, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: forest), onPressed: () {
      if (_name.text.trim().isEmpty || double.tryParse(_rate.text) == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter machinery name and a valid hourly price.')));
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_name.text.trim()} details validated. Database saving will be implemented in Experiment 3.')));
      _name.clear(); _rate.clear();
    }, child: const Text('Save Machinery Details'))),
  ]);
}
