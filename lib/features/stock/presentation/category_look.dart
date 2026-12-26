import 'package:flutter/material.dart';

/// The icon of a category, from the key the web stores
/// (src/domain/entities/category.ts). Unknown keys get a tag.
IconData categoryIcon(String? key) => _icons[key] ?? Icons.sell_outlined;

const _icons = <String, IconData>{
  'bebidas': Icons.local_drink_outlined,
  'aguas': Icons.water_drop_outlined,
  'jugos': Icons.emoji_food_beverage_outlined,
  'energizantes': Icons.bolt_outlined,
  'licores': Icons.wine_bar_outlined,
  'cocteles': Icons.local_bar_outlined,
  'cervezas': Icons.sports_bar_outlined,
  'cafe': Icons.coffee_outlined,
  'snacks': Icons.fastfood_outlined,
  'frutos_secos': Icons.grain_outlined,
  'galletas': Icons.cookie_outlined,
  'bizcochos': Icons.cake_outlined,
  'chocolates': Icons.view_module_outlined,
  'caramelos': Icons.auto_awesome_outlined,
  'dulces': Icons.auto_awesome_outlined,
  'cereales': Icons.breakfast_dining_outlined,
  'helados': Icons.icecream_outlined,
  'panaderia': Icons.bakery_dining_outlined,
  'abarrotes': Icons.shopping_basket_outlined,
  'lacteos': Icons.local_drink_outlined,
  'huevos': Icons.egg_outlined,
  'carnes': Icons.kebab_dining_outlined,
  'pescados': Icons.set_meal_outlined,
  'frutas': Icons.spa_outlined,
  'verduras': Icons.eco_outlined,
  'alimentos': Icons.lunch_dining_outlined,
  'comidas': Icons.restaurant_outlined,
  'limpieza': Icons.cleaning_services_outlined,
  'higiene': Icons.soap_outlined,
  'bebes': Icons.child_friendly_outlined,
  'farmacia': Icons.medication_outlined,
  'mascotas': Icons.pets_outlined,
  'regalos': Icons.card_giftcard_outlined,
  'adornos': Icons.celebration_outlined,
  'utiles': Icons.edit_outlined,
  'pilas': Icons.battery_full_outlined,
  'hogar': Icons.home_outlined,
  'otros': Icons.sell_outlined,
};

/// Soft background and icon colours of a category's placeholder: always the
/// same for the same category.
({Color light, Color dark, Color icon}) categoryColors(int categoryId) =>
    _palette[categoryId % _palette.length];

const _palette = [
  (light: Color(0xFFEAF1FF), dark: Color(0xFFCFDDFA), icon: Color(0xFF2F4F93)),
  (light: Color(0xFFFFF3E0), dark: Color(0xFFFBDDB0), icon: Color(0xFF9A5B0B)),
  (light: Color(0xFFE8F7F0), dark: Color(0xFFC3E8D7), icon: Color(0xFF1F7053)),
  (light: Color(0xFFFDECEF), dark: Color(0xFFF7CDD5), icon: Color(0xFFA2304A)),
  (light: Color(0xFFF1EDFC), dark: Color(0xFFDAD0F6), icon: Color(0xFF5B45A0)),
  (light: Color(0xFFE6F6F9), dark: Color(0xFFBFE4EC), icon: Color(0xFF1C6C7D)),
];
