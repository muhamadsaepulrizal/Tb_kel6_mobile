import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import 'order_detail_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  EventDetail? _event;
  bool _isLoading = true;
  String? _error;
  
  // Selection State
  TicketTypeDetail? _selectedTicketType;
  int _quantity = 1;
  bool _isCreatingOrder = false;

  @override
  void initState() {
    super.initState();
    _loadEventDetail();
  }

  Future<void> _loadEventDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await AppState.of(context).apiService.getEventDetail(widget.eventId);
      if (mounted) {
        setState(() {
          _event = fetched;
          _isLoading = false;
          // Set default selected ticket type if available
          if (fetched.ticketTypes.isNotEmpty) {
            _selectedTicketType = fetched.ticketTypes.firstWhere(
              (t) => t.remainingQuantity > 0,
              orElse: () => fetched.ticketTypes.first,
            );
          }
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

  Future<void> _handleCheckout() async {
    if (_selectedTicketType == null) return;
    
    setState(() {
      _isCreatingOrder = true;
    });

    try {
      final appState = AppState.of(context);
      final order = await appState.apiService.createOrder(
        _selectedTicketType!.id,
        _quantity,
      );

      if (mounted) {
        // Pindah ke Halaman Rincian Pesanan & Hapus layar detail event dari stack
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(orderId: order.id),
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dibuat, silakan lakukan pembayaran')),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Gagal Membuat Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Text(e.toString().replaceAll('Exception: ', '')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingOrder = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Memuat Acara...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Acara')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppTheme.statusCancelled),
                const SizedBox(height: 16),
                Text('Terjadi kesalahan: $_error', style: const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _loadEventDetail, child: const Text('Coba Lagi')),
              ],
            ),
          ),
        ),
      );
    }

    final event = _event!;
    final totalPayment = (_selectedTicketType != null) ? _selectedTicketType!.price * _quantity : 0.0;
    final hasStock = event.ticketTypes.any((t) => t.remainingQuantity > 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster
            Image.network(
              event.posterUrl ?? 'https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80&w=600&auto=format&fit=crop',
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 240,
                color: AppTheme.primaryLight.withValues(alpha: 0.3),
                child: const Icon(Icons.image, size: 80, color: AppTheme.primaryColor),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      event.category.name,
                      style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Title
                  Text(
                    event.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  
                  // Info Cards
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_month, color: AppTheme.primaryColor),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Waktu Pelaksanaan', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                    Text(_formatDateTime(event.eventAt), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: AppTheme.primaryColor),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Tempat & Lokasi', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                    Text(event.venue.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    Text('${event.venue.address}, ${event.venue.city}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  // Description
                  const Text('Deskripsi Acara', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Text(
                    event.description,
                    style: const TextStyle(color: AppTheme.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Ticket Selection
                  const Text('Pilih Tipe Tiket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  
                  if (!hasStock)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.statusCancelled.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Maaf, kuota tiket untuk semua kategori acara ini telah habis terjual.',
                        style: TextStyle(color: AppTheme.statusCancelled, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    Column(
                      children: event.ticketTypes.map((tt) {
                        final isSelected = _selectedTicketType?.id == tt.id;
                        final isSoldOut = tt.remainingQuantity <= 0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primaryColor.withValues(alpha: 0.05) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            onTap: isSoldOut
                                ? null
                                : () {
                                    setState(() {
                                      _selectedTicketType = tt;
                                      _quantity = 1; // Reset quantity on type change
                                    });
                                  },
                            title: Text(
                              tt.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSoldOut ? AppTheme.textSecondary.withValues(alpha: 0.5) : AppTheme.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              isSoldOut ? 'Tiket Habis' : 'Sisa Kuota: ${tt.remainingQuantity} tiket',
                              style: TextStyle(
                                color: isSoldOut ? AppTheme.statusCancelled : AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            trailing: Text(
                              _formatCurrency(tt.price),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSoldOut ? AppTheme.textSecondary.withValues(alpha: 0.5) : AppTheme.accentColor,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  
                  // Quantity Chooser & Checkout Panel
                  if (hasStock && _selectedTicketType != null) ...[
                    const SizedBox(height: 20),
                    const Text('Jumlah Tiket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        // Minus Button
                        IconButton(
                          onPressed: _quantity > 1
                              ? () {
                                  setState(() {
                                    _quantity--;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                          iconSize: 32,
                          color: AppTheme.primaryColor,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '$_quantity',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        // Plus Button
                        IconButton(
                          onPressed: _quantity < 10 && _quantity < _selectedTicketType!.remainingQuantity
                              ? () {
                                  setState(() {
                                    _quantity++;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                          iconSize: 32,
                          color: AppTheme.primaryColor,
                        ),
                        const Spacer(),
                        const Text(
                          'Maks. 10 tiket',
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Checkout Button
                    Card(
                      color: AppTheme.primaryDark,
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Pembayaran', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                Text(
                                  _formatCurrency(totalPayment),
                                  style: const TextStyle(color: AppTheme.accentColor, fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const Spacer(),
                            ElevatedButton(
                              onPressed: _isCreatingOrder ? null : _handleCheckout,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.accentColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              ),
                              child: _isCreatingOrder
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text('BELI TIKET'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== LOCAL FORMATTER HELPERS ====================

String _formatCurrency(double val) {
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
  return 'Rp ' + buffer.toString().split('').reversed.join();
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
