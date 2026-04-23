import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Future<List<Map<String, dynamic>>> fetchProducts(int start, int limit) async {
    DataSnapshot snapshot =
    await _db.child('products').orderByKey().limitToFirst(limit).get();

    if (snapshot.value != null) {
      Map<dynamic, dynamic> values = snapshot.value as Map<dynamic, dynamic>;
      return values.entries.map((e) => {
        "id": e.key,
        "URL": e.value['URL'],
        "category_name": e.value['category_name'],
        "category_id": e.value['category_id'],
        "name_arabic": e.value['name_arabic'],
        "name_english": e.value['name_english'],
        "highest_quantity": e.value['highest_quantity'],
        "lowest_quantity": e.value['lowest_quantity'],
        "offer": e.value['offer'],
        "primary": e.value['primary'],
        "primary": e.value['primary'],
        "primary_price": e.value['primary_price'],
        "primary_stock_quantity": e.value['primary_stock_quantity'],
        "primary_warning_quantity": e.value['primary_warning_quantity'],
        "secondary": e.value['secondary'],
        "secondary_price": e.value['secondary_price'],
        "secondary_stock_quantity": e.value['secondary_stock_quantity'],
        "secondary_stock_quantity": e.value['secondary_stock_quantity'],
        "secondary_warning_quantity": e.value['secondary_warning_quantity'],
        "sup_category_id": e.value['sup_category_id'],
        "sup_category_name": e.value['sup_category_name'],
        "Approved_by_admin": e.value['Approved_by_admin'],

      }).toList();

    }
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchCategories(int start, int limit) async {
    DataSnapshot snapshot =
    await _db.child('categories').orderByKey().limitToFirst(limit).get();

    if (snapshot.value != null) {
      Map<dynamic, dynamic> values = snapshot.value as Map<dynamic, dynamic>;
      return values.entries.map((e) => {
        "id": e.key,
        "name": e.value['name'],
        "name_arabic": e.value['name_arabic'],
        "URL": e.value['URL'],
        "Approved_by_admin": e.value['Approved_by_admin'],

      }).toList();
    }
    return [];
  }
}
