enum PaymentType {
  cash(1, 'Cash'),
  posOnDelivery(2, 'POS on Delivery'),
  onlinePayment(3, 'Online Payment');

  final int id;
  final String displayName;

  const PaymentType(this.id, this.displayName);

  static PaymentType fromId(int id) {
    return PaymentType.values.firstWhere(
      (type) => type.id == id,
      orElse: () => PaymentType.cash,
    );
  }

  static PaymentType fromString(String name) {
    return PaymentType.values.firstWhere(
      (type) => type.displayName == name,
      orElse: () => PaymentType.cash,
    );
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['productName'] ?? 'Unknown',
      quantity: json['quantity'] ?? 0,
      price: json['price']?.toDouble() ?? 0.0,
    );
  }
}

class Order {
  final int id;
  final String status;
  final String supermarketName;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final PaymentType paymentType;
  final double totalAmount;
  double collectedAmount;
  final int paymentId;
  final List<OrderItem> items;
  final String notes;

  Order({
    required this.id,
    required this.status,
    required this.supermarketName,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.paymentType,
    required this.totalAmount,
    required this.collectedAmount,
    required this.paymentId,
    required this.items,
    required this.notes,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? 0,
      status: json['status'] ?? 'Pending',
      supermarketName: json['supermarketName'] ?? 'Unknown Supermarket',
      customerName: json['customerName'] ?? 'Unknown Customer',
      customerPhone: json['customerPhone'] ?? '',
      customerAddress: json['customerAddress'] ?? '',
      paymentType: PaymentType.fromId(json['paymentTypeId'] ?? 1),
      totalAmount: json['totalAmount']?.toDouble() ?? 0.0,
      collectedAmount: json['collectedAmount']?.toDouble() ?? 0.0,
      paymentId: json['paymentId'] ?? 0,
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toDroppedJson() {
    return {
      'id': id,
      'collectedAmount': collectedAmount,
      'paymentId': paymentId,
    };
  }
}