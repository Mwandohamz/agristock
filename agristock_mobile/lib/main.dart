import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/products/products_bloc.dart';
import 'blocs/products/products_event.dart';
import 'blocs/cart/cart_cubit.dart';
import 'services/api_service.dart';
import 'screens/root_shell.dart';

void main() {
  runApp(const AgriStockApp());
}

class AgriStockApp extends StatelessWidget {
  const AgriStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProductsBloc(api)..add(const LoadProducts())),
        BlocProvider(create: (_) => CartCubit()),
      ],
      child: MaterialApp(
        title: 'AgriStock',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1F3D1F), useMaterial3: true),
        home: const RootShell(),
      ),
    );
  }
}
