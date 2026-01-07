class Product {
  final int? id;
  final String name;
  final String? description;
  final String? sku;
  final int quantity;
  final int minimumStock;
  final double price;
  final double? costPrice;
  final String category;
  final String? supplier;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    this.id,
    required this.name,
    this.description,
    this.sku,
    required this.quantity,
    this.minimumStock = 10,
    required this.price,
    this.costPrice,
    required this.category,
    this.supplier,
    this.imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isLowStock => quantity <= minimumStock;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sku': sku,
      'quantity': quantity,
      'minimum_stock': minimumStock,
      'price': price,
      'cost_price': costPrice,
      'category': category,
      'supplier': supplier,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      sku: map['sku'] as String?,
      quantity: map['quantity'] as int? ?? 0,
      minimumStock: map['minimum_stock'] as int? ?? 10,
      price: (map['price'] as num).toDouble(),
      costPrice: map['cost_price'] != null ? (map['cost_price'] as num).toDouble() : null,
      category: map['category'] as String,
      supplier: map['supplier'] as String?,
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Product copyWith({
    int? id,
    String? name,
    String? description,
    String? sku,
    int? quantity,
    int? minimumStock,
    double? price,
    double? costPrice,
    String? category,
    String? supplier,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      quantity: quantity ?? this.quantity,
      minimumStock: minimumStock ?? this.minimumStock,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      category: category ?? this.category,
      supplier: supplier ?? this.supplier,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Order {
  final int? id;
  final String orderNumber;
  final String? tableNumber;
  final String? customerName;
  final String? comment;
  final double subtotal;
  final double tax;
  final double total;
  final String status;
  final DateTime createdAt;
  final String? createdBy;

  Order({
    this.id,
    required this.orderNumber,
    this.tableNumber,
    this.customerName,
    this.comment,
    required this.subtotal,
    required this.tax,
    required this.total,
    this.status = 'pending',
    DateTime? createdAt,
    this.createdBy,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_number': orderNumber,
      'table_number': tableNumber,
      'customer_name': customerName,
      'comment': comment,
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'created_by': createdBy,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as int?,
      orderNumber: map['order_number'] as String,
      tableNumber: map['table_number'] as String?,
      customerName: map['customer_name'] as String?,
      comment: map['comment'] as String?,
      subtotal: (map['subtotal'] as num).toDouble(),
      tax: (map['tax'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      createdBy: map['created_by'] as String?,
    );
  }
}

class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final double total;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'price': price,
      'total': total,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      quantity: map['quantity'] as int,
      price: (map['price'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
    );
  }
}

class User {
  final int? id;
  final String username;
  final String password;
  final String role;
  final DateTime createdAt;

  User({
    this.id,
    required this.username,
    required this.password,
    required this.role,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      username: map['username'] as String,
      password: map['password'] as String,
      role: map['role'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get total => product.price * quantity;
}

class Purchase {
  final int? id;
  final int productId;
  final String productName;
  final int quantity;
  final double costPrice;
  final double total;
  final String? supplier;
  final String? notes;
  final DateTime createdAt;
  final String? createdBy;

  Purchase({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.costPrice,
    required this.total,
    this.supplier,
    this.notes,
    DateTime? createdAt,
    this.createdBy,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'cost_price': costPrice,
      'total': total,
      'supplier': supplier,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'created_by': createdBy,
    };
  }

  factory Purchase.fromMap(Map<String, dynamic> map) {
    return Purchase(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      quantity: map['quantity'] as int,
      costPrice: (map['cost_price'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      supplier: map['supplier'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      createdBy: map['created_by'] as String?,
    );
  }
}

class StockTransaction {
  final int? id;
  final int productId;
  final String productName;
  final String type; // 'add', 'deduct', 'adjust'
  final int quantity;
  final String? reason;
  final DateTime createdAt;
  final String? createdBy;

  StockTransaction({
    this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    this.reason,
    DateTime? createdAt,
    this.createdBy,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'type': type,
      'quantity': quantity,
      'reason': reason,
      'created_at': createdAt.toIso8601String(),
      'created_by': createdBy,
    };
  }

  factory StockTransaction.fromMap(Map<String, dynamic> map) {
    return StockTransaction(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      type: map['type'] as String,
      quantity: map['quantity'] as int,
      reason: map['reason'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      createdBy: map['created_by'] as String?,
    );
  }
}

