class OrderStatus {
  final int? id;
  final int orderId;
  final String status;
  final DateTime datetime;
  final String? note;

  OrderStatus({this.id, required this.orderId, required this.status, required this.datetime, this.note});

  Map<String, dynamic> toMap() => {
    'id': id,
    'orderId': orderId,
    'status': status,
    'datetime': datetime.toIso8601String(),
    'note': note,
  };

  factory OrderStatus.fromMap(Map<String, dynamic> m) {
    int parseInt(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;
    DateTime parseDt(dynamic v) {
      if (v is DateTime) return v;
      try { return DateTime.parse(v.toString()); } catch (_) { return DateTime.now(); }
    }
    return OrderStatus(
      id: m['id'] == null ? null : parseInt(m['id']),
      orderId: parseInt(m['orderId']),
      status: (m['status'] ?? '').toString(),
      datetime: parseDt(m['datetime']),
      note: m['note']?.toString(),
    );
  }
}
