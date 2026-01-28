import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/datasources/product_remote_datasource.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/repositories/product_repository.dart';
import 'presentation/cubit/products_cubit.dart';
import 'presentation/pages/products_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Display Products',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) {
          final ProductRemoteDataSource remoteDataSource =
              ProductRemoteDataSourceImpl();
          final ProductRepository repository =
              ProductRepositoryImpl(remoteDataSource: remoteDataSource);
          return ProductsCubit(repository: repository);
        },
        child: const ProductsPage(),
      ),
    );
  }
}
