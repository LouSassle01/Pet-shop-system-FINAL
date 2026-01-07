import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:pos_application_system/services/database_helper.dart';
import 'models/database_models.dart';

// Color constants
const Color kHotPink = Color(0xFFFF91A4);
const Color kDarkGray = Color(0xFF1A1A1A);
const Color kBlack = Color(0xFF000000);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFF2A2A2A);
const String kLogoAssetPath = 'assets/images/aso_ashers_logo.jpg';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // SQLite doesn't work on web, so skip database initialization on web
  if (!kIsWeb) {
    try {
      await DatabaseHelper.instance.database;
    } catch (e) {
      debugPrint('Database initialization error: $e');
    }
  } else {
    debugPrint('Running on web - database initialization skipped');
  }
  
  runApp(const PosApp());
}

class PosApp extends StatelessWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Asher's Pet Needs & Supplies",
      theme: ThemeData(
        colorScheme: ColorScheme.dark(
          primary: kHotPink,
          surface: kDarkGray,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: kBlack,
      ),
      home: const WelcomeScreen(),
    );
  }
}

/// First screen with logo and Login / Signup buttons.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kDarkGray, kBlack],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.8 + (value.clamp(0.0, 1.0)* 0.2),
                    child: child,
                  ),
                );  
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LogoBadge(size: 200),
                const SizedBox(height: 48),
                SizedBox(
                  width: 200,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kHotPink,
                      foregroundColor: kWhite,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        _fadeRoute(const LoginScreen()),
                      );
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 200,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kWhite, width: 2),
                      foregroundColor: kWhite,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        _fadeRoute(const SignupScreen()),
                      );
                    },
                    child: const Text(
                      'Signup',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Login screen
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  String _role = 'Admin';
  bool _isLoading = false;
  bool _showPassword = false;

  Future<void> _handleLogin() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter username and password')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await DatabaseHelper.instance.getUserWithRole(
        usernameController.text,
        passwordController.text,
      );

      if (user != null && mounted) {
        Navigator.of(context).pushReplacement(
          _fadeRoute(
            MainShell(
              username: user.username,
              role: user.role,
            ),
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid username or password')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kDarkGray, kBlack],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Container(
            width: 450,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: kLightGray,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Hero(
                  tag: 'logo',
                  child: LogoBadge(size: 120),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: usernameController,
                  style: const TextStyle(color: kWhite),
                  decoration: _inputDecoration('Username'),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: passwordController,
                  obscureText: !_showPassword,
                  style: const TextStyle(color: kWhite),
                  decoration: _inputDecoration('Password').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off, color: kWhite),
                      onPressed: () {
                        setState(() => _showPassword = !_showPassword);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _labeledField(
                  label: 'Select Role:',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Color.fromARGB((0.5 * 255).toInt(), 255, 145, 164), width: 1),
                      color: kDarkGray,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _role,
                        dropdownColor: kDarkGray,
                        style: const TextStyle(color: kWhite),
                        icon: const Icon(Icons.arrow_drop_down_circle, color: kHotPink),
                        items: const [
                          DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                          DropdownMenuItem(value: 'Staff', child: Text('Staff')),
                          DropdownMenuItem(value: 'Cashier', child: Text('Cashier')),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _role = value);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kHotPink,
                      foregroundColor: kWhite,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: kWhite),
                          )
                        : const Text(
                            'Enter',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Signup screen
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _usernameController = TextEditingController(text: 'xXPet_ShopXx');
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _role = 'Admin';
  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  Future<void> _handleSignup() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final existingUser = await DatabaseHelper.instance.getUserByUsername(_usernameController.text);
      if (existingUser != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Username already exists')),
          );
        }
        return;
      }

      final user = User(
        username: _usernameController.text,
        password: _passwordController.text,
        role: _role,
      );

      await DatabaseHelper.instance.createUser(user);

      if (mounted) {
        Navigator.of(context).pushReplacement(
          _fadeRoute(
            MainShell(
              username: user.username,
              role: user.role,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kDarkGray, kBlack],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: 500,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kLightGray,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
              ),
        child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: kWhite),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                    ],
                  ),
                  const Center(
                    child: Hero(
                      tag: 'logo',
                      child: LogoBadge(size: 91),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _labeledField(
                    label: 'Create Username:',
                    child: TextField(
                      controller: _usernameController,
                      style: const TextStyle(color: kWhite),
                      decoration: _inputDecoration('Username'),
                    ),
                  ),
                  const SizedBox(height: 15),
                  _labeledField(
                    label: 'Create Password:',
                    child: TextField(
                      controller: _passwordController,
                      obscureText: !_showPassword,
                      style: const TextStyle(color: kWhite),
                      decoration: _inputDecoration('Password').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off, color: kWhite),
                          onPressed: () {
                            setState(() => _showPassword = !_showPassword);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  _labeledField(
                    label: 'Confirm Password:',
                    child: TextField(
                      controller: _confirmPasswordController,
                      obscureText: !_showConfirmPassword,
                      style: const TextStyle(color: kWhite),
                      decoration: _inputDecoration('Confirm Password').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(_showConfirmPassword ? Icons.visibility : Icons.visibility_off, color: kWhite),
                          onPressed: () {
                            setState(() => _showConfirmPassword = !_showConfirmPassword);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  _labeledField(
                    label: 'State Role:',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Color.fromARGB((0.5 * 255).toInt(), 255, 145, 164), width: 1),
                        color: kDarkGray,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _role,
                          dropdownColor: kDarkGray,
                          style: const TextStyle(color: kWhite),
                          icon: const Icon(Icons.arrow_drop_down_circle, color: kHotPink),
                          items: const [
                            DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                            DropdownMenuItem(value: 'Cashier', child: Text('Cashier')),
                            DropdownMenuItem(value: 'Staff', child: Text('Staff')),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _role = value);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Center(
                    child: SizedBox(
                      width: 220,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kHotPink,
                          foregroundColor: kWhite,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading ? null : _handleSignup,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: kWhite),
                              )
                            : const Text(
                                'Create Account',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Main POS shell with dark theme matching the reference
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.username, required this.role});

  final String username;
  final String role;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final List<CartItem> _cartItems = [];

  void _navigateToDashboard() {
    setState(() => _index = 0);
  }

  void _updateCart() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardContent(username: widget.username, role: widget.role),
      ProductsContent(
        username: widget.username,
        role: widget.role,
        cartItems: _cartItems,
        onCartUpdated: _updateCart,
      ),
      SettingsContent(username: widget.username, role: widget.role),
      HomeContent(username: widget.username, role: widget.role, onEnterPressed: _navigateToDashboard),
    ];

    return Scaffold(
      backgroundColor: kBlack,
      body: Row(
        children: [
          // Left Sidebar
          Container(
            width: 80,
            color: kLightGray,
            child: Column(
              children: [
                const SizedBox(height: 20),
                Hero(
                  tag: 'logo',
                  child: LogoBadge(size: 48),
                ),
                const SizedBox(height: 12),
                // Role Label
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.role == 'Admin' ? kWhite : Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.role,
                    style: const TextStyle(
                      color: kBlack,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _navIcon(
                  icon: Icons.home,
                  selected: _index == 0,
                  onTap: () => setState(() => _index = 0),
                ),
                _navIcon(
                  icon: Icons.grid_view_rounded,
                  selected: _index == 1,
                  onTap: () => setState(() => _index = 1),
                ),
                _navIcon(
                  icon: Icons.dashboard,
                  selected: _index == 3,
                  onTap: () => setState(() => _index = 3),
                ),
                _navIcon(
                  icon: Icons.settings,
                  selected: _index == 2,
                  onTap: () => setState(() => _index = 2),
                ),
                const Spacer(),
                _navIcon(
                  icon: Icons.logout,
                  selected: false,
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const WelcomeScreen(),
                      ),
                      (route) => false,
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: KeyedSubtree(
                key: ValueKey(_index),
                child: pages[_index],
              ),
            ),
          ),
          // Right Sidebar - Order Summary (only show on Products page)
          if (_index == 1)
            Container(
              width: 350,
              color: kLightGray,
              child: OrderSummaryPanel(
                cartItems: _cartItems,
                onCartUpdated: _updateCart,
                username: widget.username,
              ),
            ),
        ],
      ),
    );
  }

  Widget _navIcon({
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? kHotPink : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: selected ? kBlack : Color.fromARGB((0.7 * 255).toInt(), 255, 255, 255),
            size: 24,
          ),
        ),
      ),
    );
  }
}

/// Inventory System - Home content
class HomeContent extends StatefulWidget {
  const HomeContent({super.key, required this.username, required this.role, this.onEnterPressed});

  final String username;
  final String role;
  final VoidCallback? onEnterPressed;

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'name';
  int _totalProducts = 0;
  double _totalStockValue = 0;
  int _lowStockCount = 0;
  double _todaySales = 0;

  final List<String> _categories = ['All', 'Cat Food', 'Dog Food', 'Treats', 'Accessories'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final products = await DatabaseHelper.instance.getAllProducts();
      final stockValue = await DatabaseHelper.instance.getTotalStockValue();
      final lowStock = await DatabaseHelper.instance.getLowStockProducts();
      final sales = await DatabaseHelper.instance.getTodaySales();
      
      setState(() {
        _products = products;
        _filteredProducts = products;
        _totalProducts = products.length;
        _totalStockValue = stockValue;
        _lowStockCount = lowStock.length;
        _todaySales = sales;
        _isLoading = false;
      });
      _applyFilters();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    var filtered = List<Product>.from(_products);
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) =>
        p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (p.sku?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
      ).toList();
    }
    
    if (_selectedCategory != 'All') {
      filtered = filtered.where((p) => p.category == _selectedCategory).toList();
    }
    
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'name':
          return a.name.compareTo(b.name);
        case 'price':
          return a.price.compareTo(b.price);
        case 'stock':
          return a.quantity.compareTo(b.quantity);
        case 'date':
          return b.createdAt.compareTo(a.createdAt);
        default:
          return 0;
      }
    });
    
    setState(() => _filteredProducts = filtered);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kDarkGray,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: kHotPink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Inventory',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kBlack,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: widget.role == 'Admin' ? kWhite : Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.role,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kBlack,
                  ),
                ),
              ),
              const Spacer(),
              if (widget.role == 'Admin')
                ElevatedButton.icon(
                  onPressed: () => _showAddProductDialog(context),
                  icon: const Icon(Icons.add, color: kBlack),
                  label: const Text('Add Product', style: TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kHotPink,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          // Dashboard Metrics
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'Total Products',
                  value: '$_totalProducts',
                  icon: Icons.inventory_2,
                  color: kHotPink,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MetricCard(
                  title: 'Stock Value',
                  value: '₱${_totalStockValue.toStringAsFixed(2)}',
                  icon: Icons.attach_money,
                  color: kHotPink,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MetricCard(
                  title: 'Low Stock Items',
                  value: '$_lowStockCount',
                  icon: Icons.warning,
                  color: _lowStockCount > 0 ? Colors.orange : kHotPink,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MetricCard(
                  title: 'Today Sales',
                  value: '₱${_todaySales.toStringAsFixed(2)}',
                  icon: Icons.shopping_cart,
                  color: kHotPink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Search and Filters
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: kLightGray,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                      _applyFilters();
                    },
                    style: const TextStyle(color: kWhite),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search by name or SKU...',
                      hintStyle: TextStyle(color: Colors.grey),
                      icon: Icon(Icons.search, color: kHotPink),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: kLightGray,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    dropdownColor: kLightGray,
                    style: const TextStyle(color: kWhite),
                    items: _categories.map((cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    )).toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategory = value!);
                      _applyFilters();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: kLightGray,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sortBy,
                    dropdownColor: kLightGray,
                    style: const TextStyle(color: kWhite),
                    items: const [
                      DropdownMenuItem(value: 'name', child: Text('Sort by Name')),
                      DropdownMenuItem(value: 'price', child: Text('Sort by Price')),
                      DropdownMenuItem(value: 'stock', child: Text('Sort by Stock')),
                      DropdownMenuItem(value: 'date', child: Text('Sort by Date')),
                    ],
                    onChanged: (value) {
                      setState(() => _sortBy = value!);
                      _applyFilters();
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Products Table
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: kHotPink))
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: constraints.maxWidth,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: kLightGray,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: kDarkGray,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                  ),
                                  child: const Row(
                                    children: [
                                      Expanded(flex: 2, child: Text('Product', style: TextStyle(color: kWhite, fontWeight: FontWeight.bold))),
                                      Expanded(flex: 1, child: Text('SKU', style: TextStyle(color: kWhite, fontWeight: FontWeight.bold))),
                                      Expanded(flex: 1, child: Text('Category', style: TextStyle(color: kWhite, fontWeight: FontWeight.bold))),
                                      Expanded(flex: 1, child: Text('Stock', style: TextStyle(color: kWhite, fontWeight: FontWeight.bold))),
                                      Expanded(flex: 1, child: Text('Price', style: TextStyle(color: kWhite, fontWeight: FontWeight.bold))),
                                      Expanded(flex: 2, child: Center(child: Text('Actions', style: TextStyle(color: kWhite, fontWeight: FontWeight.bold)))),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: constraints.maxHeight - 60,
                                  child: _filteredProducts.isEmpty
                                      ? const Center(child: Text('No products found', style: TextStyle(color: Colors.grey)))
                                      : ListView.builder(
                                          itemCount: _filteredProducts.length,
                                          itemBuilder: (context, index) {
                                            final product = _filteredProducts[index];
                                            return _ProductRow(
                                              index: index,
                                              product: product,
                                              role: widget.role,
                                              onEdit: () => _showEditProductDialog(context, product),
                                              onDelete: () => _deleteProduct(product),
                                              onAddStock: () => _showAddStockDialog(context, product),
                                              onDeductStock: () => _showDeductStockDialog(context, product),
                                              onPurchase: () => _showPurchaseDialog(context, product),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddProductDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final skuController = TextEditingController();
    final priceController = TextEditingController();
    final costPriceController = TextEditingController();
    final quantityController = TextEditingController(text: '0');
    final minStockController = TextEditingController(text: '10');
    final supplierController = TextEditingController();
    String selectedCategory = 'Cat Food';

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kLightGray,
        title: const Text('Add Product', style: TextStyle(color: kWhite)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image placeholder for product image
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[600]!, width: 2),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Product Image\n(placeholder)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 12),
              TextField(controller: nameController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Product Name *')),
              const SizedBox(height: 12),
              TextField(controller: descriptionController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Description')),
              const SizedBox(height: 12),
              TextField(controller: skuController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('SKU')),
              const SizedBox(height: 12),
              TextField(controller: priceController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Price *')),
              const SizedBox(height: 12),
              TextField(controller: costPriceController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Cost Price')),
              const SizedBox(height: 12),
              TextField(controller: quantityController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Initial Quantity')),
              const SizedBox(height: 12),
              TextField(controller: minStockController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Minimum Stock')),
              const SizedBox(height: 12),
              TextField(controller: supplierController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Supplier')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                dropdownColor: kLightGray,
                style: const TextStyle(color: kWhite),
                decoration: _inputDecoration('Category *'),
                items: ['Cat Food', 'Dog Food', 'Treats', 'Accessories'].map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (value) => selectedCategory = value!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: kWhite))),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty || priceController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill required fields')));
                return;
              }
              final price = double.tryParse(priceController.text);
              final quantity = int.tryParse(quantityController.text);
              if (price == null || price < 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Price must be a non-negative number')));
                return;
              }
              if (quantity == null || quantity < 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid, non-negative quantity')));
                return;
              }
              try {
                final product = Product(
                  name: nameController.text,
                  description: descriptionController.text.isEmpty ? null : descriptionController.text,
                  sku: skuController.text.isEmpty ? null : skuController.text,
                  quantity: quantity,
                  minimumStock: int.tryParse(minStockController.text) ?? 10,
                  price: price,
                  costPrice: costPriceController.text.isEmpty ? null : double.tryParse(costPriceController.text),
                  category: selectedCategory,
                  supplier: supplierController.text.isEmpty ? null : supplierController.text,
                );
                await DatabaseHelper.instance.createProduct(product);
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product added successfully')));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: kHotPink),
            child: const Text('Add', style: TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProductDialog(BuildContext context, Product product) async {
    final nameController = TextEditingController(text: product.name);
    final descriptionController = TextEditingController(text: product.description ?? '');
    final skuController = TextEditingController(text: product.sku ?? '');
    final priceController = TextEditingController(text: product.price.toString());
    final costPriceController = TextEditingController(text: product.costPrice?.toString() ?? '');
    final minStockController = TextEditingController(text: product.minimumStock.toString());
    final supplierController = TextEditingController(text: product.supplier ?? '');
    String selectedCategory = product.category;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kLightGray,
        title: const Text('Edit Product', style: TextStyle(color: kWhite)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image placeholder for product image
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[600]!, width: 2),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Product Image\n(placeholder)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 12),
              TextField(controller: nameController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Product Name *')),
              const SizedBox(height: 12),
              TextField(controller: descriptionController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Description')),
              const SizedBox(height: 12),
              TextField(controller: skuController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('SKU')),
              const SizedBox(height: 12),
              TextField(controller: priceController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Price *')),
              const SizedBox(height: 12),
              TextField(controller: costPriceController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Cost Price')),
              const SizedBox(height: 12),
              TextField(controller: minStockController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Minimum Stock')),
              const SizedBox(height: 12),
              TextField(controller: supplierController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Supplier')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                dropdownColor: kLightGray,
                style: const TextStyle(color: kWhite),
                decoration: _inputDecoration('Category *'),
                items: ['Cat Food', 'Dog Food', 'Treats', 'Accessories'].map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (value) => selectedCategory = value!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: kWhite))),
          ElevatedButton(
            onPressed: () async {
              try {
                final updated = product.copyWith(
                  name: nameController.text,
                  description: descriptionController.text.isEmpty ? null : descriptionController.text,
                  sku: skuController.text.isEmpty ? null : skuController.text,
                  minimumStock: int.tryParse(minStockController.text) ?? 10,
                  price: double.tryParse(priceController.text) ?? product.price,
                  costPrice: costPriceController.text.isEmpty ? null : double.tryParse(costPriceController.text),
                  category: selectedCategory,
                  supplier: supplierController.text.isEmpty ? null : supplierController.text,
                );
                await DatabaseHelper.instance.updateProduct(updated);
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product updated successfully')));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: kHotPink),
            child: const Text('Update', style: TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kLightGray,
        title: const Text('Delete Product', style: TextStyle(color: kWhite)),
        content: Text('Are you sure you want to delete ${product.name}?', style: const TextStyle(color: kWhite)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: kWhite))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: kWhite)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await DatabaseHelper.instance.deleteProduct(product.id!);
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} deleted')));
        }
      } catch (e) {
        if (mounted) {34;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _showAddStockDialog(BuildContext context, Product product) async {
    final quantityController = TextEditingController();
    final reasonController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kLightGray,
        title: Text('Add Stock - ${product.name}', style: const TextStyle(color: kWhite)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Stock: ${product.quantity}', style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: quantityController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Quantity to Add *')),
            const SizedBox(height: 12),
            TextField(controller: reasonController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Reason (optional)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: kWhite))),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity < 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid, non-negative quantity')));
                return;
              }
              try {
                await DatabaseHelper.instance.createStockTransaction(StockTransaction(
                  productId: product.id!,
                  productName: product.name,
                  type: 'add',
                  quantity: quantity,
                  reason: reasonController.text.isEmpty ? 'Stock added' : reasonController.text,
                  createdBy: widget.username,
                ));
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added $quantity units to ${product.name}')));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: kHotPink),
            child: const Text('Add Stock', style: TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeductStockDialog(BuildContext context, Product product) async {
    final quantityController = TextEditingController();
    final reasonController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kLightGray,
        title: Text('Deduct Stock - ${product.name}', style: const TextStyle(color: kWhite)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Stock: ${product.quantity}', style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: quantityController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Quantity to Deduct *')),
            const SizedBox(height: 12),
            TextField(controller: reasonController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Reason (optional)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: kWhite))),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity <= 0 || quantity < 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid, non-negative quantity')));
                return;
              }
              if (quantity > product.quantity) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Insufficient stock')));
                return;
              }
              try {
                await DatabaseHelper.instance.createStockTransaction(StockTransaction(
                  productId: product.id!,
                  productName: product.name,
                  type: 'deduct',
                  quantity: quantity,
                  reason: reasonController.text.isEmpty ? 'Stock deducted' : reasonController.text,
                  createdBy: widget.username,
                ));
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deducted $quantity units from ${product.name}')));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: kHotPink),
            child: const Text('Deduct Stock', style: TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _showPurchaseDialog(BuildContext context, Product product) async {
    final quantityController = TextEditingController();
    final costPriceController = TextEditingController();
    final supplierController = TextEditingController();
    final notesController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kLightGray,
        title: Text('Purchase - ${product.name}', style: const TextStyle(color: kWhite)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: quantityController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Quantity *')),
            const SizedBox(height: 12),
            TextField(controller: costPriceController, keyboardType: TextInputType.number, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Cost Price per Unit *')),
            const SizedBox(height: 12),
            TextField(controller: supplierController, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Supplier')),
            const SizedBox(height: 12),
            TextField(controller: notesController, maxLines: 3, style: const TextStyle(color: kWhite), decoration: _inputDecoration('Notes')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: kWhite))),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              final costPrice = double.tryParse(costPriceController.text);
              if (quantity == null || quantity <= 0 || costPrice == null || costPrice <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid quantity and cost price')));
                return;
              }
              try {
                await DatabaseHelper.instance.createPurchase(Purchase(
                  productId: product.id!,
                  productName: product.name,
                  quantity: quantity,
                  costPrice: costPrice,
                  total: quantity * costPrice,
                  supplier: supplierController.text.isEmpty ? null : supplierController.text,
                  notes: notesController.text.isEmpty ? null : notesController.text,
                  createdBy: widget.username,
                ));
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Purchase recorded for ${product.name}')));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: kHotPink),
            child: const Text('Record Purchase', style: TextStyle(color: kBlack, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value, required this.icon, required this.color});

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kLightGray,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.index,
    required this.product,
    required this.role,
    required this.onEdit,
    required this.onDelete,
    required this.onAddStock,
    required this.onDeductStock,
    required this.onPurchase,
  });

  final int index;
  final Product product;
  final String role;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddStock;
  final VoidCallback onDeductStock;
  final VoidCallback onPurchase;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color.fromARGB((0.1 * 255).toInt(), 255, 145, 164)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: kHotPink.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kHotPink.withOpacity(0.5), width: 1),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: TextStyle(
                          color: kWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (product.description != null)
                        Text(
                          product.description!,
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              product.sku ?? 'N/A',
              style: const TextStyle(color: kWhite, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              product.category,
              style: const TextStyle(color: kWhite, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 1,
            child: Row(
              children: [
                Text(
                  '${product.quantity}',
                  style: TextStyle(
                    color: product.isLowStock ? Colors.orange : kWhite,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (product.isLowStock)
                  const Icon(Icons.warning, color: Colors.orange, size: 16),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '₱${product.price.toStringAsFixed(2)}',
              style: const TextStyle(color: kHotPink, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (role == 'Admin')
                  IconButton(
                    icon: const Icon(Icons.edit, color: kHotPink, size: 18),
                    onPressed: onEdit,
                    tooltip: 'Edit',
                  ),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.green, size: 18),
                  onPressed: onAddStock,
                  tooltip: 'Add Stock',
                ),
                IconButton(
                  icon: const Icon(Icons.remove, color: Colors.red, size: 18),
                  onPressed: onDeductStock,
                  tooltip: 'Deduct Stock',
                ),
                if (role == 'Admin')
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                    onPressed: onDelete,
                    tooltip: 'Delete',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dashboard content
class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key, required this.username, required this.role});

  final String username;
  final String role;

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  double _totalSales = 0;
  int _ordersToday = 0;
  int _productCount = 0;
  bool _isLoading = true;
  List<Order> _recentOrders = [];
  String _salesRange = 'Week';
  List<_SalesPoint> _salesBarData = [];

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);
    try {
      final sales = await DatabaseHelper.instance.getTodaySales();
      final orders = await DatabaseHelper.instance.getTodayOrderCount();
      final products = await DatabaseHelper.instance.getProductCount();
      final ordersList = await DatabaseHelper.instance.getOrdersByDate(DateTime.now());
      await _loadSalesOverview(_salesRange);

      setState(() {
        _totalSales = sales;
        _ordersToday = orders;
        _productCount = products;
        _recentOrders = ordersList.take(4).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadSalesOverview(String range) async {
    DateTime now = DateTime.now();
    DateTime start;
    DateTime end;

    if (range == 'Today') {
      start = DateTime(now.year, now.month, now.day);
      end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else if (range == 'Week') {
      start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
      end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else if (range == 'Month') {
      start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
      end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else {
      // Year
      start = DateTime(now.year, 1, 1);
      end = DateTime(now.year, 12, 31, 23, 59, 59);
    }

    final raw = await DatabaseHelper.instance.getSalesTotalsByDateRange(start, end);

    // Build default timeline buckets
    List<DateTime> buckets;
    if (range == 'Today') {
      buckets = [DateTime(now.year, now.month, now.day)];
    } else if (range == 'Week') {
      buckets = List.generate(7, (i) => start.add(Duration(days: i)));
    } else if (range == 'Month') {
      buckets = List.generate(30, (i) => start.add(Duration(days: i)));
    } else {
      // Year -> months
      buckets = List.generate(12, (i) => DateTime(now.year, i + 1, 1));
    }

    Map<String, double> lookup = {};
    for (final row in raw) {
      final dateStr = row['sale_date'] as String?;
      if (dateStr == null) continue;
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      lookup[dateStr] = total;
    }

    List<_SalesPoint> points = buckets.map((d) {
      double val;
      String label;
      if (range == 'Year') {
        label = '${d.month.toString().padLeft(2, '0')}/${d.year.toString().substring(2)}';
        // sum all days in that month from lookup
        val = lookup.entries
            .where((e) {
              DateTime parsed = DateTime.parse(e.key);
              return parsed.year == d.year && parsed.month == d.month;
            })
            .fold(0.0, (p, e) => p + e.value);
      } else {
        label = '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
        val = lookup[d.toIso8601String().split('T').first] ?? 0.0;
      }
      return _SalesPoint(label: label, value: val);
    }).toList();

    setState(() {
      _salesRange = range;
      _salesBarData = points;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kDarkGray,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: kHotPink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kBlack,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: widget.role == 'Admin' ? kWhite : Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.role,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: kHotPink))
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats Cards Row
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                title: 'Total Sales',
                                value: '₱${_totalSales.toStringAsFixed(2)}',
                                icon: Icons.attach_money,
                                color: kHotPink,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _StatCard(
                                title: 'Orders Today',
                                value: '$_ordersToday',
                                icon: Icons.shopping_cart,
                                color: kHotPink,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _StatCard(
                                title: 'Products',
                                value: '$_productCount',
                                icon: Icons.inventory,
                                color: kHotPink,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _StatCard(
                                title: 'Customers',
                                value: '89',
                                icon: Icons.people,
                                color: kHotPink,
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 24),
                  // Charts/Graphs Section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: kLightGray,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Sales Overview',
                                  style: TextStyle(
                                    color: kWhite,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: kDarkGray,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _salesRange,
                                      dropdownColor: kDarkGray,
                                      style: const TextStyle(color: kWhite),
                                      items: const [
                                        DropdownMenuItem(value: 'Today', child: Text('Today')),
                                        DropdownMenuItem(value: 'Week', child: Text('Week')),
                                        DropdownMenuItem(value: 'Month', child: Text('Month')),
                                        DropdownMenuItem(value: 'Year', child: Text('Year')),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          _loadSalesOverview(val);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _SalesLineChart(data: _salesBarData),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: kLightGray,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Recent Orders',
                                style: TextStyle(
                                  color: kWhite,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_recentOrders.isEmpty)
                                const Center(
                                  child: Text(
                                    'No orders today',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              else
                                ..._recentOrders.map((order) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _RecentOrderItem(
                                      orderId: order.orderNumber,
                                      amount: '₱${order.total.toStringAsFixed(2)}',
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Product Categories Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: kLightGray,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Top Selling Categories',
                          style: TextStyle(
                            color: kWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _CategoryCard(name: 'Cat Food', sales: '₱4,200', percentage: 65),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _CategoryCard(name: 'Dog Food', sales: '₱3,800', percentage: 58),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _CategoryCard(name: 'Treats', sales: '₱2,100', percentage: 32),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _CategoryCard(name: 'Accessories', sales: '₱2,350', percentage: 36),
                            ),
                          ],
                        ),
                      ],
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kLightGray,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrderItem extends StatelessWidget {
  const _RecentOrderItem({required this.orderId, required this.amount});

  final String orderId;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kDarkGray,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            orderId,
            style: const TextStyle(color: kWhite, fontSize: 14),
          ),
          Text(
            amount,
            style: const TextStyle(color: kHotPink, fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _SalesPoint {
  final String label;
  final double value;

  _SalesPoint({required this.label, required this.value});
}

class _SalesLineChart extends StatelessWidget {
  const _SalesLineChart({required this.data});

  final List<_SalesPoint> data;

  @override
  Widget build(BuildContext context) {
    final maxVal = data.isNotEmpty ? data.map((e) => e.value).reduce((a, b) => a > b ? a : b) : 0.0;
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: kDarkGray,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      child: data.isEmpty
          ? const Center(child: Text('No sales data', style: TextStyle(color: Colors.grey)))
          : CustomPaint(
              painter: _LineChartPainter(data: data, maxValue: maxVal),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox.shrink(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: data.map((point) {
                      return Expanded(
                        child: Text(
                          point.label,
                          style: const TextStyle(color: Colors.grey, fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({required this.data, required this.maxValue});

  final List<_SalesPoint> data;
  final double maxValue;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || maxValue == 0) return;

    final paint = Paint()
      ..color = kHotPink
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = kHotPink
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..strokeWidth = 1;

    // Draw grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height - 40 - (i * (size.height - 60) / 4);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Calculate points
    final points = <Offset>[];
    final spacing = (size.width - 24) / (data.length - 1);
    final chartHeight = size.height - 60;

    for (int i = 0; i < data.length; i++) {
      final x = 12 + (i * spacing);
      final normalizedValue = maxValue > 0 ? (data[i].value / maxValue) : 0.0;
      final y = size.height - 30 - (normalizedValue * chartHeight);
      points.add(Offset(x, y));
    }

    // Draw line connecting points
    if (points.length > 1) {
      final path = Path();
      path.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    // Draw points and value labels
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      // Draw circle at point
      canvas.drawCircle(point, 5, pointPaint);
      canvas.drawCircle(point, 5, Paint()..color = kDarkGray..style = PaintingStyle.stroke..strokeWidth = 2);

      // Draw value label above point
      final textPainter = TextPainter(
        text: TextSpan(
          text: data[i].value.toStringAsFixed(0),
          style: const TextStyle(color: kWhite, fontSize: 10, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(point.dx - textPainter.width / 2, point.dy - 20),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.name, required this.sales, required this.percentage});

  final String name;
  final String sales;
  final int percentage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kDarkGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(color: kWhite, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            sales,
            style: const TextStyle(color: kHotPink, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100.0,
            backgroundColor: kLightGray,
            valueColor: AlwaysStoppedAnimation<Color>(kHotPink),
            minHeight: 8,
          ),
          const SizedBox(height: 4),
          Text(
            '$percentage%',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Products content with dark POS design
class ProductsContent extends StatefulWidget {
  const ProductsContent({
    super.key,
    required this.username,
    required this.role,
    required this.cartItems,
    required this.onCartUpdated,
  });

  final String username;
  final String role;
  final List<CartItem> cartItems;
  final VoidCallback onCartUpdated;

  @override
  State<ProductsContent> createState() => _ProductsContentState();
}

class _ProductsContentState extends State<ProductsContent> {
  int _selectedCategory = 0;
  final _searchController = TextEditingController();
  List<Product> _products = [];
  bool _isLoading = true;

  final List<String> _categories = ['Cat Food', 'Dog Food', 'Treats', 'Accessories'];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await DatabaseHelper.instance.getAllProducts();
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _addToCart(Product product) {
    final existingIndex = widget.cartItems.indexWhere((item) => item.product.id == product.id);
    final currentQtyInCart = existingIndex >= 0 ? widget.cartItems[existingIndex].quantity : 0;
    if (currentQtyInCart + 1 > product.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Not enough stock for ${product.name}')),
      );
      return;
    }
    if (existingIndex >= 0) {
      widget.cartItems[existingIndex].quantity++;
    } else {
      widget.cartItems.add(CartItem(product: product, quantity: 1));
    }
    widget.onCartUpdated();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _products
        .where((p) => p.category == _categories[_selectedCategory])
        .where((p) => p.name.toLowerCase().contains(_searchController.text.toLowerCase()))
        .toList();

    return Container(
      color: kDarkGray,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            color: kLightGray,
            child: Row(
              children: [
                Text(
                  DateTime.now().toString().split(' ')[0],
                  style: const TextStyle(color: kWhite, fontSize: 16),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.role == 'Admin' ? kWhite : Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.role,
                    style: const TextStyle(
                      color: kBlack,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                if (widget.cartItems.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: kDarkGray,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          "${widget.username}'s Order: ${widget.cartItems.length} items",
                          style: const TextStyle(color: kWhite),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.close, color: kHotPink, size: 20),
                          onPressed: () {
                            widget.cartItems.clear();
                            widget.onCartUpdated();
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          // Main content area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: kLightGray,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(color: kWhite),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search item by name',
                        hintStyle: TextStyle(color: Colors.grey),
                        suffixIcon: Icon(Icons.search, color: kHotPink),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Category buttons
                  SizedBox(
                    height: 130,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final isSelected = _selectedCategory == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: InkWell(
                            onTap: () => setState(() => _selectedCategory = index),
                            child: Container(
                              width: 140,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected ? kHotPink : kLightGray,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected 
                                        ? Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)
                                        : Color.fromARGB((0.2 * 255).toInt(), 255, 145, 164),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.pets,
                                    color: isSelected ? kBlack : Color.fromARGB((0.7 * 255).toInt(), 255, 255, 255),
                                    size: 32,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _categories[index],
                                    style: TextStyle(
                                      color: isSelected ? kBlack : Color.fromARGB((0.7 * 255).toInt(), 255, 255, 255),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${_categories[index] == 'All' ? _products.length : _products.where((p) => p.category == _categories[index]).length} options',
                                    style: TextStyle(
                                      color: isSelected ? kBlack : Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Products grid
                  const Text(
                    'Popular products',
                    style: TextStyle(
                      color: kWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator(color: kHotPink))
                        : GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.75,
                            ),
                            itemCount: filteredProducts.length + 1,
                            itemBuilder: (context, index) {
                              if (index == filteredProducts.length) {
                                return DottedAddCard(onTap: () {});
                              }
                              return ProductCard(
                                product: filteredProducts[index],
                                onAdd: () => _addToCart(filteredProducts[index]),
                              );
                            },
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

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onAdd});

  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: kLightGray,
        border: Border.all(color: Color.fromARGB((0.2 * 255).toInt(), 255, 145, 164), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                color: kDarkGray,
              ),
              child: const Icon(Icons.pets, size: 60, color: kHotPink),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
        child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    color: kWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.quantity} g',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₱${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: kHotPink,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      InkWell(
                        onTap: onAdd,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.green,
                          ),
                          child: const Icon(Icons.add, color: kWhite, size: 16),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DottedAddCard extends StatelessWidget {
  const DottedAddCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164),
            style: BorderStyle.solid,
            width: 2,
          ),
          color: kLightGray,
        ),
        child: const Center(
          child: Icon(Icons.add, color: kHotPink, size: 40),
        ),
      ),
    );
  }
}

/// Order Summary Panel
class OrderSummaryPanel extends StatefulWidget {
  const OrderSummaryPanel({
    super.key,
    required this.cartItems,
    required this.onCartUpdated,
    required this.username,
  });

  final List<CartItem> cartItems;
  final VoidCallback onCartUpdated;
  final String username;

  @override
  State<OrderSummaryPanel> createState() => _OrderSummaryPanelState();
}

class _OrderSummaryPanelState extends State<OrderSummaryPanel> {
  final _tableController = TextEditingController();
  final _customerController = TextEditingController();
  final _commentController = TextEditingController();
  bool _isPlacingOrder = false;

  double get _subtotal {
    return widget.cartItems.fold(0.0, (sum, item) => sum + item.total);
  }

  double get _tax {
    return _subtotal * 0.12;
  }

  double get _total {
    return _subtotal + _tax;
  }

  Future<void> _placeOrder() async {
    if (widget.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart is empty')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final orderNumber = '#${DateTime.now().millisecondsSinceEpoch}';
      final order = Order(
        orderNumber: orderNumber,
        tableNumber: _tableController.text.isEmpty ? null : _tableController.text,
        customerName: _customerController.text.isEmpty ? null : _customerController.text,
        comment: _commentController.text.isEmpty ? null : _commentController.text,
        subtotal: _subtotal,
        tax: _tax,
        total: _total,
        status: 'completed',
        createdBy: widget.username,
      );

      final orderId = await DatabaseHelper.instance.createOrder(order);

      for (var cartItem in widget.cartItems) {
        // Prevent ordering more than stock just in case
        if (cartItem.quantity > cartItem.product.quantity) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Not enough stock for ${cartItem.product.name}')),
          );
          setState(() => _isPlacingOrder = false);
          return;
        }

        await DatabaseHelper.instance.createOrderItem(
          OrderItem(
            orderId: orderId,
            productId: cartItem.product.id!,
            productName: cartItem.product.name,
            quantity: cartItem.quantity,
            price: cartItem.product.price,
            total: cartItem.total,
          ),
        );

        // Deduct stock
        await DatabaseHelper.instance.updateProductStock(cartItem.product.id!, -cartItem.quantity);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order $orderNumber placed successfully!')),
        );
        _tableController.clear();
        _customerController.clear();
        _commentController.clear();
        widget.cartItems.clear();
        widget.onCartUpdated();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error placing order: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _tableController,
                style: const TextStyle(color: kWhite),
                decoration: InputDecoration(
                  labelText: 'Select Table',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: kDarkGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)), 
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kHotPink),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _customerController,
                style: const TextStyle(color: kWhite),
                decoration: InputDecoration(
                  labelText: "Customer's name",
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: kDarkGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kHotPink),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: widget.cartItems.isEmpty
              ? Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kDarkGray,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      'There is nothing here...',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: widget.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = widget.cartItems[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kDarkGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '₱${item.product.price.toStringAsFixed(0)} x ${item.quantity}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, color: kHotPink, size: 20),
                                onPressed: () {
                                  if (item.quantity > 1) {
                                    widget.cartItems[index].quantity--;
                                  } else {
                                    widget.cartItems.removeAt(index);
                                  }
                                  widget.onCartUpdated();
                                },
                              ),
                              SizedBox(
                                width: 42,
                                child: TextField(
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: kWhite),
                                  keyboardType: TextInputType.number,
                                  controller: TextEditingController(text: item.quantity.toString()),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                    filled: true,
                                    fillColor: kLightGray,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  onSubmitted: (val) {
                                    final qty = int.tryParse(val);
                                    if (qty == null || qty <= 0) {
                                      return;
                                    }
                                    if (qty > item.product.quantity) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Only ${item.product.quantity} in stock for ${item.product.name}')),
                                      );
                                      widget.cartItems[index].quantity = item.product.quantity;
                                    } else {
                                      widget.cartItems[index].quantity = qty;
                                    }
                                    widget.onCartUpdated();
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, color: kHotPink, size: 20),
                                onPressed: () {
                                  if (item.quantity + 1 > item.product.quantity) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Not enough stock for ${item.product.name}')),
                                    );
                                    return;
                                  }
                                  widget.cartItems[index].quantity++;
                                  widget.onCartUpdated();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '₱${item.total.toStringAsFixed(0)}',
                            style: const TextStyle(color: kHotPink, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal', style: TextStyle(color: kWhite)),
                  Text('₱${_subtotal.toStringAsFixed(2)}', style: const TextStyle(color: kWhite)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tax', style: TextStyle(color: kWhite)),
                  Text('₱${_tax.toStringAsFixed(2)}', style: const TextStyle(color: kWhite)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(color: kWhite, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    '₱${_total.toStringAsFixed(2)}',
                    style: const TextStyle(color: kHotPink, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _commentController,
                style: const TextStyle(color: kWhite),
                decoration: InputDecoration(
                  labelText: 'Add special comment',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: kDarkGray,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kHotPink),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kHotPink,
                    foregroundColor: kBlack,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isPlacingOrder ? null : _placeOrder,
                  child: _isPlacingOrder
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: kBlack),
                        )
                      : const Text(
                          'Place order',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Settings content
class SettingsContent extends StatefulWidget {
  SettingsContent({super.key, required this.username, required this.role});
  final String username;
  final String role;
  @override
  State<SettingsContent> createState() => _SettingsContentState();
}

class _SettingsContentState extends State<SettingsContent> {
  final _newUsernameController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kDarkGray,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: kHotPink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kBlack,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: widget.role == 'Admin' ? kWhite : Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.role,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Expanded(
            child: Center(
              child: Container(
                width: 520,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: kLightGray,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164), width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Change Credentials:',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kWhite,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Username: $widget.username',
                      style: const TextStyle(color: kWhite, fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _newUsernameController,
                      style: const TextStyle(color: kWhite),
                      decoration: _inputDecoration('New Username:'),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _newPasswordController,
                      obscureText: !_showNewPassword,
                      style: const TextStyle(color: kWhite),
                      decoration: _inputDecoration('New Password:').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(_showNewPassword ? Icons.visibility : Icons.visibility_off, color: kWhite),
                          onPressed: () {
                            setState(() => _showNewPassword = !_showNewPassword);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _confirmPasswordController,
                      obscureText: !_showConfirmPassword,
                      style: const TextStyle(color: kWhite),
                      decoration: _inputDecoration('Re-type new password:').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(_showConfirmPassword ? Icons.visibility : Icons.visibility_off, color: kWhite),
                          onPressed: () {
                            setState(() => _showConfirmPassword = !_showConfirmPassword);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: SizedBox(
                        width: 220,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kHotPink,
                            foregroundColor: kBlack,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            // Validation
                            final newUsername = _newUsernameController.text.trim();
                            final newPassword = _newPasswordController.text;
                            final confirmPassword = _confirmPasswordController.text;
                            if (newUsername.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill all fields'), backgroundColor: kHotPink),
                              );
                              return;
                            }
                            if (newPassword != confirmPassword) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Passwords do not match'), backgroundColor: kHotPink),
                              );
                              return;
                            }
                            try {
                              final db = DatabaseHelper.instance;
                              // Check for duplicate username
                              final existing = await db.getUserByUsername(newUsername);
                              if (existing != null && newUsername != widget.username) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Username already exists'), backgroundColor: kHotPink),
                                );
                                return;
                              }
                              final user = await db.getUserByUsername(widget.username);
                              if (user == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('User not found.'), backgroundColor: kHotPink),
                                );
                                return;
                              }
                              await DatabaseHelper.instance.updateUser(
                                User(
                                  id: user.id,
                                  username: newUsername,
                                  password: newPassword,
                                  role: user.role,
                                  createdAt: user.createdAt,
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Credentials updated successfully!'), backgroundColor: kHotPink),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e'), backgroundColor: kHotPink),
                              );
                            }
                          },
                          child: const Text(
                            'Change Credentials',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.delete_forever, color: kWhite),
                      label: const Text('Reset All Sales/Orders Records', style: TextStyle(color: kWhite, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Confirm Reset'),
                            content: const Text('This will delete ALL sales history (orders and purchases). This action is irreversible. Continue?'),
                            actions: [
                              TextButton(
                                child: const Text('Cancel'),
                                onPressed: () => Navigator.pop(ctx, false),
                              ),
                              ElevatedButton(
                                child: const Text('Confirm'),
                                onPressed: () => Navigator.pop(ctx, true),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await DatabaseHelper.instance.resetSalesAndOrders();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('All sales, orders, and purchases have been reset.'), backgroundColor: Colors.red)
                            );
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Shared widgets and helpers

/// Circular widget that renders the Asher's Pet Needs logo image.
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, this.size = 180});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            kLogoAssetPath,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration(String label) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.grey),
    filled: true,
    fillColor: kDarkGray,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Color.fromARGB((0.3 * 255).toInt(), 255, 145, 164)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kHotPink, width: 2),
    ),
  );
}

Widget _labeledField({required String label, required Widget child}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(color: kWhite, fontSize: 14, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}

PageRouteBuilder<T> _fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}
