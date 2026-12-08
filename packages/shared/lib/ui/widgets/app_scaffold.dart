import 'package:material_ui/material_ui.dart';

import '../../state/async_view.dart';
import '../icons.dart';
import '../spacing.dart';
import '../tokens.dart';
import 'primitives.dart';
import 'states.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.floatingAction,
    this.onRefresh,
    this.padding = kScreenPadding,
    this.showBack = true,
    this.fillBody = false,
    this.header,
    this.bottom,
  });

  final String title;
  final Widget body;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final Widget? floatingAction;
  final Future<void> Function()? onRefresh;
  final EdgeInsets padding;

  final bool showBack;

  final bool fillBody;

  final Widget? header;

  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.of(context).canPop();
    final media = MediaQuery.of(context);
    final headerPadding = EdgeInsets.fromLTRB(
      padding.left,
      padding.top + media.padding.top,
      padding.right,
      Tokens.space4,
    );
    final headerBlock = Padding(
      padding: headerPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (canPop) ...[
                _IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: Tokens.space4),
              ] else if (leading != null) ...[
                leading!,
                const SizedBox(width: Tokens.space3),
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
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.8,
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
              if (actions.isNotEmpty) ...[
                const SizedBox(width: Tokens.space3),
                ...actions,
              ],
            ],
          ),
          if (header != null) ...[
            const SizedBox(height: Tokens.space4),
            header!,
          ],
        ],
      ),
    );

    final Widget safeBody = _BodyLayout(
      fill: fillBody || _needsBoundedHeight(body),
      padding: EdgeInsets.fromLTRB(
        padding.left,
        0,
        padding.right,
        (floatingAction != null ? Tokens.space9 : kScreenBottomPadding) +
            media.padding.bottom,
      ),
      child: body,
    );

    final content = onRefresh == null
        ? safeBody
        : RefreshIndicator(
            onRefresh: onRefresh!,
            color: Tokens.accent,
            child: safeBody,
          );

    return Scaffold(
      backgroundColor: Tokens.background,
      body: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight / 2),
              child: SingleChildScrollView(primary: false, child: headerBlock),
            ),
            Expanded(child: content),
          ],
        ),
      ),
      floatingActionButton: floatingAction,
      bottomNavigationBar: bottom,
    );
  }
}

class AppListScaffold<T> extends StatelessWidget {
  const AppListScaffold({
    super.key,
    required this.title,
    required this.view,
    required this.itemBuilder,
    this.subtitle,
    this.actions = const [],
    this.floatingAction,
    this.onRefresh,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage,
    this.emptyAction,
    this.onEmptyAction,
    this.onLoadMore,
    this.padding = kScreenPadding,
    this.separator = true,
    this.header,
  });

  final String title;
  final String? subtitle;
  final AsyncView<List<T>> view;
  final Widget Function(BuildContext, T) itemBuilder;
  final List<Widget> actions;
  final Widget? floatingAction;
  final Future<void> Function()? onRefresh;
  final String emptyTitle;
  final String? emptyMessage;
  final String? emptyAction;
  final VoidCallback? onEmptyAction;
  final Future<void> Function()? onLoadMore;
  final EdgeInsets padding;
  final bool separator;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: view,
      builder: (context, _) {
        return AppScaffold(
          title: title,
          subtitle: subtitle,
          actions: actions,
          header: header,
          floatingAction: floatingAction,
          padding: padding,
          onRefresh: onRefresh,
          body: _body(context),
        );
      },
    );
  }

  Widget _body(BuildContext context) {
    if (view.isLoading) return const LoadingList();
    if (view.hasError) {
      return ErrorState(message: view.error ?? '', onRetry: view.refresh);
    }
    final items = view.data;
    if (items.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        message: emptyMessage,
        actionLabel: emptyAction,
        onAction: onEmptyAction,
      );
    }

    if (!separator) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final item in items) itemBuilder(context, item)],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(Tokens.radiusMd),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Hairline(indent: Tokens.space4),
            itemBuilder(context, items[i]),
          ],
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    this.icon = Icons2.back,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(48),
        padding: EdgeInsets.zero,
      ),
      icon: DecoratedBox(
        decoration: BoxDecoration(
          color: Tokens.surface,
          shape: BoxShape.circle,
          boxShadow: Tokens.paperShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: AppIcon(
            icon,
            size: 18,
            color: onPressed == null ? Tokens.inkFaint : Tokens.ink,
          ),
        ),
      ),
    );
  }
}

class HeaderAction extends StatelessWidget {
  const HeaderAction({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: Tokens.space2),
      child: _IconButton(icon: icon, tooltip: tooltip, onPressed: onPressed),
    );
  }
}

class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.onChanged,
    this.hint = 'Search',
    this.controller,
    this.autofocus = false,
    this.focusNode,
  });

  final ValueChanged<String> onChanged;
  final String? hint;
  final TextEditingController? controller;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_sync);
  }

  void _sync() {
    final has = _controller.text.isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  @override
  void dispose() {
    _controller.removeListener(_sync);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: Tokens.controlHeight),
      padding: EdgeInsets.symmetric(horizontal: Tokens.space3),
      decoration: BoxDecoration(
        color: Tokens.surface,
        boxShadow: Tokens.paperShadow,
        borderRadius: BorderRadius.circular(Tokens.radiusFull),
      ),
      child: Row(
        children: [
          AppIcon(Icons2.search, size: IconSize.row),
          SizedBox(width: Tokens.space2),
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: widget.autofocus,
              focusNode: widget.focusNode,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              onChanged: widget.onChanged,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeBase,
                color: Tokens.ink,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                border: InputBorder.none,
                hintText: widget.hint ?? 'Search',
                hintStyle: TextStyle(
                  fontFamily: Tokens.fontFamily,
                  fontSize: Tokens.typeBase,
                  color: Tokens.inkFaint,
                ),
              ),
            ),
          ),
          if (_hasText)
            IconButton(
              tooltip: 'Clear search',
              onPressed: () {
                _controller.clear();
                widget.onChanged('');
                widget.focusNode?.requestFocus();
              },
              icon: const AppIcon(Icons2.close, size: IconSize.inline),
            ),
        ],
      ),
    );
  }
}

class _BodyLayout extends StatelessWidget {
  const _BodyLayout({
    required this.fill,
    required this.padding,
    required this.child,
  });

  final bool fill;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (child is ScrollView) return child;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (fill) {
          return Padding(
            padding: EdgeInsets.only(left: padding.left, right: padding.right),
            child: SizedBox(height: constraints.maxHeight, child: child),
          );
        }
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        );
      },
    );
  }
}

bool _needsBoundedHeight(Widget widget) {
  Widget current = widget;

  for (var depth = 0; depth < 24; depth++) {
    if (current is ScrollView ||
        current is Scrollable ||
        current is PageView ||
        current is TabBarView ||
        current is IndexedStack ||
        current is ListBody) {
      return true;
    }

    if (current is FutureBuilder ||
        current is StreamBuilder ||
        current is AnimatedBuilder ||
        current is ValueListenableBuilder) {
      return true;
    }

    if (current is Flex) {
      final children = current.children;
      final hasFlex = children.any(
        (child) =>
            child is Expanded ||
            child is Spacer ||
            (child is Flexible && child.flex > 0),
      );
      return hasFlex || children.any(_isViewport);
    }

    final next = _transparentChild(current);
    if (next == null) return false;
    current = next;
  }
  return false;
}

Widget? _transparentChild(Widget widget) {
  if (widget is SingleChildRenderObjectWidget) {
    return widget.child;
  }
  if (widget is ProxyWidget) return widget.child;
  if (widget is Form) return widget.child;
  if (widget is RefreshIndicator) return widget.child;
  if (widget is Scrollbar) return widget.child;
  if (widget is Hero) return widget.child;
  if (widget is Container) return widget.child;
  return null;
}

bool _isViewport(Widget widget) {
  Widget current = widget;
  for (var depth = 0; depth < 12; depth++) {
    if (current is ScrollView ||
        current is Scrollable ||
        current is PageView ||
        current is TabBarView ||
        current is IndexedStack ||
        current is ListBody ||
        current is CustomScrollView) {
      return true;
    }
    final next = _transparentChild(current);
    if (next == null) return false;
    current = next;
  }
  return false;
}
