import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:product_app/providers/product_provider.dart';
import '../widgets/product_tile.dart';
import 'favorites_screen.dart';
import 'stats_screen.dart';
import '../widgets/theme_switch.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int currentTab = 0;
  final ScrollController _scrollController = ScrollController();
  int _loadedCount = 5;
  bool _isLoading = false;
  bool _hasReachedEnd = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        !_hasReachedEnd) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 3));
    final totalProducts = ref.read(productsProvider).value?.length ?? 0;

    if (_loadedCount >= totalProducts) {
      setState(() {
        _hasReachedEnd = true;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _loadedCount += 5;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    final screens = [
      Scaffold(
        appBar: AppBar(
          title: const Text('Co dziś jemy?'),
          actions: const [ThemeSwitch()],
        ),
        body: productsAsync.when(
          data: (products) {
            final visible = products.take(_loadedCount).toList();
            return LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 600;
                final crossAxisCount = isWide ? 2 : 1;

                return Column(
                  children: [
                    Expanded(
                      child: GridView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(8),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 3,
                        ),
                        itemCount: visible.length,
                        itemBuilder:
                            (_, index) => ProductTile(product: visible[index]),
                      ),
                    ),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                  ],
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Text("Błąd ładowania")),
        ),
      ),
      const FavoritesScreen(),
      const StatsScreen(),
    ];

    return Scaffold(
      body: screens[currentTab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTab,
        onTap: (index) => setState(() => currentTab = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Produkty'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Ulubione',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Statystyki',
          ),
        ],
      ),
    );
  }
}
