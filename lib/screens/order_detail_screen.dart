import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Order? _order;
  bool _isLoading = true;
  String? _error;

  // Payment states
  String _selectedPaymentMethod = 'virtual_account';
  bool _isProcessingAction = false;

  @override
  void initState() {
    super.initState();
    _loadOrderDetail();
  }

  Future<void> _loadOrderDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await AppState.of(context).apiService.getOrderDetail(widget.orderId);
      if (mounted) {
        setState(() {
          _order = fetched;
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

  Future<void> _handleCancel() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Apakah Anda yakin ingin membatalkan pesanan ini? Stok tiket akan dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusCancelled),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;

    setState(() {
      _isProcessingAction = true;
    });

    final apiService = AppState.of(context).apiService;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      final updatedOrder = await apiService.cancelOrder(widget.orderId);
      if (mounted) {
        setState(() {
          _order = updatedOrder;
        });
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dibatalkan')),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Gagal membatalkan: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingAction = false;
        });
      }
    }
  }

  Future<void> _handlePayment() async {
    setState(() {
      _isProcessingAction = true;
    });

    final apiService = AppState.of(context).apiService;
    try {
      final payResult = await apiService.payOrder(
        widget.orderId,
        _selectedPaymentMethod,
      );

      if (mounted) {
        // Show success info dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.check_circle_outline, size: 64, color: AppTheme.statusSuccess),
            title: const Text('Pembayaran Berhasil', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Transaksi simulasi pembayaran Anda telah sukses diselesaikan.', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                _buildInfoRow('Kode Bayar', payResult.paymentCode),
                _buildInfoRow('Metode', payResult.paymentMethod.toUpperCase().replaceAll('_', ' ')),
                _buildInfoRow('Nominal', _formatCurrency(payResult.amount)),
                _buildInfoRow('Tiket Terbit', '${payResult.generatedTicketCount} Tiket'),
              ],
            ),
            actions: [
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Lihat Tiket / Selesai'),
                ),
              ),
            ],
          ),
        );

        // Reload order state to show PAID status
        _loadOrderDetail();
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Gagal Memproses Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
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
          _isProcessingAction = false;
        });
      }
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rincian Transaksi')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rincian Transaksi')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppTheme.statusCancelled),
                const SizedBox(height: 16),
                Text('Gagal memuat pesanan: $_error', style: const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _loadOrderDetail, child: const Text('Coba Lagi')),
              ],
            ),
          ),
        ),
      );
    }

    final order = _order!;
    final item = order.items.first;

    // Status Styling
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (order.status) {
      case 'paid':
        statusColor = AppTheme.statusSuccess;
        statusText = 'Pembayaran Lunas';
        statusIcon = Icons.check_circle;
        break;
      case 'cancelled':
        statusColor = AppTheme.statusCancelled;
        statusText = 'Pesanan Dibatalkan';
        statusIcon = Icons.cancel;
        break;
      case 'expired':
        statusColor = AppTheme.statusExpired;
        statusText = 'Pesanan Kedaluwarsa';
        statusIcon = Icons.timer_off;
        break;
      default:
        statusColor = AppTheme.statusPending;
        statusText = 'Menunggu Pembayaran';
        statusIcon = Icons.pending_actions;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rincian Pesanan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          statusText,
                          style: TextStyle(fontWeight: FontWeight.bold, color: statusColor, fontSize: 16),
                        ),
                        if (order.status == 'pending') ...[
                          const SizedBox(height: 2),
                          Text(
                            'Selesaikan pembayaran sebelum:\n${_formatDateTime(order.expiredAt)}',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ] else if (order.status == 'paid' && order.paidAt != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Dibayar pada: ${_formatDateTime(order.paidAt!)}',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ] else if (order.status == 'cancelled' && order.cancelledAt != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Dibatalkan pada: ${_formatDateTime(order.cancelledAt!)}',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ]
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Transaksi Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Informasi Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 12),
                    _buildInfoRow('Kode Pesanan', order.orderCode),
                    _buildInfoRow('Tanggal Buat', _formatDateTime(order.createdAt)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Item Details Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Item Tiket', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.confirmation_number_outlined, color: AppTheme.primaryColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.eventTitle,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.ticketTypeName} • ${item.quantity} Tiket',
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Harga per Tiket', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        Text(_formatCurrency(item.pricePerTicket), style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kuantitas', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        Text('x ${item.quantity}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Biaya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(
                          _formatCurrency(order.totalAmount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pembayaran Panel (Hanya Tampil Jika Status PENDING)
            if (order.status == 'pending') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Metode Pembayaran (Simulasi)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 16),
                      
                      // VA Option
                      RadioListTile<String>(
                        title: const Text('Virtual Account (VA)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: const Text('Simulasi bayar lewat virtual account bank otomatis.'),
                        value: 'virtual_account',
                        groupValue: _selectedPaymentMethod,
                        fillColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) return AppTheme.primaryColor;
                          return null;
                        }),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedPaymentMethod = val);
                        },
                      ),
                      const Divider(height: 1),
                      // E-Wallet Option
                      RadioListTile<String>(
                        title: const Text('E-Wallet / QRIS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: const Text('Simulasi pembayaran instan dengan dompet digital.'),
                        value: 'e_wallet',
                        groupValue: _selectedPaymentMethod,
                        fillColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) return AppTheme.primaryColor;
                          return null;
                        }),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedPaymentMethod = val);
                        },
                      ),
                      const Divider(height: 1),
                      // Bank Transfer Option
                      RadioListTile<String>(
                        title: const Text('Bank Transfer (Manual)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: const Text('Simulasi transfer bank manual dengan upload bukti.'),
                        value: 'bank_transfer',
                        groupValue: _selectedPaymentMethod,
                        fillColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) return AppTheme.primaryColor;
                          return null;
                        }),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedPaymentMethod = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              ElevatedButton(
                onPressed: _isProcessingAction ? null : _handlePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.statusSuccess,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isProcessingAction
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('SIMULASI BAYAR SEKARANG'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _isProcessingAction ? null : _handleCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.statusCancelled,
                  side: const BorderSide(color: AppTheme.statusCancelled),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('BATALKAN PESANAN', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 32),
            ],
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
