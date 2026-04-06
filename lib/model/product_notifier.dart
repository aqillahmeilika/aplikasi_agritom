import 'package:flutter/material.dart';

class ProductNotifier extends ChangeNotifier {
  // Method ini dipanggil oleh Admin Page setiap kali produk diubah atau ditambahkan.
  void notifyProductChange() {
    notifyListeners();
  }
}
