import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/products/products_bloc.dart';
import 'blocs/products/products_event.dart';
import 'services/api_service.dart';
import 'screens/products_screen.dart';

void main() {
  runApp(const AgriStockApp());
}

class AgriStockApp extends StatelessWidget {
  const AgriStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriStock',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1F3D1F), useMaterial3: true),
      home: BlocProvider(
        create: (_) => ProductsBloc(ApiService())..add(const LoadProducts()),
        child: const ProductsScreen(),
      ),
    );
  }
}
