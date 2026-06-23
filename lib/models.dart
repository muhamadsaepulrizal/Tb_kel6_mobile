
class User {
  final int id;
  final String name;
  final String email;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class AuthResult {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final User user;

  AuthResult({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresIn: json['expires_in'] as int? ?? 86400,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'expires_in': expiresIn,
      'user': user.toJson(),
    };
  }
}

class CategoryDetail {
  final int id;
  final String name;
  final String slug;
  final DateTime createdAt;
  final DateTime updatedAt;

  CategoryDetail({
    required this.id,
    required this.name,
    required this.slug,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryDetail.fromJson(Map<String, dynamic> json) {
    return CategoryDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class CategoryRef {
  final int id;
  final String name;

  CategoryRef({
    required this.id,
    required this.name,
  });

  factory CategoryRef.fromJson(Map<String, dynamic> json) {
    return CategoryRef(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

class VenueListRef {
  final int id;
  final String name;
  final String city;

  VenueListRef({
    required this.id,
    required this.name,
    required this.city,
  });

  factory VenueListRef.fromJson(Map<String, dynamic> json) {
    return VenueListRef(
      id: json['id'] as int,
      name: json['name'] as String,
      city: json['city'] as String,
    );
  }
}

class VenueDetail {
  final int id;
  final String name;
  final String address;
  final String city;

  VenueDetail({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
  });

  factory VenueDetail.fromJson(Map<String, dynamic> json) {
    return VenueDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
    );
  }
}

class EventListItem {
  final int id;
  final String title;
  final String slug;
  final String? posterUrl;
  final CategoryRef category;
  final VenueListRef venue;
  final DateTime eventAt;
  final double? minPrice;
  final bool isAvailable;

  EventListItem({
    required this.id,
    required this.title,
    required this.slug,
    this.posterUrl,
    required this.category,
    required this.venue,
    required this.eventAt,
    this.minPrice,
    required this.isAvailable,
  });

  factory EventListItem.fromJson(Map<String, dynamic> json) {
    return EventListItem(
      id: json['id'] as int,
      title: json['title'] as String,
      slug: json['slug'] as String,
      posterUrl: json['poster_url'] as String?,
      category: CategoryRef.fromJson(json['category'] as Map<String, dynamic>),
      venue: VenueListRef.fromJson(json['venue'] as Map<String, dynamic>),
      eventAt: DateTime.parse(json['event_at'] as String),
      minPrice: json['min_price'] != null ? (json['min_price'] as num).toDouble() : null,
      isAvailable: json['is_available'] as bool? ?? true,
    );
  }
}

class TicketTypeDetail {
  final int id;
  final String name;
  final double price;
  final int quota;
  final int soldQuantity;
  final int remainingQuantity;

  TicketTypeDetail({
    required this.id,
    required this.name,
    required this.price,
    required this.quota,
    required this.soldQuantity,
    required this.remainingQuantity,
  });

  factory TicketTypeDetail.fromJson(Map<String, dynamic> json) {
    return TicketTypeDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quota: json['quota'] as int,
      soldQuantity: json['sold_quantity'] as int? ?? 0,
      remainingQuantity: json['remaining_quantity'] as int,
    );
  }
}

class EventDetail {
  final int id;
  final String title;
  final String slug;
  final String description;
  final String? posterUrl;
  final CategoryRef category;
  final VenueDetail venue;
  final DateTime eventAt;
  final DateTime salesStartAt;
  final DateTime salesEndAt;
  final String status;
  final List<TicketTypeDetail> ticketTypes;

  EventDetail({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    this.posterUrl,
    required this.category,
    required this.venue,
    required this.eventAt,
    required this.salesStartAt,
    required this.salesEndAt,
    required this.status,
    required this.ticketTypes,
  });

  factory EventDetail.fromJson(Map<String, dynamic> json) {
    var ticketList = json['ticket_types'] as List? ?? [];
    return EventDetail(
      id: json['id'] as int,
      title: json['title'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String? ?? '',
      posterUrl: json['poster_url'] as String?,
      category: CategoryRef.fromJson(json['category'] as Map<String, dynamic>),
      venue: VenueDetail.fromJson(json['venue'] as Map<String, dynamic>),
      eventAt: DateTime.parse(json['event_at'] as String),
      salesStartAt: DateTime.parse(json['sales_start_at'] as String),
      salesEndAt: DateTime.parse(json['sales_end_at'] as String),
      status: json['status'] as String? ?? 'draft',
      ticketTypes: ticketList.map((e) => TicketTypeDetail.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class OrderItem {
  final int id;
  final int ticketTypeId;
  final String ticketTypeName;
  final String eventTitle;
  final int quantity;
  final double pricePerTicket;
  final double subtotal;

  OrderItem({
    required this.id,
    required this.ticketTypeId,
    required this.ticketTypeName,
    required this.eventTitle,
    required this.quantity,
    required this.pricePerTicket,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as int,
      ticketTypeId: json['ticket_type_id'] as int,
      ticketTypeName: json['ticket_type_name'] as String? ?? '',
      eventTitle: json['event_title'] as String? ?? '',
      quantity: json['quantity'] as int,
      pricePerTicket: (json['price_per_ticket'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
    );
  }
}

class Order {
  final int id;
  final String orderCode;
  final String status; // pending, paid, cancelled, expired
  final double totalAmount;
  final DateTime expiredAt;
  final DateTime? paidAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderCode,
    required this.status,
    required this.totalAmount,
    required this.expiredAt,
    this.paidAt,
    this.cancelledAt,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List? ?? [];
    return Order(
      id: json['id'] as int,
      orderCode: json['order_code'] as String,
      status: json['status'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      expiredAt: DateTime.parse(json['expired_at'] as String),
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at'] as String) : null,
      cancelledAt: json['cancelled_at'] != null ? DateTime.parse(json['cancelled_at'] as String) : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      items: itemsList.map((e) => OrderItem.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class PayOrderResult {
  final int orderId;
  final String orderCode;
  final String paymentStatus; // success, failed
  final String orderStatus; // pending, paid, cancelled, expired
  final String paymentMethod;
  final String paymentCode;
  final double amount;
  final DateTime paidAt;
  final int generatedTicketCount;

  PayOrderResult({
    required this.orderId,
    required this.orderCode,
    required this.paymentStatus,
    required this.orderStatus,
    required this.paymentMethod,
    required this.paymentCode,
    required this.amount,
    required this.paidAt,
    required this.generatedTicketCount,
  });

  factory PayOrderResult.fromJson(Map<String, dynamic> json) {
    return PayOrderResult(
      orderId: json['order_id'] as int,
      orderCode: json['order_code'] as String,
      paymentStatus: json['payment_status'] as String,
      orderStatus: json['order_status'] as String,
      paymentMethod: json['payment_method'] as String,
      paymentCode: json['payment_code'] as String,
      amount: (json['amount'] as num).toDouble(),
      paidAt: DateTime.parse(json['paid_at'] as String),
      generatedTicketCount: json['generated_ticket_count'] as int? ?? 0,
    );
  }
}

class TicketEventSummary {
  final int id;
  final String title;
  final String venueName;
  final String city;
  final DateTime eventAt;

  TicketEventSummary({
    required this.id,
    required this.title,
    required this.venueName,
    required this.city,
    required this.eventAt,
  });

  factory TicketEventSummary.fromJson(Map<String, dynamic> json) {
    return TicketEventSummary(
      id: json['id'] as int,
      title: json['title'] as String,
      venueName: json['venue_name'] as String,
      city: json['city'] as String,
      eventAt: DateTime.parse(json['event_at'] as String),
    );
  }
}

class TicketListItem {
  final int id;
  final String ticketCode;
  final String status; // active, used, cancelled
  final TicketEventSummary event;

  TicketListItem({
    required this.id,
    required this.ticketCode,
    required this.status,
    required this.event,
  });

  factory TicketListItem.fromJson(Map<String, dynamic> json) {
    return TicketListItem(
      id: json['id'] as int,
      ticketCode: json['ticket_code'] as String,
      status: json['status'] as String,
      event: TicketEventSummary.fromJson(json['event'] as Map<String, dynamic>),
    );
  }
}

class TicketHolder {
  final String name;
  final String email;

  TicketHolder({
    required this.name,
    required this.email,
  });

  factory TicketHolder.fromJson(Map<String, dynamic> json) {
    return TicketHolder(
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }
}

class TicketEventDetail {
  final int id;
  final String title;
  final String venueName;
  final String venueAddress;
  final String city;
  final DateTime eventAt;

  TicketEventDetail({
    required this.id,
    required this.title,
    required this.venueName,
    required this.venueAddress,
    required this.city,
    required this.eventAt,
  });

  factory TicketEventDetail.fromJson(Map<String, dynamic> json) {
    return TicketEventDetail(
      id: json['id'] as int,
      title: json['title'] as String,
      venueName: json['venue_name'] as String,
      venueAddress: json['venue_address'] as String? ?? '',
      city: json['city'] as String,
      eventAt: DateTime.parse(json['event_at'] as String),
    );
  }
}

class TicketTypeMini {
  final int id;
  final String name;
  final double price;

  TicketTypeMini({
    required this.id,
    required this.name,
    required this.price,
  });

  factory TicketTypeMini.fromJson(Map<String, dynamic> json) {
    return TicketTypeMini(
      id: json['id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }
}

class TicketDetail {
  final int id;
  final String ticketCode;
  final String qrCodeValue;
  final String status; // active, used, cancelled
  final TicketHolder holder;
  final TicketEventDetail event;
  final TicketTypeMini ticketType;

  TicketDetail({
    required this.id,
    required this.ticketCode,
    required this.qrCodeValue,
    required this.status,
    required this.holder,
    required this.event,
    required this.ticketType,
  });

  factory TicketDetail.fromJson(Map<String, dynamic> json) {
    return TicketDetail(
      id: json['id'] as int,
      ticketCode: json['ticket_code'] as String,
      qrCodeValue: json['qr_code_value'] as String,
      status: json['status'] as String,
      holder: TicketHolder.fromJson(json['holder'] as Map<String, dynamic>),
      event: TicketEventDetail.fromJson(json['event'] as Map<String, dynamic>),
      ticketType: TicketTypeMini.fromJson(json['ticket_type'] as Map<String, dynamic>),
    );
  }
}
