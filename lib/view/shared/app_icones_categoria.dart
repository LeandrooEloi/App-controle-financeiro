import 'package:flutter/material.dart';

class AppIconesCategoria {
  // chaves persistidas no SQLite em Categoria.icone (TEXT) [file:2]
  static const String restaurant = 'restaurant';
  static const String shoppingCart = 'shopping_cart';
  static const String directionsCar = 'directions_car';
  static const String home = 'home';
  static const String fitnessCenter = 'fitness_center';
  static const String payments = 'payments';
  static const String medicalServices = 'medical_services';
  static const String flight = 'flight';
  static const String school = 'school';
  static const String moreHoriz = 'more_horiz';

  static const List<String> keys = [
    restaurant,
    shoppingCart,
    directionsCar,
    home,
    fitnessCenter,
    payments,
    medicalServices,
    flight,
    school,
    moreHoriz,
  ];

  static const Map<String, IconData> _map = {
    restaurant: Icons.restaurant_outlined,
    shoppingCart: Icons.shopping_cart_outlined,
    directionsCar: Icons.directions_car_outlined,
    home: Icons.home_outlined,
    fitnessCenter: Icons.fitness_center_outlined,
    payments: Icons.payments_outlined,
    medicalServices: Icons.medical_services_outlined,
    flight: Icons.flight_outlined,
    school: Icons.school_outlined,
    moreHoriz: Icons.more_horiz,
  };

  static IconData fromKey(String? key) {
    final k = key?.trim();
    if (k == null || k.isEmpty) return Icons.category_outlined;
    return _map[k] ?? Icons.category_outlined;
  }
}
