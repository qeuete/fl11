import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/product.dart';
import '../../services/product_service.dart';
import 'dart:async';

class ProductCubit extends Cubit<List<Product>> {
  final ProductService service;

  StreamSubscription? _subscription;
  List<Product> _allProducts = [];

  ProductCubit(this.service) : super([]) {
    loadProducts();
  }

  void loadProducts() {
    _subscription?.cancel();
    
    _subscription = service.getProducts().listen((products) {
      if (!isClosed) {
        _allProducts = products;
        emit(products);
      }
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel(); 
    return super.close();
  }

  List<Product> getFilteredProducts({
    required String query,
    required String category,
    required ProductSortType sortType,
  }) {
    var list = category == 'Все' 
        ? _allProducts 
        : _allProducts.where((p) => p.category == category).toList();

    if (query.isNotEmpty) {
      list = list.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    }

    switch (sortType) {
  case ProductSortType.priceLowHigh:
    list.sort((a, b) => a.price.compareTo(b.price));
    break;
  case ProductSortType.priceHighLow:
    list.sort((a, b) => b.price.compareTo(a.price));
    break;
  case ProductSortType.nameLowHigh:
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())); 
    break;
  case ProductSortType.nameHighLow:
    list.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase())); 
    break;
  case ProductSortType.none:
    break;
}

    return list;
  }
}