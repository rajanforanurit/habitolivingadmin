import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../services/errors.dart';

import 'package:http/http.dart' as http;

import '../../services/api_client.dart';
import '../icons.dart';
import '../tokens.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
    this.compact = false,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: AppIcon(
                icon ?? Icons2.empty,
                size: 18,
                color: Tokens.inkFaint,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Tokens.ink,
                    ),
                  ),
                  if (message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        message!,
                        style: TextStyle(
                          fontFamily: Tokens.fontFamily,
                          fontSize: 13,
                          height: 1.4,
                          color: Tokens.inkMuted,
                        ),
                      ),
                    ),
                  if (actionLabel != null && onAction != null)
                    TextButton(onPressed: onAction, child: Text(actionLabel!)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.symmetric(
          horizontal: Tokens.gutter,
          vertical: Tokens.space8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Tokens.surfaceAlt,
                borderRadius: BorderRadius.circular(Tokens.radiusMd),
              ),
              child: AppIcon(icon ?? Icons2.empty, size: 22),
            ),
            SizedBox(height: Tokens.space4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeMd,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: Tokens.ink,
              ),
            ),
            if (message != null) ...[
              SizedBox(height: Tokens.space2),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: Tokens.fontFamily,
                  fontSize: Tokens.typeSm,
                  height: 1.5,
                  color: Tokens.inkMuted,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: Tokens.space5),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.compact = false,
    this.title,
  });

  final Object message;
  final VoidCallback? onRetry;
  final bool compact;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final error = message;
    final apiError = error is ApiException ? error : null;
    final (heading, description, canRetry) = switch (apiError?.code) {
      'PERMISSION_DENIED' || 'FORBIDDEN_ROLE' => (
        'Access restricted',
        'Your role does not have access to this section.',
        false,
      ),
      'FEATURE_DISABLED' => ('Feature turned off', '$error', false),
      'ROUTE_NOT_FOUND' => ('Requires a backend update', '$error', false),
      'SOCIETY_CONTEXT_REQUIRED' => ('Select a society', '$error', false),
      _ when apiError?.statusCode == 401 => (
        'Sign in again',
        'Your session has ended. Sign in to continue.',
        false,
      ),
      _ when error is TimeoutException || error is http.ClientException => (
        'Connection problem',
        'Check your internet connection and try again.',
        true,
      ),
      _ => ('Could not load', friendlyError(error), true),
    };
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Tokens.gutter,
          vertical: Tokens.space8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Tokens.dangerTint,
                borderRadius: BorderRadius.circular(Tokens.radiusMd),
              ),
              child: AppIcon(Icons2.error, size: 22, color: Tokens.danger),
            ),
            SizedBox(height: Tokens.space4),
            Text(
              title ?? heading,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeMd,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: Tokens.ink,
              ),
            ),
            SizedBox(height: Tokens.space2),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeSm,
                height: 1.5,
                color: Tokens.inkMuted,
              ),
            ),
            if (canRetry && onRetry != null) ...[
              const SizedBox(height: Tokens.space5),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LoadingList extends StatefulWidget {
  const LoadingList({
    super.key,
    this.rows = 5,
    this.itemHeight = Tokens.rowHeight,
  });

  final int rows;
  final double itemHeight;

  @override
  State<LoadingList> createState() => _LoadingListState();
}

class _LoadingListState extends State<LoadingList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = 0.45 + (_controller.value * 0.35);
        return SingleChildScrollView(
          primary: false,
          child: Column(
            children: [
              for (var i = 0; i < widget.rows; i++)
                SizedBox(
                  height: widget.itemHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Tokens.space4,
                      vertical: Tokens.space3,
                    ),
                    child: Row(
                      children: [
                        _bar(36, 36, t, radius: Tokens.radiusSm),
                        const SizedBox(width: Tokens.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _bar(double.infinity, 10, t),
                              const SizedBox(height: Tokens.space2),
                              _bar(120, 8, t),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _bar(
    double width,
    double height,
    double opacity, {
    double radius = 4,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Tokens.ink.withValues(alpha: 0.06 * opacity * 2),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          if (label != null) ...[
            SizedBox(height: Tokens.space3),
            Text(
              label!,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeSm,
                color: Tokens.inkFaint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
