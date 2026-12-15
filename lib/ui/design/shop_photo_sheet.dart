import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/generated/app_localizations.dart';
import 'app_icons.dart';
import 'design_tokens.dart';
import 'grouped_card.dart';
import 'settings_row.dart';

/// Bottom sheet used by the Settings hero and the Shop profile hero.
Future<void> showShopPhotoSheet({
  required BuildContext context,
  required bool hasPhoto,
  required ValueChanged<ImageSource> onPick,
  required VoidCallback onRemove,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  await showModalBottomSheet<void>(
    context: context,
    builder: (BuildContext context) {
      final ColorScheme colors = Theme.of(context).colorScheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignTokens.space1,
                ),
                child: Text(
                  l10n.shopPhotoTitle,
                  style: DesignTokens.sectionLabel(colors.onSurfaceVariant),
                ),
              ),
              GroupedCard(
                children: <Widget>[
                  SettingsRow(
                    icon: AppIcons.camera,
                    title: l10n.takePhoto,
                    trailing: const SizedBox.shrink(),
                    showChevron: false,
                    onTap: () {
                      Navigator.of(context).pop();
                      onPick(ImageSource.camera);
                    },
                  ),
                  SettingsRow(
                    icon: AppIcons.gallery,
                    title: l10n.chooseFromGallery,
                    trailing: const SizedBox.shrink(),
                    showChevron: false,
                    onTap: () {
                      Navigator.of(context).pop();
                      onPick(ImageSource.gallery);
                    },
                  ),
                  if (hasPhoto)
                    SettingsRow(
                      icon: AppIcons.delete,
                      title: l10n.removePhoto,
                      danger: true,
                      trailing: const SizedBox.shrink(),
                      showChevron: false,
                      onTap: () {
                        Navigator.of(context).pop();
                        onRemove();
                      },
                    ),
                  SettingsRow(
                    icon: AppIcons.close,
                    title: l10n.cancelButton,
                    trailing: const SizedBox.shrink(),
                    showChevron: false,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
