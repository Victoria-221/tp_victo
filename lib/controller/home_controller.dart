import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:l4_seance_2/model/product_model.dart';
class HomeController {
  
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ProductModel>> getAllProducts() {
    return _db.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }
}