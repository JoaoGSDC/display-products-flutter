import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/products_cubit.dart';
import '../cubit/products_state.dart';
import '../../domain/models/product.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final cubit = context.read<ProductsCubit>();
      final currentState = cubit.state;
      if (currentState is ProductsLoaded &&
          currentState.hasMoreItems &&
          !currentState.isLoadingMore) {
        cubit.loadMoreProducts();
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    return currentScroll >= (maxScroll * 0.8);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        centerTitle: true,
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          if (state is ProductsInitial) {
            context.read<ProductsCubit>().loadProducts(preserveCategory: null);
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ProductsLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ProductsError) {
            return _buildErrorState(context, state);
          }

          if (state is ProductsEmpty) {
            return _buildEmptyState(context, state);
          }

          if (state is ProductsLoaded) {
            final totalProducts = state.selectedCategory == null
                ? state.allProducts.length
                : state.allProducts
                    .where((p) => p.category == state.selectedCategory)
                    .length;

            return Column(
              children: [
                _buildCategoryFilter(context, state),
                if (state.displayedProducts.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceVariant
                        .withOpacity(0.3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Mostrando ${state.displayedProducts.length} de $totalProducts produtos',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      if (state.selectedCategory != null) {
                        await context.read<ProductsCubit>().refreshCategory();
                      } else {
                        await context.read<ProductsCubit>().loadProducts(
                              preserveCategory: state.selectedCategory,
                            );
                      }
                    },
                    child: Stack(
                      children: [
                        state.displayedProducts.isEmpty
                            ? _buildEmptyProductsFeedback(context, state)
                            : ListView.builder(
                                controller: _scrollController,
                                itemCount: state.displayedProducts.length +
                                    (state.isLoadingMore ? 1 : 0) +
                                    (state.hasMoreItems && !state.isLoadingMore
                                        ? 1
                                        : 0),
                                padding: const EdgeInsets.all(8),
                                itemBuilder: (context, index) {
                                  if (index < state.displayedProducts.length) {
                                    return ProductCard(
                                      product: state.displayedProducts[index],
                                    );
                                  } else if (index ==
                                          state.displayedProducts.length &&
                                      state.isLoadingMore) {
                                    return Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Column(
                                        children: [
                                          const CircularProgressIndicator(),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Carregando mais produtos...',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Colors.grey[600],
                                                ),
                                          ),
                                        ],
                                      ),
                                    );
                                  } else {
                                    return _buildLoadMoreButton(context);
                                  }
                                },
                              ),
                        if (state.isRefreshing &&
                            state.displayedProducts.isNotEmpty)
                          Container(
                            color: Colors.black.withOpacity(0.3),
                            child: Center(
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CircularProgressIndicator(),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Atualizando produtos...',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context, ProductsLoaded state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            'Category:',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCategoryChip(
                    context,
                    label: 'All',
                    isSelected: state.selectedCategory == null,
                    onTap: () {
                      context.read<ProductsCubit>().filterByCategory(null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ...state.categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildCategoryChip(
                        context,
                        label: category,
                        isSelected: state.selectedCategory == category,
                        onTap: () {
                          context
                              .read<ProductsCubit>()
                              .filterByCategory(category);
                        },
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  _buildCategoryChip(
                    context,
                    label: 'video-games',
                    isSelected: state.selectedCategory == 'video-games',
                    onTap: () {
                      context
                          .read<ProductsCubit>()
                          .filterByCategory('video-games');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
    );
  }

  Widget _buildLoadMoreButton(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        if (state is! ProductsLoaded) return const SizedBox.shrink();

        final isLoading = state.isLoadingMore;
        final hasMore = state.hasMoreItems;

        if (!hasMore) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: ElevatedButton.icon(
              onPressed: isLoading
                  ? null
                  : () {
                      context.read<ProductsCubit>().loadMoreProducts();
                    },
              icon: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.expand_more),
              label: Text(isLoading ? 'Carregando...' : 'Carregar Mais'),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, ProductsError state) {
    IconData iconData;
    Color iconColor;

    switch (state.errorType) {
      case 'timeout':
        iconData = Icons.timer_off;
        iconColor = Colors.orange;
        break;
      case 'network':
        iconData = Icons.wifi_off;
        iconColor = Colors.red;
        break;
      case 'http':
        iconData = Icons.error_outline;
        iconColor = Colors.red;
        break;
      default:
        iconData = Icons.error_outline;
        iconColor = Colors.red;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              iconData,
              size: 64,
              color: iconColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading products',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context
                    .read<ProductsCubit>()
                    .loadProducts(preserveCategory: null);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyProductsFeedback(
      BuildContext context, ProductsLoaded state) {
    final isFictitiousCategory = state.selectedCategory != null &&
        !state.categories.contains(state.selectedCategory);

    final message = isFictitiousCategory
        ? 'No momento não há produtos disponíveis nesta categoria. Tente novamente mais tarde ou escolha outra categoria.'
        : state.selectedCategory == null
            ? 'No momento não há produtos disponíveis. Tente atualizar a lista.'
            : 'No momento não há produtos disponíveis na categoria "${state.selectedCategory}". Tente outra categoria ou atualize a lista.';

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 80),
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhum produto encontrado',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, currentState) {
                final isRefreshing =
                    currentState is ProductsLoaded && currentState.isRefreshing;

                return ElevatedButton.icon(
                  onPressed: isRefreshing
                      ? null
                      : () async {
                          if (state.selectedCategory != null) {
                            await context
                                .read<ProductsCubit>()
                                .refreshCategory();
                          } else {
                            await context.read<ProductsCubit>().loadProducts(
                                  preserveCategory: state.selectedCategory,
                                );
                          }
                        },
                  icon: isRefreshing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(isRefreshing ? 'Atualizando...' : 'Atualizar'),
                );
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ProductsEmpty state) {
    final isCategoryNotFound = state.message.contains('does not exist');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCategoryNotFound
                  ? Icons.category_outlined
                  : Icons.inventory_2_outlined,
              size: 64,
              color: isCategoryNotFound ? Colors.orange[400] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              isCategoryNotFound ? 'Category Not Found' : 'No Products',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isCategoryNotFound)
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<ProductsCubit>().filterByCategory(null);
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to All'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                if (isCategoryNotFound) const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<ProductsCubit>().loadProducts();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                product.image,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 100,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: 100,
                    height: 100,
                    color: Colors.grey[200],
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      product.category.toUpperCase(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.blue[900],
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
