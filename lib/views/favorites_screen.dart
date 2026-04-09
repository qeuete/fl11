import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favorites/favorite_cubit.dart';
import '../cubit/cart/cart_cubit.dart';
import '../widgets/product_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String selectedCategory = 'Все';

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
                      const Text(
                        "Фильтр",
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categories.map((cat) {
                          final isSelected = cat == selectedCategory;

                          return ChoiceChip(
                            label: Text(cat),
                            selected: isSelected,
                            onSelected: (_) {
                              setModalState(() => selectedCategory = cat);
                            },
                            selectedColor: Colors.blue.withOpacity(0.3),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                            ),
                            backgroundColor: Colors.white.withOpacity(0.05),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 20),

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
                            child: Text(
                              "Применить",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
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
    return Scaffold(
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
                      "Избранное",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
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

              /// ❤️ CONTENT
              Expanded(
                child: BlocBuilder<FavoriteCubit, FavoriteState>(
                  builder: (context, favState) {
                    final items = favState.items;

                    if (items.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.favorite_border, size: 70, color: Colors.white30),
                            SizedBox(height: 10),
                            Text(
                              "Пусто",
                              style: TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      );
                    }

                    /// 📂 ФИЛЬТРАЦИЯ
                    final filtered = selectedCategory == 'Все'
                        ? items
                        : items.where((e) => e.product.category == selectedCategory).toList();

                    return BlocBuilder<CartCubit, CartState>(
                      builder: (context, cartState) {
                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemBuilder: (context, index) {
                            final product = filtered[index].product;

                            final isInCart = cartState.items
                                .any((item) => item.product.id == product.id);

                            return ProductCard(
                              product: product,
                              isInCart: isInCart,
                              isFavorite: true,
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}