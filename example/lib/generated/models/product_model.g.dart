// GENERATED CODE - DO NOT MODIFY BY HAND

import 'package:fuex/fuex.dart';

class ProductModel extends FuexSchema {
  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    this.discount,
  });

  final String id;
  final String title;
  final double price;
  final double? discount;

  @override
  ValidationResult validate() {
    final errors = <String, String>{};
    FieldValidator('id', id).required().validate()?.let((e) => errors['id'] = e);
    FieldValidator('title', title).required().minLength(3).validate()?.let((e) => errors['title'] = e);
    FieldValidator('price', price).required().isNumeric().validate()?.let((e) => errors['price'] = e);
    return errors.isEmpty ? ValidationResult.valid() : ValidationResult.invalid(errors);
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'discount': discount,
  };
}
