import 'package:get/get.dart';

class FavoritesController extends GetxController {
  final products = <Map<String, dynamic>>[].obs;

  bool contains(String barcode) =>
      products.any((product) => product['barcode'] == barcode);

  bool toggleProduct(Map<String, dynamic> product) {
    final barcode = product['barcode']?.toString() ?? '';
    if (barcode.isEmpty) return false;

    final index = products.indexWhere((item) => item['barcode'] == barcode);
    if (index >= 0) {
      products.removeAt(index);
      return false;
    }

    products.insert(0, Map<String, dynamic>.from(product));
    return true;
  }
}
