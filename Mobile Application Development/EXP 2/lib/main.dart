import 'package:flutter/material.dart';

// Original FarmOrbit Farmer Dashboard UI (EXP 2: Layout Managers & Event Listeners)
// Standalone frontend demonstration — no backend or database required.
const Color forest = Color(0xFF183D2A);
const Color green = Color(0xFF245C3A);
const Color cream = Color(0xFFF7F8F2);
const Color paleGreen = Color(0xFFEAF1E7);
const Color gold = Color(0xFFE6A83B);

void main() => runApp(const FarmOrbitLayoutsApp());

class FarmOrbitLayoutsApp extends StatelessWidget {
  const FarmOrbitLayoutsApp({super.key});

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
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selected = 0;
  String _category = 'All';
  String _query = '';
  int _notificationCount = 0;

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
  ];

  // Sample UI demonstration machinery for EXP 2 (matches reference screenshot)
  final List<Map<String, dynamic>> _machines = const [
    {
      'name': 'Tractor',
      'category': 'Tractor',
      'detail': 'For ploughing and field preparation',
      'price': '₹800 / hour',
      'icon': Icons.agriculture,
    },
    {
      'name': 'Harvester',
      'category': 'Harvester',
      'detail': 'For efficient crop harvesting',
      'price': '₹1500 / hour',
      'icon': Icons.precision_manufacturing,
    },
    {
      'name': 'Rotavator',
      'category': 'Tillage',
      'detail': 'For soil preparation and tilling',
      'price': '₹500 / hour',
      'icon': Icons.settings,
    },
    {
      'name': 'Cultivator',
      'category': 'Tillage',
      'detail': 'For loosening soil and weed control',
      'price': '₹600 / hour',
      'icon': Icons.handyman,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Farmer • ${_menu[_selected]}'),
        actions: [
          // Stack + Positioned badge demonstration with onPressed event listener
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

  Widget _buildDrawer() => Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 22),
              color: forest,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: green, size: 32),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Farmer Account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Welcome to FarmOrbit',
                    style: TextStyle(color: Color(0xFFD9E9DC)),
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
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logout tapped (EXP 2 standalone UI demo).'),
                    backgroundColor: forest,
                  ),
                );
              },
            ),
          ],
        ),
      );

  Widget _buildPage() {
    switch (_selected) {
      case 0:
        return _overview();
      case 1:
        return _machineryPage();
      case 2:
        return _recommendationPage();
      case 3:
        return _simplePage(
          'My Bookings',
          'Your booking requests and rental history appear here once connected to a database (implemented in EXP 3).',
          Icons.calendar_month,
        );
      case 4:
        return _simplePage(
          'Group Rental',
          'Coordinate with nearby farmers to share specialised machinery rental costs.',
          Icons.groups,
        );
      case 5:
        return _simplePage(
          'Find Operators',
          'Discover trained agricultural machinery operators for your work.',
          Icons.person_search,
        );
      case 6:
        return _simplePage(
          'Transport Coordination',
          'Coordinate machinery pickup and delivery with equipment owners.',
          Icons.local_shipping,
        );
      case 7:
        return _costPage();
      case 8:
        return _simplePage(
          'Notifications',
          _notificationCount == 0
              ? 'No alerts yet. Tap "View" on any machinery card to generate a demo alert.'
              : 'You have $_notificationCount machinery inquiry alert(s) from this session.',
          Icons.notifications,
        );
      default:
        return _simplePage(
          'My Profile',
          'Your farmer profile and field details are managed here in the database-backed EXP 3 app.',
          Icons.person,
        );
    }
  }

  Widget _overview() => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Container + Gradient + Column + Row + Expanded demonstration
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
                Row(
                  children: [
                    Icon(Icons.agriculture, color: gold, size: 42),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Find suitable machinery, compare rental costs and plan your farm work.',
                        style: TextStyle(color: Colors.white, height: 1.4),
                      ),
                    ),
                  ],
                ),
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
          // GridView.count demonstration with InkWell.onTap event listeners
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
          ..._machines.take(3).map(_machineCard),
          const SizedBox(height: 10),
          const Text(
            'FarmOrbit helps farmers access equipment without the high cost of ownership.',
            style: TextStyle(color: Colors.black54, height: 1.5),
          ),
        ],
      );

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
      final categoryMatch = _category == 'All' || m['category'] == _category;
      final query = _query.toLowerCase();
      final searchMatch = ['name', 'detail', 'category']
          .any((field) => m[field].toString().toLowerCase().contains(query));
      return categoryMatch && searchMatch;
    }).toList();

    final categories = ['All', 'Tractor', 'Harvester', 'Tillage'];

    return ListView(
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
          'Search available machinery and compare rates.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 18),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search machinery...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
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
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: Text('No machinery found. Try another search.'),
            ),
          )
        else
          ...filtered.map(_machineCard),
      ],
    );
  }

  Widget _machineCard(Map<String, dynamic> item) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: const BorderSide(color: Color(0xFFE6EBDD)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              // GestureDetector onTap demonstration on the machinery icon container
              GestureDetector(
                onTap: () {
                  setState(() => _notificationCount++);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${item['name']} (${item['price']}) selected.',
                      ),
                      backgroundColor: forest,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: paleGreen,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(item['icon'] as IconData, color: green, size: 30),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'].toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: forest,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['detail'].toString(),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item['price'].toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Flexible + OutlinedButton.onPressed demonstration
              Flexible(
                flex: 0,
                child: OutlinedButton(
                  onPressed: () {
                    setState(() => _notificationCount++);
                    _showInfo(
                      item['name'].toString(),
                      '${item['detail']}\nRate: ${item['price']}\n\nCategory: ${item['category']}\n\n(EXP 2 interactive layout & event listener demo)',
                    );
                  },
                  child: const Text('View'),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _recommendationPage() => _InputRecommendation(
        onSubmit: (crop, area, task, location) {
          _showInfo(
            'Recommendation details saved',
            'Crop: $crop\nField size: $area acres\nWork: $task\nLocation: $location\n\nThis demonstrates form layouts and event handling in EXP 2.',
          );
        },
      );

  Widget _costPage() => _CostEstimator(
        onEstimate: (hours, rate) {
          _showInfo(
            'Estimated rental cost',
            '₹${(hours * rate).toStringAsFixed(2)}\n\nThis estimate excludes transport and operator charges.',
          );
        },
      );

  Widget _simplePage(String title, String description, IconData icon) =>
      ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE6EBDD)),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: paleGreen,
                  child: Icon(icon, color: green, size: 35),
                ),
                const SizedBox(height: 15),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: forest,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54, height: 1.5),
                ),
                const SizedBox(height: 18),
                const Chip(
                  avatar: Icon(Icons.layers_outlined, size: 17),
                  label: Text('EXP 2 Layout Demonstration'),
                ),
              ],
            ),
          ),
        ],
      );

  void _showInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _InputRecommendation extends StatefulWidget {
  final void Function(String crop, String area, String task, String location)
      onSubmit;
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
  void dispose() {
    _area.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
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
            'Enter your field details to prepare a suitable machinery recommendation.',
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
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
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
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: forest,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (_area.text.trim().isEmpty ||
                    double.tryParse(_area.text.trim()) == null ||
                    _location.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a valid field size and location.'),
                    ),
                  );
                  return;
                }
                widget.onSubmit(
                  _crop,
                  _area.text.trim(),
                  _task,
                  _location.text.trim(),
                );
              },
              child: const Text('Find Suitable Machinery'),
            ),
          ),
        ],
      );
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
  void dispose() {
    _hours.dispose();
    _rate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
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
            'Calculate an approximate machinery rental amount before booking.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          const Text('Rental duration (hours)'),
          const SizedBox(height: 7),
          TextField(
            controller: _hours,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.schedule),
              hintText: 'Number of hours',
            ),
          ),
          const SizedBox(height: 16),
          const Text('Rate per hour (₹)'),
          const SizedBox(height: 7),
          TextField(
            controller: _rate,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.currency_rupee),
              hintText: 'Hourly rate',
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: forest,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final h = double.tryParse(_hours.text);
                final r = double.tryParse(_rate.text);
                if (h == null || r == null || h <= 0 || r < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter valid duration and rate.'),
                    ),
                  );
                  return;
                }
                widget.onEstimate(h, r);
              },
              child: const Text('Calculate Total'),
            ),
          ),
        ],
      );
}
