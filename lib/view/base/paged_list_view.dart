import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';

/// List that asks for the next page when its end comes into view.
class PagedListView extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback onLoadMore;

  const PagedListView({
    Key? key,
    required this.itemCount,
    required this.itemBuilder,
    required this.hasMore,
    required this.loadingMore,
    required this.onLoadMore,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: Dimensions.space12),
      itemCount: itemCount + (hasMore ? 1 : 0),
      itemBuilder: (context, index) => index < itemCount
          ? itemBuilder(context, index)
          : _LoadMoreFooter(
              // A new page gives a new footer, so each page is asked for once.
              key: ValueKey(itemCount),
              loading: loadingMore,
              onLoadMore: onLoadMore,
            ),
    );
  }
}

class _LoadMoreFooter extends StatefulWidget {
  final bool loading;
  final VoidCallback onLoadMore;

  const _LoadMoreFooter({
    Key? key,
    required this.loading,
    required this.onLoadMore,
  }) : super(key: key);

  @override
  State<_LoadMoreFooter> createState() => _LoadMoreFooterState();
}

class _LoadMoreFooterState extends State<_LoadMoreFooter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onLoadMore();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Center(
        child: widget.loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            // Shown when a page could not be loaded.
            : TextButton(
                onPressed: widget.onLoadMore,
                child: const Text('Load more'),
              ),
      ),
    );
  }
}
