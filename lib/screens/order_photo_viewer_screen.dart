import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../ui/design/app_icons.dart';

/// Full-screen black photo viewer with swipe, pinch zoom and delete.
///
/// [onDelete] receives the index in the original [paths] list and returns true
/// when the photo was removed.
class OrderPhotoViewerScreen extends StatefulWidget {
  const OrderPhotoViewerScreen({
    super.key,
    required this.paths,
    this.initialIndex = 0,
    this.onDelete,
  });

  final List<String> paths;
  final int initialIndex;
  final Future<bool> Function(int index)? onDelete;

  @override
  State<OrderPhotoViewerScreen> createState() => _OrderPhotoViewerScreenState();
}

class _OrderPhotoViewerScreenState extends State<OrderPhotoViewerScreen> {
  late final PageController _pageController;
  late List<int> _order;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _order = List<int>.generate(widget.paths.length, (int i) => i);
    _index = widget.initialIndex.clamp(0, widget.paths.length - 1);
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.deletePhotoTitle),
        content: Text(l10n.deletePhotoMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final int originalIndex = _order[_index];
    final Future<bool> Function(int index)? onDelete = widget.onDelete;
    if (onDelete == null) return;
    final bool removed = await onDelete(originalIndex);
    if (!removed || !mounted) return;

    setState(() {
      _order.removeAt(_index);
      if (_order.isEmpty) return;
      if (_index >= _order.length) _index = _order.length - 1;
    });
    if (_order.isEmpty) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    _pageController.jumpToPage(_index);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_order.isEmpty) {
      return const Scaffold(backgroundColor: Colors.black);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: <Widget>[
          PageView.builder(
            controller: _pageController,
            itemCount: _order.length,
            onPageChanged: (int index) => setState(() => _index = index),
            itemBuilder: (BuildContext context, int index) {
              final String path = widget.paths[_order[index]];
              return InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                clipBehavior: Clip.none,
                child: Center(
                  child: Image.file(
                    File(path),
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stack,
                        ) => const Icon(
                          AppIcons.gallery,
                          color: Colors.white54,
                          size: 64,
                        ),
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: l10n.closeButton,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      AppIcons.close,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${_index + 1}/${_order.length}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (widget.onDelete != null)
                    IconButton(
                      tooltip: l10n.deleteButton,
                      onPressed: _confirmDelete,
                      icon: const Icon(
                        AppIcons.delete,
                        color: Colors.white,
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
