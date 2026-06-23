import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import 'event_detail_screen.dart';
import 'order_detail_screen.dart';
import 'ticket_detail_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<String> _titles = [
    'Katalog Acara',
    'Tiket Saya',
    'Riwayat Pesanan',
    'Profil Pengguna',
  ];

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const CatalogueTab(),
      const TicketsTab(),
      const OrdersTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: _currentIndex == 3
            ? [
                IconButton(
                  icon: const Icon(Icons.logout_outlined),
                  onPressed: () => _showLogoutConfirmDialog(context),
                  tooltip: 'Keluar',
                )
              ]
            : null,
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary.withValues(alpha: 0.6),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Katalog',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number_outlined),
            activeIcon: Icon(Icons.confirmation_number),
            label: 'Tiket',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar Aplikasi', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('Apakah Anda yakin ingin mengakhiri sesi dan keluar dari akun saat ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                AppState.of(context).logout();
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusCancelled),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }
}

// ==================== 1. TAB KATALOG ====================
class CatalogueTab extends StatefulWidget {
  const CatalogueTab({super.key});

  @override
  State<CatalogueTab> createState() => _CatalogueTabState();
}

class _CatalogueTabState extends State<CatalogueTab> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedCategoryId;
  String _sortBy = 'event_at_asc';
  List<CategoryDetail> _categories = [];
  List<EventListItem> _events = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCatalogue();
  }

  Future<void> _loadCatalogue() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = AppState.of(context).apiService;
      final fetchedCategories = await api.getCategories();
      final fetchedEvents = await api.getEvents(
        search: _searchController.text,
        categoryId: _selectedCategoryId,
        sort: _sortBy,
      );

      if (mounted) {
        setState(() {
          _categories = fetchedCategories;
          _events = fetchedEvents;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search & Filter Panel
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari event menarik...',
                        prefixIcon: const Icon(Icons.search),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadCatalogue();
                                },
                              )
                            : null,
                      ),
                      onSubmitted: (_) => _loadCatalogue(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Sort Button / Dropdown
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.borderColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _sortBy,
                        icon: const Icon(Icons.sort),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _sortBy = value;
                            });
                            _loadCatalogue();
                          }
                        },
                        items: const [
                          DropdownMenuItem(value: 'event_at_asc', child: Text('Terdekat', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: 'event_at_desc', child: Text('Terjauh', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: 'price_asc', child: Text('Termurah', style: TextStyle(fontSize: 13))),
                          DropdownMenuItem(value: 'price_desc', child: Text('Termahal', style: TextStyle(fontSize: 13))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Category Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Semua'),
                      selected: _selectedCategoryId == null,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategoryId = null;
                          });
                          _loadCatalogue();
                        }
                      },
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.15),
                      checkmarkColor: AppTheme.primaryColor,
                      labelStyle: TextStyle(
                        color: _selectedCategoryId == null ? AppTheme.primaryColor : AppTheme.textSecondary,
                        fontWeight: _selectedCategoryId == null ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ..._categories.map((category) {
                      final isSelected = _selectedCategoryId == category.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category.name),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategoryId = selected ? category.id : null;
                            });
                            _loadCatalogue();
                          },
                          selectedColor: AppTheme.primaryColor.withValues(alpha: 0.15),
                          checkmarkColor: AppTheme.primaryColor,
                          labelStyle: TextStyle(
                            color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Event List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadCatalogue,
            child: _buildEventListContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildEventListContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppTheme.statusCancelled),
              const SizedBox(height: 16),
              Text(
                'Terjadi kesalahan:\n$_error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadCatalogue,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_events.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_outlined, size: 64, color: AppTheme.primaryLight),
            const SizedBox(height: 16),
            Text(
              'Tidak ada acara ditemukan.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _events.length,
      itemBuilder: (context, index) {
        final event = _events[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EventDetailScreen(eventId: event.id),
              ),
            ).then((_) => _loadCatalogue()); // Reload on return to catch stock updates
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Header with status badge
                Stack(
                  children: [
                    Image.network(
                      event.posterUrl ?? 'https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80&w=600&auto=format&fit=crop',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 180,
                        color: AppTheme.primaryLight.withValues(alpha: 0.3),
                        child: const Icon(Icons.image, size: 64, color: AppTheme.primaryColor),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 180,
                          color: AppTheme.primaryLight.withValues(alpha: 0.1),
                          child: const Center(child: CircularProgressIndicator()),
                        );
                      },
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: event.isAvailable ? AppTheme.primaryColor : AppTheme.textSecondary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          event.isAvailable ? 'Tersedia' : 'Habis',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          event.category.name,
                          style: const TextStyle(color: AppTheme.accentColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${event.venue.name}, ${event.venue.city}',
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_month_outlined, size: 16, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            _formatDateTime(event.eventAt),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Harga Mulai', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          Text(
                            event.minPrice != null ? _formatCurrency(event.minPrice!) : 'Gratis / TBD',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==================== 2. TAB TIKET SAYA ====================
class TicketsTab extends StatefulWidget {
  const TicketsTab({super.key});

  @override
  State<TicketsTab> createState() => _TicketsTabState();
}

class _TicketsTabState extends State<TicketsTab> {
  List<TicketListItem> _tickets = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await AppState.of(context).apiService.getTickets();
      if (mounted) {
        setState(() {
          _tickets = fetched;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppTheme.statusCancelled),
              const SizedBox(height: 16),
              Text('Kesalahan: $_error', style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadTickets, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }

    if (_tickets.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.confirmation_number_outlined, size: 64, color: AppTheme.primaryLight),
            const SizedBox(height: 16),
            Text(
              'Anda belum memiliki tiket aktif.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTickets,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tickets.length,
        itemBuilder: (context, index) {
          final ticket = _tickets[index];
          
          Color badgeColor = AppTheme.statusSuccess;
          String statusText = 'Aktif';
          if (ticket.status == 'used') {
            badgeColor = AppTheme.statusExpired;
            statusText = 'Terpakai';
          } else if (ticket.status == 'cancelled') {
            badgeColor = AppTheme.statusCancelled;
            statusText = 'Dibatalkan';
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TicketDetailScreen(ticketId: ticket.id),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Icon Tiket
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.qr_code_2, color: badgeColor),
                    ),
                    const SizedBox(width: 16),
                    // Detail Tiket
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                ticket.ticketCode,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  statusText,
                                  style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ticket.event.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${ticket.event.venueName}, ${ticket.event.city}',
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDateTime(ticket.event.eventAt),
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right, color: AppTheme.borderColor),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==================== 3. TAB RIWAYAT PESANAN ====================
class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  List<Order> _orders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await AppState.of(context).apiService.getOrders();
      if (mounted) {
        setState(() {
          _orders = fetched;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppTheme.statusCancelled),
              const SizedBox(height: 16),
              Text('Kesalahan: $_error', style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadOrders, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }

    if (_orders.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.primaryLight),
            const SizedBox(height: 16),
            Text(
              'Belum ada transaksi pemesanan.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          
          Color statusColor;
          String statusText;
          
          switch (order.status) {
            case 'paid':
              statusColor = AppTheme.statusSuccess;
              statusText = 'Lunas';
              break;
            case 'cancelled':
              statusColor = AppTheme.statusCancelled;
              statusText = 'Batal';
              break;
            case 'expired':
              statusColor = AppTheme.statusExpired;
              statusText = 'Kedaluwarsa';
              break;
            default:
              statusColor = AppTheme.statusPending;
              statusText = 'Tertunda';
          }

          final orderItem = order.items.isNotEmpty ? order.items.first : null;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderDetailScreen(orderId: order.id),
                  ),
                ).then((_) => _loadOrders());
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.orderCode,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondary, fontSize: 12),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (orderItem != null) ...[
                      Text(
                        orderItem.eventTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${orderItem.ticketTypeName} • ${orderItem.quantity} Tiket',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDateTime(order.createdAt),
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                        ),
                        Text(
                          _formatCurrency(order.totalAmount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==================== 4. TAB PROFIL PENGGUNA ====================
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _nameEditController = TextEditingController();
  final _urlEditController = TextEditingController();
  bool _isSavingName = false;

  @override
  void dispose() {
    _nameEditController.dispose();
    _urlEditController.dispose();
    super.dispose();
  }

  void _showEditNameDialog() {
    final appState = AppState.of(context);
    _nameEditController.text = appState.currentUser?.name ?? '';
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ubah Nama Profil', style: TextStyle(fontWeight: FontWeight.bold)),
              content: TextField(
                controller: _nameEditController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  hintText: 'Masukkan nama baru',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _isSavingName ? null : () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: _isSavingName
                      ? null
                      : () async {
                          if (_nameEditController.text.trim().length < 2) return;
                          setDialogState(() {
                            _isSavingName = true;
                          });
                          final navigator = Navigator.of(context);
                          final scaffoldMessenger = ScaffoldMessenger.of(context);
                          try {
                            await appState.updateProfileName(_nameEditController.text.trim());
                            if (mounted) {
                              navigator.pop();
                              scaffoldMessenger.showSnackBar(
                                const SnackBar(content: Text('Nama profil berhasil diperbarui')),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              scaffoldMessenger.showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          } finally {
                            setDialogState(() {
                              _isSavingName = false;
                            });
                          }
                        },
                  child: _isSavingName
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showApiSettingsDialog() {
    final appState = AppState.of(context);
    _urlEditController.text = appState.apiUrl;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfigurasi URL API', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Sesuaikan jika menggunakan server lokal sendiri. Untuk emulator Android, gunakan http://10.0.2.2:8080.',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _urlEditController,
                decoration: const InputDecoration(
                  labelText: 'Base URL API',
                  hintText: 'http://localhost:8080',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                appState.updateApiUrl(_urlEditController.text.trim());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('URL API berhasil diubah')),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final user = appState.currentUser;

    if (user == null) {
      return const Center(child: Text('Data profil kosong.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Avatar Card
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, size: 50, color: AppTheme.primaryColor),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _showEditNameDialog,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit Nama'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(color: AppTheme.primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Settings Section
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            'PENGATURAN KONEKSI & SISTEM',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondary, letterSpacing: 0.8),
          ),
        ),
        Card(
          child: Column(
            children: [
              // Toggle Demo Mode
              SwitchListTile(
                title: const Text('Mode Demo (Simulasi Offline)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Menggunakan data simulasi lokal tanpa memanggil server backend real.'),
                value: appState.isDemoMode,
                activeThumbColor: AppTheme.accentColor,
                onChanged: (bool val) {
                  appState.toggleDemoMode(val);
                },
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              // API Config URL
              ListTile(
                title: const Text('Base URL API', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(appState.isDemoMode
                    ? 'Dinonaktifkan (Mode Demo Aktif)'
                    : appState.apiUrl),
                trailing: const Icon(Icons.settings_outlined),
                enabled: !appState.isDemoMode,
                onTap: _showApiSettingsDialog,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        // System Info Section
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            'INFORMASI AKUN',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondary, letterSpacing: 0.8),
          ),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('Terdaftar Sejak'),
                subtitle: Text(_formatDateTime(user.createdAt)),
                leading: const Icon(Icons.calendar_today_outlined),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                title: const Text('Tipe Akun'),
                subtitle: const Text('Student/Mobile App Client'),
                leading: const Icon(Icons.badge_outlined),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==================== UTILITY FORMATTERS ====================

String _formatCurrency(double val) {
  // Manual simple indonesian rupiah formatter
  final text = val.toStringAsFixed(0);
  final buffer = StringBuffer();
  int count = 0;
  for (int i = text.length - 1; i >= 0; i--) {
    buffer.write(text[i]);
    count++;
    if (count % 3 == 0 && i != 0) {
      buffer.write('.');
    }
  }
  return 'Rp ${buffer.toString().split('').reversed.join()}';
}

String _formatDateTime(DateTime dt) {
  final months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final date = '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  final time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  return '$date, $time WIB';
}
