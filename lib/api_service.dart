import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class ApiService {
  String baseUrl;
  bool isDemoMode;
  String? _token;

  // In-Memory Database untuk Demo Mode
  late User _demoUser;
  final List<CategoryDetail> _demoCategories = [];
  final List<EventDetail> _demoEvents = [];
  final List<Order> _demoOrders = [];
  final List<TicketDetail> _demoTickets = [];

  ApiService({
    this.baseUrl = 'http://localhost:8080',
    this.isDemoMode = true,
  }) {
    _initDemoDatabase();
  }

  void setToken(String? token) {
    _token = token;
  }

  void _initDemoDatabase() {
    final now = DateTime.now();
    _demoUser = User(
      id: 1,
      name: 'Haris Oche',
      email: 'haris@example.com',
      createdAt: now.subtract(const Duration(days: 30)),
      updatedAt: now.subtract(const Duration(days: 30)),
    );

    // Categories
    _demoCategories.addAll([
      CategoryDetail(id: 1, name: 'Music Concert', slug: 'music-concert', createdAt: now, updatedAt: now),
      CategoryDetail(id: 2, name: 'Tech Conference', slug: 'tech-conference', createdAt: now, updatedAt: now),
      CategoryDetail(id: 3, name: 'Art Exhibition', slug: 'art-exhibition', createdAt: now, updatedAt: now),
      CategoryDetail(id: 4, name: 'Sports Event', slug: 'sports-event', createdAt: now, updatedAt: now),
    ]);

    // Events
    _demoEvents.addAll([
      EventDetail(
        id: 101,
        title: 'Jakarta Soundfest 2026',
        slug: 'jakarta-soundfest-2026',
        description: 'Konser musik tahunan terbesar di Jakarta yang menghadirkan deretan musisi papan atas nasional dan internasional. Dapatkan pengalaman festival musik luar biasa dengan sistem tata suara terbaik.',
        posterUrl: 'https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80&w=600&auto=format&fit=crop',
        category: CategoryRef(id: 1, name: 'Music Concert'),
        venue: VenueDetail(id: 201, name: 'Gelora Bung Karno Madya Stadium', address: 'Jl. Pintu Satu Senayan', city: 'Jakarta Pusat'),
        eventAt: now.add(const Duration(days: 5, hours: 5)),
        salesStartAt: now.subtract(const Duration(days: 10)),
        salesEndAt: now.add(const Duration(days: 5)),
        status: 'published',
        ticketTypes: [
          TicketTypeDetail(id: 301, name: 'VIP Festival', price: 1500000.0, quota: 100, soldQuantity: 42, remainingQuantity: 58),
          TicketTypeDetail(id: 302, name: 'General Admission', price: 550000.0, quota: 500, soldQuantity: 310, remainingQuantity: 190),
        ],
      ),
      EventDetail(
        id: 102,
        title: 'Flutter Developer Conference 2026',
        slug: 'flutter-dev-conf-2026',
        description: 'Konferensi developer Flutter terbesar di Asia Tenggara. Dapatkan insight terbaru mengenai Dart 3+, framework Flutter, State Management, arsitektur kode bersih, dan networking dengan sesama developer.',
        posterUrl: 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?q=80&w=600&auto=format&fit=crop',
        category: CategoryRef(id: 2, name: 'Tech Conference'),
        venue: VenueDetail(id: 202, name: 'Jakarta Convention Center (JCC)', address: 'Jl. Gatot Subroto', city: 'Jakarta Pusat'),
        eventAt: now.add(const Duration(days: 12, hours: 2)),
        salesStartAt: now.subtract(const Duration(days: 5)),
        salesEndAt: now.add(const Duration(days: 11)),
        status: 'published',
        ticketTypes: [
          TicketTypeDetail(id: 303, name: 'Regular Pass', price: 350000.0, quota: 250, soldQuantity: 120, remainingQuantity: 130),
          TicketTypeDetail(id: 304, name: 'Student Pass', price: 150000.0, quota: 100, soldQuantity: 95, remainingQuantity: 5),
        ],
      ),
      EventDetail(
        id: 103,
        title: 'Art & Harmony Exhibition',
        slug: 'art-harmony-exhibition',
        description: 'Pameran seni rupa kontemporer yang memadukan instalasi seni visual digital dengan seni patung klasik buatan seniman-seniman terkemuka Indonesia.',
        posterUrl: 'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?q=80&w=600&auto=format&fit=crop',
        category: CategoryRef(id: 3, name: 'Art Exhibition'),
        venue: VenueDetail(id: 203, name: 'Museum MACAN', address: 'AKR Tower Level M, Kebon Jeruk', city: 'Jakarta Barat'),
        eventAt: now.add(const Duration(days: 20)),
        salesStartAt: now.subtract(const Duration(days: 2)),
        salesEndAt: now.add(const Duration(days: 19)),
        status: 'published',
        ticketTypes: [
          TicketTypeDetail(id: 305, name: 'Exhibition Pass', price: 80000.0, quota: 300, soldQuantity: 74, remainingQuantity: 226),
        ],
      ),
      EventDetail(
        id: 104,
        title: 'Indonesia vs Malaysia Friendly Match',
        slug: 'idn-vs-mas-friendly-2026',
        description: 'Laga persahabatan sarat gengsi di Stadion Utama Gelora Bung Karno. Dukung langsung timnas Indonesia berjuang meraih kemenangan!',
        posterUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?q=80&w=600&auto=format&fit=crop',
        category: CategoryRef(id: 4, name: 'Sports Event'),
        venue: VenueDetail(id: 204, name: 'Stadion Utama Gelora Bung Karno', address: 'Jl. Pintu Satu Senayan', city: 'Jakarta Pusat'),
        eventAt: now.add(const Duration(days: 3, hours: 4)),
        salesStartAt: now.subtract(const Duration(days: 4)),
        salesEndAt: now.add(const Duration(days: 3)),
        status: 'published',
        ticketTypes: [
          TicketTypeDetail(id: 306, name: 'Tribun VIP', price: 400000.0, quota: 200, soldQuantity: 180, remainingQuantity: 20),
          TicketTypeDetail(id: 307, name: 'Tribun Barat/Timur', price: 150000.0, quota: 1000, soldQuantity: 650, remainingQuantity: 350),
          TicketTypeDetail(id: 308, name: 'Tribun Utara/Selatan', price: 75000.0, quota: 1500, soldQuantity: 1100, remainingQuantity: 400),
        ],
      ),
    ]);
  }

  // HTTP Header Helper
  Map<String, String> _getHeaders() {
    final headers = {'Content-Type': 'application/json'};
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // --- HEALTH CHECK ---
  Future<Map<String, dynamic>> checkHealth() async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      return {'data': {'status': 'ok'}, 'message': 'success'};
    }
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Server health check returned status code ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  // --- AUTH ENDPOINTS ---

  Future<AuthResult> register(String name, String email, String password) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      final now = DateTime.now();
      _demoUser = User(
        id: 1,
        name: name,
        email: email,
        createdAt: now,
        updatedAt: now,
      );
      final authResult = AuthResult(
        accessToken: 'mock-jwt-token-abcd1234',
        tokenType: 'Bearer',
        expiresIn: 86400,
        user: _demoUser,
      );
      _token = authResult.accessToken;
      return authResult;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 201) {
      final decoded = json.decode(response.body);
      final authResult = AuthResult.fromJson(decoded['data'] as Map<String, dynamic>);
      _token = authResult.accessToken;
      return authResult;
    } else if (response.statusCode == 409) {
      throw Exception('Email sudah terdaftar.');
    } else {
      final decoded = json.decode(response.body);
      throw Exception(decoded['message'] ?? 'Pendaftaran gagal.');
    }
  }

  Future<AuthResult> login(String email, String password) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (email.isEmpty || password.length < 4) {
        throw Exception('Email dan password tidak boleh kosong.');
      }
      final now = DateTime.now();
      // Simulasi user
      _demoUser = User(
        id: 1,
        name: _demoUser.name,
        email: email,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      );
      final authResult = AuthResult(
        accessToken: 'mock-jwt-token-abcd1234',
        tokenType: 'Bearer',
        expiresIn: 86400,
        user: _demoUser,
      );
      _token = authResult.accessToken;
      return authResult;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final authResult = AuthResult.fromJson(decoded['data'] as Map<String, dynamic>);
      _token = authResult.accessToken;
      return authResult;
    } else if (response.statusCode == 401) {
      throw Exception('Email atau password salah.');
    } else {
      final decoded = json.decode(response.body);
      throw Exception(decoded['message'] ?? 'Login gagal.');
    }
  }

  Future<void> logout() async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      _token = null;
      return;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/auth/logout'),
      headers: _getHeaders(),
    );

    _token = null;
    if (response.statusCode != 200 && response.statusCode != 401) {
      final decoded = json.decode(response.body);
      throw Exception(decoded['message'] ?? 'Logout gagal di server.');
    }
  }

  // --- PROFILE ENDPOINTS ---

  Future<User> getProfile() async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      return _demoUser;
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/me'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return User.fromJson(decoded['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Gagal memuat profil pengguna.');
    }
  }

  Future<User> updateProfile(String name) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 600));
      _demoUser = User(
        id: _demoUser.id,
        name: name,
        email: _demoUser.email,
        createdAt: _demoUser.createdAt,
        updatedAt: DateTime.now(),
      );
      return _demoUser;
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/api/v1/me'),
      headers: _getHeaders(),
      body: json.encode({'name': name}),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return User.fromJson(decoded['data'] as Map<String, dynamic>);
    } else {
      final decoded = json.decode(response.body);
      throw Exception(decoded['message'] ?? 'Gagal memperbarui profil.');
    }
  }

  // --- CATALOGUE ENDPOINTS ---

  Future<List<CategoryDetail>> getCategories() async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return _demoCategories;
    }

    final response = await http.get(Uri.parse('$baseUrl/api/v1/categories'));
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final list = decoded['data'] as List;
      return list.map((e) => CategoryDetail.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Gagal memuat kategori.');
    }
  }

  Future<List<EventListItem>> getEvents({
    int page = 1,
    int perPage = 10,
    String? search,
    int? categoryId,
    String? city,
    String? sort,
  }) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 400));
      
      // Filter list
      Iterable<EventDetail> filtered = _demoEvents;
      if (search != null && search.isNotEmpty) {
        filtered = filtered.where((e) => e.title.toLowerCase().contains(search.toLowerCase()));
      }
      if (categoryId != null) {
        filtered = filtered.where((e) => e.category.id == categoryId);
      }
      if (city != null && city.isNotEmpty) {
        filtered = filtered.where((e) => e.venue.city.toLowerCase().contains(city.toLowerCase()));
      }

      // Mapping ke EventListItem
      List<EventListItem> list = filtered.map((e) {
        double? minPrice;
        if (e.ticketTypes.isNotEmpty) {
          minPrice = e.ticketTypes.map((t) => t.price).reduce((a, b) => a < b ? a : b);
        }
        return EventListItem(
          id: e.id,
          title: e.title,
          slug: e.slug,
          posterUrl: e.posterUrl,
          category: e.category,
          venue: VenueListRef(id: e.venue.id, name: e.venue.name, city: e.venue.city),
          eventAt: e.eventAt,
          minPrice: minPrice,
          isAvailable: e.ticketTypes.any((t) => t.remainingQuantity > 0),
        );
      }).toList();

      // Sorting
      if (sort == 'event_at_asc') {
        list.sort((a, b) => a.eventAt.compareTo(b.eventAt));
      } else if (sort == 'event_at_desc') {
        list.sort((a, b) => b.eventAt.compareTo(a.eventAt));
      } else if (sort == 'price_asc') {
        list.sort((a, b) => (a.minPrice ?? 0.0).compareTo(b.minPrice ?? 0.0));
      } else if (sort == 'price_desc') {
        list.sort((a, b) => (b.minPrice ?? 0.0).compareTo(a.minPrice ?? 0.0));
      }

      return list;
    }

    // Real API call
    final queryParams = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (search != null) queryParams['search'] = search;
    if (categoryId != null) queryParams['category_id'] = categoryId.toString();
    if (city != null) queryParams['city'] = city;
    if (sort != null) queryParams['sort'] = sort;

    final uri = Uri.parse('$baseUrl/api/v1/events').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final list = decoded['data'] as List;
      return list.map((e) => EventListItem.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Gagal memuat katalog acara.');
    }
  }

  Future<EventDetail> getEventDetail(int id) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      try {
        return _demoEvents.firstWhere((e) => e.id == id);
      } catch (_) {
        throw Exception('Acara tidak ditemukan.');
      }
    }

    final response = await http.get(Uri.parse('$baseUrl/api/v1/events/$id'));
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return EventDetail.fromJson(decoded['data'] as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception('Acara tidak ditemukan.');
    } else {
      throw Exception('Gagal memuat rincian acara.');
    }
  }

  // --- ORDERS ENDPOINTS ---

  Future<Order> createOrder(int ticketTypeId, int quantity) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 800));

      // Cari tipe tiket dan acara di database demo
      EventDetail? targetEvent;
      TicketTypeDetail? targetTicketType;

      for (var ev in _demoEvents) {
        for (var tt in ev.ticketTypes) {
          if (tt.id == ticketTypeId) {
            targetEvent = ev;
            targetTicketType = tt;
            break;
          }
        }
        if (targetEvent != null) break;
      }

      if (targetEvent == null || targetTicketType == null) {
        throw Exception('Tipe tiket tidak ditemukan.');
      }

      if (targetTicketType.remainingQuantity < quantity) {
        throw Exception('Stok tiket tidak mencukupi (sisa ${targetTicketType.remainingQuantity}).');
      }

      // Kurangi stok di demo DB
      final updatedTicketTypes = targetEvent.ticketTypes.map((tt) {
        if (tt.id == ticketTypeId) {
          return TicketTypeDetail(
            id: tt.id,
            name: tt.name,
            price: tt.price,
            quota: tt.quota,
            soldQuantity: tt.soldQuantity + quantity,
            remainingQuantity: tt.remainingQuantity - quantity,
          );
        }
        return tt;
      }).toList();

      // Update event di list
      final idx = _demoEvents.indexOf(targetEvent);
      _demoEvents[idx] = EventDetail(
        id: targetEvent.id,
        title: targetEvent.title,
        slug: targetEvent.slug,
        description: targetEvent.description,
        posterUrl: targetEvent.posterUrl,
        category: targetEvent.category,
        venue: targetEvent.venue,
        eventAt: targetEvent.eventAt,
        salesStartAt: targetEvent.salesStartAt,
        salesEndAt: targetEvent.salesEndAt,
        status: targetEvent.status,
        ticketTypes: updatedTicketTypes,
      );

      // Buat order baru
      final newId = 1000 + _demoOrders.length;
      final orderCode = 'ORD-${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}${DateTime.now().day.toString().padLeft(2, '0')}-${newId.toString().padLeft(6, '0')}';
      
      final subtotal = targetTicketType.price * quantity;
      final item = OrderItem(
        id: newId * 10,
        ticketTypeId: ticketTypeId,
        ticketTypeName: targetTicketType.name,
        eventTitle: targetEvent.title,
        quantity: quantity,
        pricePerTicket: targetTicketType.price,
        subtotal: subtotal,
      );

      final order = Order(
        id: newId,
        orderCode: orderCode,
        status: 'pending',
        totalAmount: subtotal,
        expiredAt: DateTime.now().add(const Duration(minutes: 30)),
        createdAt: DateTime.now(),
        items: [item],
      );

      _demoOrders.add(order);
      return order;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/orders'),
      headers: _getHeaders(),
      body: json.encode({
        'ticket_type_id': ticketTypeId,
        'quantity': quantity,
      }),
    );

    if (response.statusCode == 201) {
      final decoded = json.decode(response.body);
      return Order.fromJson(decoded['data'] as Map<String, dynamic>);
    } else {
      final decoded = json.decode(response.body);
      throw Exception(decoded['message'] ?? 'Gagal membuat pesanan.');
    }
  }

  Future<List<Order>> getOrders({int page = 1, int perPage = 10}) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 400));
      // Urutkan paling baru
      final sorted = List<Order>.from(_demoOrders);
      sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return sorted;
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/orders?page=$page&per_page=$perPage'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final list = decoded['data'] as List;
      return list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Gagal memuat daftar pesanan.');
    }
  }

  Future<Order> getOrderDetail(int id) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      try {
        return _demoOrders.firstWhere((o) => o.id == id);
      } catch (_) {
        throw Exception('Pesanan tidak ditemukan.');
      }
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/orders/$id'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return Order.fromJson(decoded['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Gagal memuat detail pesanan.');
    }
  }

  Future<Order> cancelOrder(int id) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 600));
      
      final orderIdx = _demoOrders.indexWhere((o) => o.id == id);
      if (orderIdx == -1) {
        throw Exception('Pesanan tidak ditemukan.');
      }
      
      final order = _demoOrders[orderIdx];
      if (order.status != 'pending') {
        throw Exception('Hanya pesanan pending yang bisa dibatalkan.');
      }

      // Kembalikan stok
      for (var item in order.items) {
        EventDetail? targetEvent;
        for (var ev in _demoEvents) {
          if (ev.ticketTypes.any((tt) => tt.id == item.ticketTypeId)) {
            targetEvent = ev;
            break;
          }
        }

        if (targetEvent != null) {
          final updatedTicketTypes = targetEvent.ticketTypes.map((tt) {
            if (tt.id == item.ticketTypeId) {
              return TicketTypeDetail(
                id: tt.id,
                name: tt.name,
                price: tt.price,
                quota: tt.quota,
                soldQuantity: tt.soldQuantity - item.quantity,
                remainingQuantity: tt.remainingQuantity + item.quantity,
              );
            }
            return tt;
          }).toList();

          final idx = _demoEvents.indexOf(targetEvent);
          _demoEvents[idx] = EventDetail(
            id: targetEvent.id,
            title: targetEvent.title,
            slug: targetEvent.slug,
            description: targetEvent.description,
            posterUrl: targetEvent.posterUrl,
            category: targetEvent.category,
            venue: targetEvent.venue,
            eventAt: targetEvent.eventAt,
            salesStartAt: targetEvent.salesStartAt,
            salesEndAt: targetEvent.salesEndAt,
            status: targetEvent.status,
            ticketTypes: updatedTicketTypes,
          );
        }
      }

      // Update status pesanan
      final updatedOrder = Order(
        id: order.id,
        orderCode: order.orderCode,
        status: 'cancelled',
        totalAmount: order.totalAmount,
        expiredAt: order.expiredAt,
        cancelledAt: DateTime.now(),
        createdAt: order.createdAt,
        items: order.items,
      );

      _demoOrders[orderIdx] = updatedOrder;
      return updatedOrder;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/orders/$id/cancel'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return Order.fromJson(decoded['data'] as Map<String, dynamic>);
    } else {
      final decoded = json.decode(response.body);
      throw Exception(decoded['message'] ?? 'Gagal membatalkan pesanan.');
    }
  }

  // --- PAYMENTS ENDPOINTS ---

  Future<PayOrderResult> payOrder(int id, String paymentMethod) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 1000));
      
      final orderIdx = _demoOrders.indexWhere((o) => o.id == id);
      if (orderIdx == -1) {
        throw Exception('Pesanan tidak ditemukan.');
      }
      
      final order = _demoOrders[orderIdx];
      if (order.status != 'pending') {
        throw Exception('Hanya pesanan pending yang bisa dibayar.');
      }

      final now = DateTime.now();

      // Cari event detail untuk tiket
      final item = order.items.first; // Satu tipe tiket per order
      EventDetail? targetEvent;
      for (var ev in _demoEvents) {
        if (ev.ticketTypes.any((tt) => tt.id == item.ticketTypeId)) {
          targetEvent = ev;
          break;
        }
      }

      // Update status order di DB demo
      final updatedOrder = Order(
        id: order.id,
        orderCode: order.orderCode,
        status: 'paid',
        totalAmount: order.totalAmount,
        expiredAt: order.expiredAt,
        paidAt: now,
        createdAt: order.createdAt,
        items: order.items,
      );
      _demoOrders[orderIdx] = updatedOrder;

      // Terbitkan tiket fisik di DB demo
      for (int i = 0; i < item.quantity; i++) {
        final ticketId = 5000 + _demoTickets.length;
        final ticketCode = 'TIX-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${ticketId.toString().padLeft(6, '0')}';
        final qrValue = '$ticketCode-${DateTime.now().millisecondsSinceEpoch.toRadixString(16)}';
        
        final ticket = TicketDetail(
          id: ticketId,
          ticketCode: ticketCode,
          qrCodeValue: qrValue,
          status: 'active',
          holder: TicketHolder(name: _demoUser.name, email: _demoUser.email),
          event: TicketEventDetail(
            id: targetEvent?.id ?? 0,
            title: targetEvent?.title ?? item.eventTitle,
            venueName: targetEvent?.venue.name ?? 'Venue Acara',
            venueAddress: targetEvent?.venue.address ?? '',
            city: targetEvent?.venue.city ?? '',
            eventAt: targetEvent?.eventAt ?? now.add(const Duration(days: 1)),
          ),
          ticketType: TicketTypeMini(
            id: item.ticketTypeId,
            name: item.ticketTypeName,
            price: item.pricePerTicket,
          ),
        );
        _demoTickets.add(ticket);
      }

      final payResult = PayOrderResult(
        orderId: order.id,
        orderCode: order.orderCode,
        paymentStatus: 'success',
        orderStatus: 'paid',
        paymentMethod: paymentMethod,
        paymentCode: 'PAY-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${(3000 + id).toString().padLeft(6, '0')}',
        amount: order.totalAmount,
        paidAt: now,
        generatedTicketCount: item.quantity,
      );

      return payResult;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/orders/$id/pay'),
      headers: _getHeaders(),
      body: json.encode({'payment_method': paymentMethod}),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return PayOrderResult.fromJson(decoded['data'] as Map<String, dynamic>);
    } else {
      final decoded = json.decode(response.body);
      throw Exception(decoded['message'] ?? 'Pembayaran gagal.');
    }
  }

  // --- TICKETS ENDPOINTS ---

  Future<List<TicketListItem>> getTickets() async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 400));
      return _demoTickets.map((t) {
        return TicketListItem(
          id: t.id,
          ticketCode: t.ticketCode,
          status: t.status,
          event: TicketEventSummary(
            id: t.event.id,
            title: t.event.title,
            venueName: t.event.venueName,
            city: t.event.city,
            eventAt: t.event.eventAt,
          ),
        );
      }).toList();
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/tickets'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final list = decoded['data'] as List;
      return list.map((e) => TicketListItem.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Gagal memuat daftar tiket.');
    }
  }

  Future<TicketDetail> getTicketDetail(int id) async {
    if (isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      try {
        return _demoTickets.firstWhere((t) => t.id == id);
      } catch (_) {
        throw Exception('Tiket tidak ditemukan.');
      }
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/tickets/$id'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return TicketDetail.fromJson(decoded['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Gagal memuat detail tiket.');
    }
  }
}
