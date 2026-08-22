import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'catalog_notifier.dart';

class CatalogSearchBar extends ConsumerStatefulWidget {
  const CatalogSearchBar({super.key});

  @override
  ConsumerState<CatalogSearchBar> createState() => _CatalogSearchBarState();
}

class _CatalogSearchBarState extends ConsumerState<CatalogSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Cari produk',
          prefixIcon: const Icon(Icons.search),
          border: const OutlineInputBorder(),
          isDense: true,
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus',
                  onPressed: () {
                    _controller.clear();
                    setState(() {});
                    ref.read(catalogProvider.notifier).submitQuery('');
                  },
                  icon: const Icon(Icons.close),
                ),
        ),
        onChanged: (value) {
          setState(() {});
          ref.read(catalogProvider.notifier).onQueryChanged(value);
        },
        onSubmitted: (value) {
          ref.read(catalogProvider.notifier).submitQuery(value);
        },
      ),
    );
  }
}
