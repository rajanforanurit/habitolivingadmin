import 'package:material_ui/material_ui.dart';

import 'package:habitoliving_shared/models/json.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import 'package:habitoliving_shared/ui/widgets/states.dart';

class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.fetch,
    required this.itemBuilder,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage,
    this.emptyIcon,
    this.separator = true,
    this.header,
    this.padding = EdgeInsets.zero,
    this.autoLoadMore = true,
  });

  final Future<PageResult<T>> Function(int page) fetch;

  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String emptyTitle;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final bool separator;

  final Widget? header;

  final EdgeInsets padding;

  final bool autoLoadMore;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  final List<T> _items = [];
  final _scroll = ScrollController();

  int _page = 1;
  bool _hasMore = false;
  bool _loading = false;
  bool _firstLoad = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _reload();
    if (widget.autoLoadMore) {
      _scroll.addListener(_maybeLoadMore);
    }
  }

  @override
  void didUpdateWidget(PagedList<T> old) {
    super.didUpdateWidget(old);
    if (!identical(old.fetch, widget.fetch)) {
      _reload();
    }
  }

  @override
  void dispose() {
    _scroll.removeListener(_maybeLoadMore);
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 320) {
      loadMore();
    }
  }

  Future<void> _reload() async {
    await _fetch(page: 1, reset: true);
  }

  Future<void> refresh() => _reload();

  Future<void> loadMore() async {
    if (_loading || !_hasMore) return;
    await _fetch(page: _page);
  }

  Future<void> _fetch({required int page, bool reset = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.fetch(page);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(result.items);
        _page = result.page + 1;
        _hasMore = result.hasMore;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _firstLoad = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_firstLoad && _loading) return LoadingList();
    if (_error != null && _items.isEmpty) {
      return ErrorState(message: '$_error', onRetry: _reload);
    }
    if (_items.isEmpty && !_loading) {
      return EmptyState(
        title: widget.emptyTitle,
        message: widget.emptyMessage,
        icon: widget.emptyIcon,
      );
    }

    final rows = <Widget>[
      if (widget.header != null) widget.header!,
      for (var i = 0; i < _items.length; i++)
        widget.separator
            ? Column(
                key: ValueKey(_items[i]),
                children: [
                  if (i > 0) const Hairline(indent: Tokens.space4),
                  widget.itemBuilder(context, _items[i], i),
                ],
              )
            : widget.itemBuilder(context, _items[i], i),
    ];

    final content = widget.separator
        ? Container(
            decoration: BoxDecoration(
              color: Tokens.surface,
              borderRadius: BorderRadius.circular(Tokens.radiusMd),
              border: Border.all(color: Tokens.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );

    return RefreshIndicator(
      onRefresh: _reload,
      color: Tokens.accent,
      child: ListView(
        controller: _scroll,
        padding: widget.padding,
        physics: AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        children: [
          content,
          if (_loading && _items.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: Tokens.space4),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Tokens.accent,
                  ),
                ),
              ),
            ),
          if (_error != null && _items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Tokens.space3),
              child: Center(
                child: Text(
                  'Could not load more',
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeSm,
                    color: Tokens.inkFaint,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PagedListScreen<T> extends StatefulWidget {
  const PagedListScreen({
    super.key,
    required this.title,
    required this.fetch,
    required this.itemBuilder,
    this.subtitle,
    this.emptyTitle,
    this.emptyMessage,
    this.emptyIcon,
    this.actions = const [],
    this.floatingAction,
    this.showBack = true,
    this.separator = true,
    this.refreshKey,
  });

  final String title;
  final String? subtitle;
  final Future<PageResult<T>> Function(int page) fetch;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String? emptyTitle;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final List<Widget> actions;
  final Widget? floatingAction;
  final bool showBack;

  final bool separator;

  final Object? refreshKey;

  @override
  State<PagedListScreen<T>> createState() => _PagedListScreenState<T>();
}

class _PagedListScreenState<T> extends State<PagedListScreen<T>> {
  Key get _key => ValueKey<Object?>(widget.refreshKey);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.background,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Tokens.gutter,
                Tokens.space4 + MediaQuery.of(context).padding.top,
                Tokens.gutter,
                Tokens.space6,
              ),
              child: _Header(
                title: widget.title,
                subtitle: widget.subtitle,
                showBack: widget.showBack,
                actions: widget.actions,
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.only(
              left: Tokens.gutter,
              right: Tokens.gutter,
              bottom:
                  (widget.floatingAction != null
                      ? Tokens.space9
                      : Tokens.space6) +
                  MediaQuery.of(context).padding.bottom,
            ),
            sliver: SliverToBoxAdapter(
              child: PagedList<T>(
                key: _key,
                fetch: widget.fetch,
                itemBuilder: widget.itemBuilder,
                emptyTitle: widget.emptyTitle ?? 'Nothing here yet',
                emptyMessage: widget.emptyMessage,
                emptyIcon: widget.emptyIcon,
                separator: widget.separator,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: widget.floatingAction,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.showBack,
    required this.actions,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.of(context).canPop();
    return Row(
      children: [
        if (canPop) ...[
          _Back(onPressed: () => Navigator.of(context).maybePop()),
          const SizedBox(width: Tokens.space4),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: Tokens.fontFamily,
                  fontSize: Tokens.type2Xl,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  color: Tokens.ink,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: Tokens.space1),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeSm,
                    height: 1.4,
                    color: Tokens.inkFaint,
                  ),
                ),
              ],
            ],
          ),
        ),
        ...actions,
      ],
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Tokens.surfaceAlt,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: const SizedBox(
          width: 36,
          height: 36,
          child: Center(child: AppIcon(Icons2.back, size: IconSize.row)),
        ),
      ),
    );
  }
}
