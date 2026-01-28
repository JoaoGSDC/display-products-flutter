import 'package:equatable/equatable.dart';
import '../../domain/models/product.dart';

abstract class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsLoaded extends ProductsState {
  final List<Product> allProducts;
  final List<Product> displayedProducts;
  final List<String> categories;
  final String? selectedCategory;
  final int currentPage;
  final int pageSize;
  final bool hasMoreItems;
  final bool isLoadingMore;
  final bool isRefreshing;

  const ProductsLoaded({
    required this.allProducts,
    required this.displayedProducts,
    required this.categories,
    this.selectedCategory,
    required this.currentPage,
    required this.pageSize,
    required this.hasMoreItems,
    this.isLoadingMore = false,
    this.isRefreshing = false,
  });

  ProductsLoaded copyWith({
    List<Product>? allProducts,
    List<Product>? displayedProducts,
    List<String>? categories,
    String? selectedCategory,
    int? currentPage,
    int? pageSize,
    bool? hasMoreItems,
    bool? isLoadingMore,
    bool? isRefreshing,
  }) {
    return ProductsLoaded(
      allProducts: allProducts ?? this.allProducts,
      displayedProducts: displayedProducts ?? this.displayedProducts,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      hasMoreItems: hasMoreItems ?? this.hasMoreItems,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
        allProducts,
        displayedProducts,
        categories,
        selectedCategory,
        currentPage,
        pageSize,
        hasMoreItems,
        isLoadingMore,
        isRefreshing,
      ];
}

class ProductsEmpty extends ProductsState {
  final String message;

  const ProductsEmpty({this.message = 'No products available'});

  @override
  List<Object?> get props => [message];
}

class ProductsError extends ProductsState {
  final String message;
  final String errorType;

  const ProductsError({
    required this.message,
    required this.errorType,
  });

  @override
  List<Object?> get props => [message, errorType];
}
