import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  TicketDetail? _ticket;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTicketDetail();
  }

  Future<void> _loadTicketDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetched = await AppState.of(context).apiService.getTicketDetail(widget.ticketId);
      if (mounted) {
        setState(() {
          _ticket = fetched;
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
      return Scaffold(
        appBar: AppBar(title: const Text('Memuat E-Tiket...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('E-Tiket Detail')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppTheme.statusCancelled),
                const SizedBox(height: 16),
                Text('Gagal memuat tiket: $_error', style: const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _loadTicketDetail, child: const Text('Coba Lagi')),
              ],
            ),
          ),
        ),
      );
    }

    final ticket = _ticket!;
    
    // Status styling
    Color statusColor = AppTheme.statusSuccess;
    String statusText = 'TIKET AKTIF';
    if (ticket.status == 'used') {
      statusColor = AppTheme.statusExpired;
      statusText = 'SUDAH TERPAKAI';
    } else if (ticket.status == 'cancelled') {
      statusColor = AppTheme.statusCancelled;
      statusText = 'TIKET DIBATALKAN';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Tiket Masuk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Ticket Card Container (Tebbal/Ticket Shape)
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Column(
                children: [
                  // Upper Part: Status & QR Code
                  Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.04),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            statusText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // QR Code Box (Custom Mock QR Code)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: CustomPaint(
                            size: const Size(180, 180),
                            painter: MockQrPainter(data: ticket.qrCodeValue),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Ticket Code
                        Text(
                          ticket.ticketCode,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Pindai QR Code di atas saat masuk lokasi acara',
                          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  
                  // Dotted Separator line with side notches (Ticket notch UI)
                  const TicketSeparator(),
                  
                  // Lower Part: Event & Holder details
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          ticket.event.title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 16),
                        
                        // Details Grid
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildDetailField('Kategori Tiket', ticket.ticketType.name),
                            ),
                            Expanded(
                              child: _buildDetailField('Harga Tiket', _formatCurrency(ticket.ticketType.price)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildDetailField('Tanggal Acara', _formatDateTime(ticket.event.eventAt)),
                            ),
                            Expanded(
                              child: _buildDetailField('Lokasi/Kota', ticket.event.city),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildDetailField('Tempat Pelaksanaan', ticket.event.venueName),
                        if (ticket.event.venueAddress.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            ticket.event.venueAddress,
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                        
                        const Divider(height: 32),
                        
                        // Holder Info
                        const Text(
                          'PEMEGANG TIKET',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary, letterSpacing: 0.8),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.08),
                              child: const Icon(Icons.person, size: 18, color: AppTheme.primaryColor),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ticket.holder.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                                ),
                                Text(
                                  ticket.holder.email,
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Tuntutan Persyaratan
            const Text(
              'Syarat & Ketentuan Masuk:\n1. E-Tiket resmi wajib ditunjukkan di pintu masuk.\n2. QR Code hanya berlaku untuk satu kali pemindaian masuk.\n3. Panitia berhak membatalkan tiket jika ditemukan pelanggaran.',
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
        ),
      ],
    );
  }
}

// Custom Painter untuk Menggambar Mock QR Code
class MockQrPainter extends CustomPainter {
  final String data;

  MockQrPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final paintBlack = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    // Draw 3 position indicators in corners (standard QR markers)
    // 1. Top Left
    _drawMarker(canvas, const Offset(0, 0), 45, paintBlack);
    // 2. Top Right
    _drawMarker(canvas, Offset(size.width - 45, 0), 45, paintBlack);
    // 3. Bottom Left
    _drawMarker(canvas, Offset(0, size.height - 45), 45, paintBlack);

    // Draw some random grid-like QR blocks in between to make it look real
    // Seeded-like drawing based on hash of string
    final hashVal = data.hashCode;
    
    final blockSize = size.width / 15; // 15x15 grid
    
    for (int col = 0; col < 15; col++) {
      for (int row = 0; row < 15; row++) {
        // Skip corner marker areas (top-left 5x5, top-right 5x5, bottom-left 5x5)
        if (col < 5 && row < 5) continue;
        if (col >= 10 && row < 5) continue;
        if (col < 5 && row >= 10) continue;

        // Deterministic blocks
        final blockHash = (col * 17 + row * 31 + hashVal).abs();
        if (blockHash % 3 == 0 || blockHash % 7 == 2) {
          canvas.drawRect(
            Rect.fromLTWH(col * blockSize, row * blockSize, blockSize, blockSize),
            paintBlack,
          );
        }
      }
    }
  }

  void _drawMarker(Canvas canvas, Offset offset, double width, Paint paint) {
    // Outer square
    canvas.drawRect(
      Rect.fromLTWH(offset.dx, offset.dy, width, width),
      paint,
    );
    // White inner border
    canvas.drawRect(
      Rect.fromLTWH(offset.dx + 6, offset.dy + 6, width - 12, width - 12),
      Paint()..color = Colors.white..style = PaintingStyle.fill,
    );
    // Black center square
    canvas.drawRect(
      Rect.fromLTWH(offset.dx + 12, offset.dy + 12, width - 24, width - 24),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Tiket Notch Separator
class TicketSeparator extends StatelessWidget {
  const TicketSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 8.0;
        const dashHeight = 1.5;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        
        return Stack(
          alignment: Alignment.center,
          children: [
            // Notch kiri & kanan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Transform.translate(
                  offset: const Offset(-8, 0),
                  child: Container(
                    height: 16,
                    width: 16,
                    decoration: const BoxDecoration(
                      color: AppTheme.backgroundColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(8, 0),
                  child: Container(
                    height: 16,
                    width: 16,
                    decoration: const BoxDecoration(
                      color: AppTheme.backgroundColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            // Dotted Line
            Flex(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              direction: Axis.horizontal,
              children: List.generate(dashCount, (_) {
                return const SizedBox(
                  width: dashWidth,
                  height: dashHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: AppTheme.borderColor),
                  ),
                );
              }),
            ),
          ],
        );
      },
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
