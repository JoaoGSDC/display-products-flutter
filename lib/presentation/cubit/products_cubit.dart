import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/models/product.dart';
import '../../data/datasources/product_remote_datasource.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final ProductRepository repository;
  static const int pageSize = 10;

  ProductsCubit({required this.repository}) : super(const ProductsInitial());

  Future<void> loadProducts({String? preserveCategory}) async {
    final currentState = state;
    final categoryToPreserve = preserveCategory ??
        (currentState is ProductsLoaded ? currentState.selectedCategory : null);

    emit(const ProductsLoading());
    try {
      final products = await repository.getProducts();

      if (products.isEmpty) {
        emit(const ProductsEmpty(
            message: 'No products available at this time.'));
        return;
      }

      final categories = _extractCategories(products);

      final filteredProducts = categoryToPreserve == null
          ? products
          : products
              .where((product) => product.category == categoryToPreserve)
              .toList();

      final displayedProducts = filteredProducts.isEmpty
          ? <Product>[]
          : _getPaginatedProducts(filteredProducts, 1, pageSize);
      final hasMoreItems =
          filteredProducts.isNotEmpty && filteredProducts.length > pageSize;

      emit(ProductsLoaded(
        allProducts: products,
        displayedProducts: displayedProducts,
        categories: categories,
        selectedCategory: categoryToPreserve,
        currentPage: 1,
        pageSize: pageSize,
        hasMoreItems: hasMoreItems,
        isLoadingMore: false,
        isRefreshing: false,
      ));
    } on TimeoutException catch (e) {
      emit(ProductsError(
        message: _getErrorMessage(e),
        errorType: 'timeout',
      ));
    } on HttpException catch (e) {
      emit(ProductsError(
        message: _getErrorMessage(e),
        errorType: 'http',
      ));
    } on NetworkException catch (e) {
      emit(ProductsError(
        message: _getErrorMessage(e),
        errorType: 'network',
      ));
    } on InvalidResponseException catch (e) {
      emit(ProductsError(
        message: _getErrorMessage(e),
        errorType: 'invalid_response',
      ));
    } catch (e) {
      emit(ProductsError(
        message: _getErrorMessage(e),
        errorType: 'unknown',
      ));
    }
  }

  void filterByCategory(String? category) {
    final currentState = state;
    if (currentState is! ProductsLoaded) return;

    final filteredProducts = category == null
        ? currentState.allProducts
        : currentState.allProducts
            .where((product) => product.category == category)
            .toList();

    final displayedProducts = filteredProducts.isEmpty
        ? <Product>[]
        : _getPaginatedProducts(filteredProducts, 1, pageSize);
    final hasMoreItems =
        filteredProducts.isNotEmpty && filteredProducts.length > pageSize;

    emit(currentState.copyWith(
      displayedProducts: displayedProducts,
      selectedCategory: category,
      currentPage: 1,
      hasMoreItems: hasMoreItems,
      isLoadingMore: false,
      isRefreshing: false,
      categories: currentState.categories,
    ));
  }

  Future<void> refreshCategory() async {
    final currentState = state;
    if (currentState is! ProductsLoaded) return;
    if (currentState.selectedCategory == null) return;

    emit(currentState.copyWith(isRefreshing: true));

    await Future.delayed(const Duration(milliseconds: 800));

    final updatedState = state;
    if (updatedState is! ProductsLoaded) return;

    filterByCategory(updatedState.selectedCategory);
  }

  Future<void> loadMoreProducts() async {
    final currentState = state;
    if (currentState is! ProductsLoaded) return;
    if (!currentState.hasMoreItems || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    await Future.delayed(const Duration(milliseconds: 500));

    final updatedState = state;
    if (updatedState is! ProductsLoaded) return;

    final filteredProducts = updatedState.selectedCategory == null
        ? updatedState.allProducts
        : updatedState.allProducts
            .where(
                (product) => product.category == updatedState.selectedCategory)
            .toList();

    final nextPage = updatedState.currentPage + 1;
    final startIndex = updatedState.displayedProducts.length;
    final endIndex = nextPage * pageSize;

    final newProducts = endIndex >= filteredProducts.length
        ? filteredProducts
        : [
            ...updatedState.displayedProducts,
            ...filteredProducts.sublist(startIndex, endIndex),
          ];

    final hasMoreItems = newProducts.length < filteredProducts.length;

    emit(updatedState.copyWith(
      displayedProducts: newProducts,
      currentPage: nextPage,
      hasMoreItems: hasMoreItems,
      isLoadingMore: false,
      isRefreshing: false,
      categories: updatedState.categories,
    ));
  }

  List<String> _extractCategories(List<Product> products) {
    final categoriesSet = <String>{};
    for (final product in products) {
      categoriesSet.add(product.category);
    }
    final categories = categoriesSet.toList()..sort();
    return categories;
  }

  List<Product> _getPaginatedProducts(
      List<Product> products, int page, int size) {
    final endIndex = page * size;
    if (endIndex >= products.length) {
      return products;
    }
    return products.sublist(0, endIndex);
  }

  String _getErrorMessage(dynamic error) {
    final errorString = error.toString();
    if (errorString.contains('timeout')) {
      return 'Request timeout. Please check your internet connection and try again.';
    } else if (errorString.contains('Network error')) {
      return 'Network error. Please check your internet connection and try again.';
    } else if (errorString.contains('status code')) {
      return 'Server error. Please try again later.';
    } else if (errorString.contains('Invalid response')) {
      return 'Invalid response from server. Please try again later.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
