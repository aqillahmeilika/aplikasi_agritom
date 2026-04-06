// lib/pages/notification_page.dart
import 'package:flutter/material.dart';
import '../theme.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  String? orderId;

  // Default data (fallback bila arguments tidak dikirim)
  List<Map<String, dynamic>> notifications = const [
    {
      'title': 'Order #345',
      'message': 'Your order is Confirmed. Please check everything is okay',
      'time': '10:15 AM',
      'color': Colors.orange,
    },
    {
      'title': 'Order #345',
      'message': 'Your order is currently on your home.',
      'time': '09:10 AM',
      'color': Colors.green,
    },
    {
      'title': 'Order #345',
      'message': 'Your order is Confirmed. Please check everything is okay',
      'time': '08:25 AM',
      'color': Colors.redAccent,
    },
    {
      'title': 'Order #345',
      'message': 'Your Order is Completed. Please rate the experience',
      'time': 'Yesterday',
      'color': Colors.green,
    },
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Ambil data dari arguments (opsional).
    // Harapkan bentuk:
    // arguments: {'orderId': '345', 'updates': <List<Map<String,dynamic>>>}
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map<String, dynamic>) {
      // orderId (opsional)
      if (args['orderId'] != null) {
        orderId = args['orderId'].toString();
      }

      // updates (opsional) — pastikan list-of-map
      final upd = args['updates'];
      if (upd is List) {
        final casted = upd
            .whereType<Map>() // hanya Map
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
            .toList();

        if (casted.isNotEmpty) {
          // jika tidak punya title, inject default dengan orderId
          notifications = casted.map<Map<String, dynamic>>((m) {
            final color = m['color'];
            return {
              'title': m['title'] ?? (orderId != null ? 'Order #$orderId' : 'Order'),
              'message': m['message'] ?? '',
              'time': m['time']?.toString() ?? '',
              'color': color is Color ? color : Colors.green,
            };
          }).toList();
        }
      }
      setState(() {});
    } else if (args is List) {
      // Kalau langsung kirim list notifikasi
      final casted = args
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
      if (casted.isNotEmpty) {
        notifications = casted;
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.red,
      appBar: AppBar(
        backgroundColor: AppTheme.red,
        leading: const BackButton(color: Colors.black),
        centerTitle: true,
        title: Text('NOTIFIKASI', style: AppTheme.title(18)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final n = notifications[index];
          return _NotifCard(
            dotColor: (n['color'] is Color) ? n['color'] as Color : Colors.green,
            title: (n['title'] ?? '').toString(),
            message: (n['message'] ?? '').toString(),
            time: (n['time'] ?? '').toString(),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppTheme.red,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        currentIndex: 2, // 0=Home, 1=Cart, 2=Notif, 3=Profile
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushNamedAndRemoveUntil(context, '/category', (_) => false);
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/cart');
              break;
            case 2:
              // sudah di sini
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/profile');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: ''),
        ],
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final Color dotColor;
  final String title;
  final String message;
  final String time;

  const _NotifCard({
    required this.dotColor,
    required this.title,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.15),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // titik status
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          // isi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(color: Colors.black87),
                ),
              ],
            ),
          ),
          // waktu
          Text(
            time,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
