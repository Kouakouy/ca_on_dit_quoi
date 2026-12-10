import 'package:flutter/material.dart';

import '../network/api.dart';
import 'components.dart';

class FeedPage<T> {
  const FeedPage(this.entries, this.hasMore);

  factory FeedPage.fromJson(Json json, T Function(Json) decode) => FeedPage([
    for (final row in json['entries'] as List<dynamic>) decode(row as Json),
  ], json['hasMore'] as bool);

  final List<T> entries;
  final bool hasMore;
}

class PagedFeed<T> extends StatefulWidget {
  const PagedFeed({
    super.key,
    required this.load,
    required this.tile,
    required this.empty,
  });

  final Future<FeedPage<T>> Function(int) load;
  final Widget Function(T) tile;
  final String empty;

  @override
  State<PagedFeed<T>> createState() => _PagedFeedState<T>();
}

class _PagedFeedState<T> extends State<PagedFeed<T>> {
  final _entries = <T>[];
  int _page = 0;
  bool _hasMore = false;
  bool _busy = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _request(1);
  }

  Future<void> _request(int page) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await widget.load(page);
      if (!mounted) return;
      setState(() {
        if (page == 1) _entries.clear();
        _entries.addAll(result.entries);
        _page = page;
        _hasMore = result.hasMore;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _retry() {
    if (!_busy) _request(_page + 1);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final entry in _entries) ...[
        widget.tile(entry),
        const SizedBox(height: 8),
      ],
      if (_busy)
        const LoadingBlock()
      else if (_error case final error?)
        StatusCard.error(error, _retry)
      else if (_entries.isEmpty)
        StatusCard(message: widget.empty)
      else if (_hasMore)
        OutlinedButton(
          onPressed: _retry,
          child: const Text('Afficher la suite'),
        ),
    ],
  );
}
