/* import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; */

class ProductModel{
  const ProductModel({
    required this.id,
    required this.nom_produit,
    required this.description_produit,
    required this.prix_produit
  });
  final String id;
  final String nom_produit;
  final String description_produit;
  final int prix_produit;


  factory  ProductModel.fromFirestore(Map<String,dynamic>document, String id){
    return ProductModel(
      id: id,
      nom_produit: document['nom_produit'],
      description_produit: document['description_produit'],
      prix_produit: document['prix_produit'],
    );

  }
}