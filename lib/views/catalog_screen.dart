import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/cart/cart_cubit.dart';
import '../cubit/favorites/favorite_cubit.dart';
import '../cubit/products/product_cubit.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import '../models/product.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String searchQuery = '';
  String selectedCategory = 'Все';
  ProductSortType activeSort = ProductSortType.none;

  final categories = ['Все', 'Смарт-часы', 'Телефоны', 'Наушники', 'Телевизоры', 'Пылесосы'];

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: StatefulBuilder(
                builder: (context, setModalState) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Фильтры",
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),

                      const SizedBox(height: 20),

                      /// 📂 Категории
Wrap(
  spacing: 8,
  runSpacing: 8,
  children: categories.map((cat) {
    final isSelected = cat == selectedCategory;
    return ChoiceChip(
      label: Text(
        cat,
        style: TextStyle(
          color: isSelected ? Colors.black : Colors.black87, // <--- цвет текста черный
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (_) {
        setModalState(() => selectedCategory = cat);
      },
      selectedColor: Colors.blue.withOpacity(0.3),
      backgroundColor: Colors.white.withOpacity(0.1), // чуть заметный фон
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.transparent,
        ),
      ),
    );
  }).toList(),
),

                      const SizedBox(height: 20),

                      /// 🔄 Сортировка
                      DropdownButton<ProductSortType>(
                        dropdownColor: Colors.black,
                        value: activeSort,
                        style: const TextStyle(color: Colors.white),
                        items: const [
                          DropdownMenuItem(value: ProductSortType.none, child: Text("По умолчанию")),
                          DropdownMenuItem(value: ProductSortType.priceLowHigh, child: Text("Дешевле")),
                          DropdownMenuItem(value: ProductSortType.priceHighLow, child: Text("Дороже")),
                          DropdownMenuItem(value: ProductSortType.nameLowHigh, child: Text("А-Я")),
                          DropdownMenuItem(value: ProductSortType.nameHighLow, child: Text("Я-А")),
                        ],
                        onChanged: (value) {
                          setModalState(() => activeSort = value!);
                        },
                      ),

                      const SizedBox(height: 20),

                      /// Кнопка применить
                      GestureDetector(
                        onTap: () {
                          setState(() {});
                          Navigator.pop(context);
                        },
                        child: Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00c6ff), Color(0xFF0072ff)],
                            ),
                          ),
                          child: const Center(
                            child: Text("Применить",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductCubit(ProductService()),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0F2027),
                Color(0xFF203A43),
                Color(0xFF2C5364),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),

                /// 🔝 TOP BAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Text(
                        "Каталог",
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.tune, color: Colors.white),
                        onPressed: _openFilterSheet,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                /// 🔍 SEARCH
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Поиск...",
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.search, color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                ),

                const SizedBox(height: 10),

                /// 📦 PRODUCTS
                Expanded(
                  child: BlocBuilder<ProductCubit, List<Product>>(
                    builder: (context, products) {
                      if (products.isEmpty) {
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      }

                      final filtered = context.read<ProductCubit>().getFilteredProducts(
                            query: searchQuery,
                            category: selectedCategory,
                            sortType: activeSort,
                          );

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemBuilder: (context, i) {
                          final product = filtered[i];

                          return BlocBuilder<CartCubit, CartState>(
                            builder: (context, cartState) {
                              return BlocBuilder<FavoriteCubit, FavoriteState>(
                                builder: (context, favState) {
                                  final isInCart = cartState.items.any((e) => e.product.id == product.id);
                                  final isFavorite = favState.isFavorite(product.id);

                                  return ProductCard(
                                    product: product,
                                    isInCart: isInCart,
                                    isFavorite: isFavorite,
                                    onToggleFavorite: () {
                                      context.read<FavoriteCubit>().toggleFavorite(product);
                                    },
                                    onAddToCart: () {
                                      context.read<CartCubit>().addToCart(product);
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}