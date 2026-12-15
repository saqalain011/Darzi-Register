import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../theme.dart';
import 'app_icons.dart';
import 'design_tokens.dart';

/// Shop hero with a 2:1 photo, bottom scrim and a camera button.
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    super.key,
    this.photo,
    required this.title,
    required this.subtitle,
    this.onEditPhoto,
    this.onTap,
    this.busy = false,
  });

  final ImageProvider? photo;
  final String title;
  final String subtitle;
  final VoidCallback? onEditPhoto;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool hasPhoto = photo != null;
    final Color foreground = hasPhoto ? AppTheme.white : colors.onSurface;
    final Color subtitleColor = hasPhoto
        ? AppTheme.white.withValues(alpha: 0.85)
        : colors.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        child: AspectRatio(
          aspectRatio: 2,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: DesignTokens.heroMinHeight,
            ),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (hasPhoto)
                      Skeleton.leaf(
                        child: Image(
                          image: photo!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      )
                    else
                      Skeleton.leaf(
                        child: Container(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppTheme.heroPlaceholderDark
                              : AppTheme.heroPlaceholder,
                          child: Center(
                            child: Icon(
                              AppIcons.shop,
                              size: 72,
                              color: colors.primary.withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                      ),
                    if (hasPhoto)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: constraints.maxHeight * 0.6,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.55),
                              ],
                            ),
                          ),
                        ),
                      ),
                    Positioned.directional(
                      textDirection: Directionality.of(context),
                      start: DesignTokens.space2,
                      end: DesignTokens.space2,
                      bottom: DesignTokens.space2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DesignTokens.heroName(foreground),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DesignTokens.heroSubtitle(subtitleColor),
                          ),
                        ],
                      ),
                    ),
                    Positioned.directional(
                      textDirection: Directionality.of(context),
                      end: DesignTokens.space2,
                      top: DesignTokens.space2,
                      child: Material(
                        color: AppTheme.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onEditPhoto,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              AppIcons.camera,
                              size: DesignTokens.cameraSize,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (busy)
                      Container(
                        color: Colors.black.withValues(alpha: 0.25),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: colors.primary,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
