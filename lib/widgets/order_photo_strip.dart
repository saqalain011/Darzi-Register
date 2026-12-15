import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/generated/app_localizations.dart';
import '../ui/design/app_icons.dart';
import 'app_spacing.dart';

/// Square photo tile used by the wizard and Order Detail.
class OrderPhotoTile extends StatelessWidget {
  const OrderPhotoTile({
    super.key,
    required this.path,
    this.size = 80,
    this.onTap,
    this.onRemove,
  });

  final String path;
  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.cardRadius);
    final Widget placeholder = Container(
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        AppIcons.gallery,
        size: size * 0.3,
        color: colors.onSurfaceVariant,
      ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ClipRRect(
            borderRadius: radius,
            child: Material(
              color: colors.surfaceContainerHighest,
              child: InkWell(
                onTap: onTap,
                child: Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  cacheWidth: (size * 3).round(),
                  gaplessPlayback: true,
                  errorBuilder:
                      (BuildContext context, Object error, StackTrace? stack) =>
                          placeholder,
                ),
              ),
            ),
          ),
          if (onRemove != null)
            PositionedDirectional(
              top: 2,
              end: 2,
              child: Semantics(
                button: true,
                label: AppLocalizations.of(context).removePhoto,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onRemove,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Row of photo tiles plus an add tile, used in the wizard and Order Detail.
class OrderPhotoStrip extends StatelessWidget {
  const OrderPhotoStrip({
    super.key,
    required this.paths,
    this.size = 80,
    this.onAdd,
    this.onOpen,
    this.onRemove,
  });

  final List<String> paths;
  final double size;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onOpen;
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.rowGap,
      runSpacing: AppSpacing.rowGap,
      children: <Widget>[
        for (int index = 0; index < paths.length; index++)
          OrderPhotoTile(
            key: ValueKey<String>(paths[index]),
            path: paths[index],
            size: size,
            onTap: onOpen == null ? null : () => onOpen!(index),
            onRemove: onRemove == null ? null : () => onRemove!(index),
          ),
        if (onAdd != null) _AddPhotoTile(onTap: onAdd!, size: size),
      ],
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onTap, required this.size});

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.cardRadius);

    return Semantics(
      button: true,
      label: l10n.addPhoto,
      child: SizedBox(
        width: size,
        height: size,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Icon(
                AppIcons.plus,
                size: size * 0.32,
                color: colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet that asks for the photo source.
///
/// Returns null when the user cancels.
Future<ImageSource?> showOrderPhotoSourceSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showModalBottomSheet<ImageSource>(
    context: context,
    builder: (BuildContext context) {
      final ColorScheme colors = Theme.of(context).colorScheme;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: Icon(AppIcons.camera, color: colors.primary),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: Icon(AppIcons.gallery, color: colors.primary),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: Icon(AppIcons.close, color: colors.onSurfaceVariant),
              title: Text(l10n.cancelButton),
              onTap: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: AppSpacing.rowGap),
          ],
        ),
      );
    },
  );
}
