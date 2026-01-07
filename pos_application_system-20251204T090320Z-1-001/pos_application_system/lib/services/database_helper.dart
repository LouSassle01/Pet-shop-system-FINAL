import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/database_models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pos_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        sku TEXT,
        quantity INTEGER NOT NULL DEFAULT 0,
        minimum_stock INTEGER NOT NULL DEFAULT 10,
        price REAL NOT NULL,
        cost_price REAL,
        category TEXT NOT NULL,
        supplier TEXT,
        image_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_number TEXT NOT NULL UNIQUE,
        table_number TEXT,
        customer_name TEXT,
        comment TEXT,
        subtotal REAL NOT NULL,
        tax REAL NOT NULL,
        total REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        created_by TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        total REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE purchases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        cost_price REAL NOT NULL,
        total REAL NOT NULL,
        supplier TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        created_by TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE stock_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        type TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        reason TEXT,
        created_at TEXT NOT NULL,
        created_by TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'role': 'Admin',
      'created_at': DateTime.now().toIso8601String(),
    });

    final sampleProducts = [
      {'name': 'Creamy Cat Treat', 'quantity': 100, 'price': 55.0, 'category': 'Cat Food'},
      {'name': 'Cat Tuna', 'quantity': 100, 'price': 65.0, 'category': 'Cat Food'},
      {'name': 'Crunchy Cat Treat', 'quantity': 100, 'price': 50.0, 'category': 'Cat Food'},
      {'name': 'Catnip', 'quantity': 100, 'price': 45.0, 'category': 'Cat Food'},
      {'name': 'Dog Treat', 'quantity': 100, 'price': 55.0, 'category': 'Dog Food'},
      {'name': 'Princess Cat Food', 'quantity': 100, 'price': 45.0, 'category': 'Cat Food'},
      {'name': 'Goodest Cat Food', 'quantity': 100, 'price': 45.0, 'category': 'Cat Food'},
      {'name': 'Cat Litter', 'quantity': 100, 'price': 110.0, 'category': 'Accessories'},
    ];

    for (var product in sampleProducts) {
      await db.insert('products', {
        ...product,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<int> createProduct(Product product) async {
    final db = await database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final result = await db.query('products', orderBy: 'name ASC');
    return result.map((map) => Product.fromMap(map)).toList();
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'name ASC',
    );
    return result.map((map) => Product.fromMap(map)).toList();
  }

  Future<Product?> getProduct(int id) async {
    final db = await database;
    final result = await db.query('products', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createOrder(Order order) async {
    final db = await database;
    return await db.insert('orders', order.toMap());
  }

  Future<List<Order>> getAllOrders() async {
    final db = await database;
    final result = await db.query('orders', orderBy: 'created_at DESC');
    return result.map((map) => Order.fromMap(map)).toList();
  }

  Future<List<Order>> getOrdersByDate(DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day).toIso8601String();
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59).toIso8601String();
    final result = await db.query(
      'orders',
      where: 'created_at >= ? AND created_at <= ?',
      whereArgs: [startOfDay, endOfDay],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => Order.fromMap(map)).toList();
  }

  Future<Order?> getOrder(int id) async {
    final db = await database;
    final result = await db.query('orders', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Order.fromMap(result.first);
  }

  Future<int> updateOrder(Order order) async {
    final db = await database;
    return await db.update('orders', order.toMap(), where: 'id = ?', whereArgs: [order.id]);
  }

  Future<int> deleteOrder(int id) async {
    final db = await database;
    return await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createOrderItem(OrderItem item) async {
    final db = await database;
    return await db.insert('order_items', item.toMap());
  }

  Future<List<OrderItem>> getOrderItems(int orderId) async {
    final db = await database;
    final result = await db.query('order_items', where: 'order_id = ?', whereArgs: [orderId]);
    return result.map((map) => OrderItem.fromMap(map)).toList();
  }

  Future<int> createUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await database;
    final result = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<bool> validateUser(String username, String password) async {
    final user = await getUserByUsername(username);
    return user != null && user.password == password;
  }

  Future<User?> getUserWithRole(String username, String password) async {
    final user = await getUserByUsername(username);
    if (user != null && user.password == password) {
      return user;
    }
    return null;
  }

  Future<double> getTotalSales() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(total) as total FROM orders WHERE status = ?',
      ['completed'],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTodaySales() async {
    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day).toIso8601String();
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();
    final result = await db.rawQuery(
      'SELECT SUM(total) as total FROM orders WHERE status = ? AND created_at >= ? AND created_at <= ?',
      ['completed', startOfDay, endOfDay],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<int> getTodayOrderCount() async {
    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day).toIso8601String();
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM orders WHERE created_at >= ? AND created_at <= ?',
      [startOfDay, endOfDay],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getProductCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM products');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> updateProductStock(int productId, int quantityChange) async {
    final db = await database;
    final product = await getProduct(productId);
    if (product == null) return 0;
    final newQuantity = (product.quantity + quantityChange).clamp(0, double.infinity).toInt();
    return await db.update(
      'products',
      {'quantity': newQuantity, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<List<Product>> getLowStockProducts() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT * FROM products WHERE quantity <= minimum_stock ORDER BY quantity ASC',
    );
    return result.map((map) => Product.fromMap(map)).toList();
  }

  Future<double> getTotalStockValue() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(quantity * price) as total FROM products',
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<int> createPurchase(Purchase purchase) async {
    final db = await database;
    return await db.transaction((txn) async {
      final purchaseId = await txn.insert('purchases', purchase.toMap());
      
      // Update product stock within transaction
      final productResult = await txn.query('products', where: 'id = ?', whereArgs: [purchase.productId]);
      if (productResult.isNotEmpty) {
        final currentQuantity = productResult.first['quantity'] as int;
        final newQuantity = currentQuantity + purchase.quantity;
        await txn.update(
          'products',
          {'quantity': newQuantity, 'updated_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [purchase.productId],
        );
      }
      
      // Create stock transaction record
      await txn.insert('stock_transactions', StockTransaction(
        productId: purchase.productId,
        productName: purchase.productName,
        type: 'add',
        quantity: purchase.quantity,
        reason: 'Purchase from ${purchase.supplier ?? "supplier"}',
        createdBy: purchase.createdBy,
      ).toMap());
      
      return purchaseId;
    });
  }

  Future<List<Purchase>> getAllPurchases() async {
    final db = await database;
    final result = await db.query('purchases', orderBy: 'created_at DESC');
    return result.map((map) => Purchase.fromMap(map)).toList();
  }

  Future<int> createStockTransaction(StockTransaction transaction) async {
    final db = await database;
    return await db.transaction((txn) async {
      final transactionId = await txn.insert('stock_transactions', transaction.toMap());
      
      // Get current product quantity within transaction
      final productResult = await txn.query('products', where: 'id = ?', whereArgs: [transaction.productId]);
      if (productResult.isEmpty) return transactionId;
      
      final currentQuantity = productResult.first['quantity'] as int;
      int quantityChange = 0;
      
      if (transaction.type == 'add') {
        quantityChange = transaction.quantity;
      } else if (transaction.type == 'deduct') {
        quantityChange = -transaction.quantity;
      } else if (transaction.type == 'adjust') {
        quantityChange = transaction.quantity - currentQuantity;
      }
      
      if (quantityChange != 0) {
        final newQuantity = (currentQuantity + quantityChange).clamp(0, double.infinity).toInt();
        await txn.update(
          'products',
          {'quantity': newQuantity, 'updated_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [transaction.productId],
        );
      }
      
      return transactionId;
    });
  }

  Future<List<StockTransaction>> getStockTransactions(int? productId) async {
    final db = await database;
    final result = productId == null
        ? await db.query('stock_transactions', orderBy: 'created_at DESC')
        : await db.query(
            'stock_transactions',
            where: 'product_id = ?',
            whereArgs: [productId],
            orderBy: 'created_at DESC',
          );
    return result.map((map) => StockTransaction.fromMap(map)).toList();
  }

  Future<List<Product>> searchProducts(String query) async {
    final db = await database;
    final result = await db.query(
      'products',
      where: 'name LIKE ? OR sku LIKE ? OR category LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return result.map((map) => Product.fromMap(map)).toList();
  }

  Future<List<Map<String, dynamic>>> getSalesTotalsByDateRange(DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT DATE(created_at) as sale_date, SUM(total) as total
      FROM orders
      WHERE status = ? AND created_at >= ? AND created_at <= ?
      GROUP BY DATE(created_at)
      ORDER BY sale_date ASC
      ''',
      ['completed', start.toIso8601String(), end.toIso8601String()],
    );
    return result;
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      {
        'username': user.username,
        'password': user.password,
        'role': user.role,
        'created_at': user.createdAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> resetSalesAndOrders() async {
    final db = await database;
    await db.delete('order_items');
    await db.delete('orders');
    await db.delete('purchases');
  }
}

