import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/theme_mode_button.dart';
import '../../data/auth/auth_models.dart';
import '../auth/auth_notifier.dart';
import 'catalog_notifier.dart';
import 'catalog_search_bar.dart';
import 'catalog_state.dart';
import 'home_status_views.dart';
import 'product_card.dart';
import 'profile_notifier.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar?'),
          content: const Text('Sesi dan token tersimpan akan dihapus.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }

  Future<void> _onRefresh(WidgetRef ref) {
    return Future.wait([
      ref.read(profileProvider.notifier).reload(),
      ref.read(catalogProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          const ThemeModeButton(),
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => _confirmLogout(context, ref),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 240) {
            ref.read(catalogProvider.notifier).loadMore();
          }
          return false;
        },
        child: RefreshIndicator(
          onRefresh: () => _onRefresh(ref),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _ProfileHeader(profile: profile)),
              const SliverToBoxAdapter(child: CatalogSearchBar()),
              ..._catalogSlivers(ref, catalog),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _catalogSlivers(WidgetRef ref, CatalogState catalog) {
    if (catalog.isLoading && catalog.products.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (catalog.errorMessage != null && catalog.products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorRetryView(
            message: catalog.errorMessage!,
            onRetry: () => ref.read(catalogProvider.notifier).loadInitial(),
          ),
        ),
      ];
    }

    if (catalog.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            message: catalog.query.isEmpty
                ? 'Tidak ada produk.'
                : 'Tidak ada hasil untuk "${catalog.query}".',
            onRetry: () => ref.read(catalogProvider.notifier).loadInitial(),
          ),
        ),
      ];
    }

    return [
      SliverList.builder(
        itemCount: catalog.products.length,
        itemBuilder: (context, index) {
          return ProductCard(
            product: catalog.products[index],
            onTap: () =>
                context.push('/products/${catalog.products[index].id}'),
          );
        },
      ),
      if (catalog.loadMoreError != null)
        SliverToBoxAdapter(
          child: ErrorRetryView(
            message: catalog.loadMoreError!,
            onRetry: () => ref.read(catalogProvider.notifier).loadMore(),
          ),
        )
      else if (catalog.isLoadingMore)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
        )
      else
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.profile});

  final AsyncValue<UserProfile> profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: profile.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => ErrorRetryView(
          message: error.toString(),
          onRetry: () => ref.read(profileProvider.notifier).reload(),
        ),
        data: (user) {
          final name = [
            user.firstName,
            user.lastName,
          ].whereType<String>().where((e) => e.isNotEmpty).join(' ');
          return Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: user.image != null
                    ? NetworkImage(user.image!)
                    : null,
                child: user.image == null
                    ? Text(user.username.characters.first.toUpperCase())
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? user.username : name,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (user.email != null)
                      Text(user.email!, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
