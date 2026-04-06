import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/db_helper.dart';
import '../services/order_service.dart';
import '../model/order_status.dart';
import '../theme.dart';
import 'package:collection/collection.dart';

class OrderStatusDetailPage extends StatefulWidget {
  final int? orderId;

  const OrderStatusDetailPage({Key? key, this.orderId}) : super(key: key);

  @override
  State<OrderStatusDetailPage> createState() => _OrderStatusDetailPageState();
}

class _OrderStatusDetailPageState extends State<OrderStatusDetailPage> {
  final OrderService _orderService = OrderService();
  final DbHelper _dbHelper = DbHelper();

  int? _orderId;
  bool _loadingInit = true;
  List<OrderStatus> _statuses = [];
  Timer? _refreshTimer;
  DateTime? _lastSync;
  bool _isSyncing = false;

  final List<String> _steps = [
    'Order Confirmed',
    'Order Processed',
    'On Delivery',
    'Order Completed',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    int? id = widget.orderId;

    if (id == null) {
      final prefs = await SharedPreferences.getInstance();
      final orderIdStr = prefs.getString('order_id');
      if (orderIdStr != null && orderIdStr.isNotEmpty) {
        id = int.tryParse(orderIdStr);
      }
    }

    if (id == null) {
      setState(() => _loadingInit = false);
      return;
    }

    setState(() {
      _orderId = id;
      _loadingInit = false;
    });

    await _refresh();

    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _refresh(silent: true);
    });
  }

  Future<void> _refresh({bool silent = false}) async {
    if (_orderId == null) return;

    setState(() => _isSyncing = true);

    try {
      final data = await _orderService.getStatusesByOrderId(_orderId!);

      if (mounted) {
        setState(() {
          _statuses = data;
          _lastSync = DateTime.now();
          _isSyncing = false;
        });

        if (!silent) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✔️ Status pesanan diperbarui.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
      if (!silent && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('⚠️ Error: $e')));
      }
    }
  }

  String _formatDatetime(DateTime dt) {
    final d =
        '${dt.day.toString().padLeft(2, "0")}-${dt.month.toString().padLeft(2, "0")}-${dt.year}';
    final t =
        '${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}';
    return '$d  $t';
  }

  String _formatTimeOnly(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}:${dt.second.toString().padLeft(2, "0")}';

  IconData _leadingIconForStep(String step) {
    switch (step) {
      case 'Order Confirmed':
        return Icons.thumb_up;
      case 'Order Processed':
        return Icons.autorenew;
      case 'On Delivery':
        return Icons.local_shipping;
      case 'Order Completed':
        return Icons.done_all;
      case 'Cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  OrderStatus? _findStatusByName(String name) {
    return _statuses.firstWhereOrNull(
      (s) => s.status.toLowerCase() == name.toLowerCase(),
    );
  }

  Widget _statusIcon(bool done, {bool cancelled = false}) {
    if (cancelled) {
      return CircleAvatar(
        radius: 22,
        backgroundColor: Colors.red,
        child: const Icon(Icons.close, color: Colors.white),
      );
    }

    return CircleAvatar(
      radius: 22,
      backgroundColor: done ? Colors.green : Colors.grey.shade300,
      child: done
          ? const Icon(Icons.check, color: Colors.white)
          : const Icon(Icons.circle_outlined, color: Colors.black54),
    );
  }

  Widget _buildSyncStatus() {
    if (_isSyncing) {
      return const Text(
        '⟳ Menyinkronkan...',
        style: TextStyle(color: Colors.black54, fontSize: 12),
      );
    }
    if (_lastSync != null) {
      return Text(
        '✔️ Terakhir: ${_formatTimeOnly(_lastSync!)}',
        style: const TextStyle(color: Colors.black54, fontSize: 12),
      );
    }
    return const Text(
      'Menunggu sinkronisasi...',
      style: TextStyle(color: Colors.black54, fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.red;

    final latest = _statuses.isNotEmpty ? _statuses.last : null;
    final statusText = latest?.status ?? 'Pending';
    final detailsText = latest?.note ?? 'Menunggu konfirmasi admin.';

    return Scaffold(
      backgroundColor: primary,
      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/category', (route) => false);
            }
          },
        ),
        centerTitle: true,
        title: Column(
          children: [
            const Text('Order Status', style: TextStyle(color: Colors.black)),
            const SizedBox(height: 2),
            _buildSyncStatus(),
          ],
        ),
      ),
      body: SafeArea(
        child: _loadingInit
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircleAvatar(radius: 48, backgroundColor: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text(
                      'Order ID: ${_orderId ?? "Unknown"}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text('Status: $statusText'),
                    const SizedBox(height: 8),
                    Text('Details: $detailsText'),
                    const SizedBox(height: 20),

                    Expanded(
                      child: ListView.separated(
                        itemCount: _steps.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, idx) {
                          final step = _steps[idx];
                          final obj = _findStatusByName(step);
                          final done = obj != null;

                          final cancelled = _statuses.any(
                            (s) => s.status.toLowerCase() == 'cancelled',
                          );

                          final timeText =
                              done ? _formatDatetime(obj!.datetime) : 'Belum tersedia';
                          final note = done ? (obj!.note ?? '-') : '';

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cancelled && step == 'Cancelled'
                                  ? Colors.red.shade100
                                  : done
                                      ? Colors.red.shade50
                                      : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: done
                                  ? Border.all(color: Colors.green, width: 2)
                                  : Border.all(color: Colors.black12),
                            ),
                            child: Row(
                              children: [
                                _statusIcon(done,
                                    cancelled: cancelled && step == 'Cancelled'),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(_leadingIconForStep(step),
                                              color: Colors.black54),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              step,
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(timeText,
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: done
                                                  ? Colors.black87
                                                  : Colors.black45)),
                                      if (done)
                                        Text('Catatan: $note',
                                            style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.black54)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Perbarui Status Sekarang'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: () => _refresh(),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
