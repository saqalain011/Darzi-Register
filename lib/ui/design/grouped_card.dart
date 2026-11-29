import 'package:flutter/material.dart';

import '../../widgets/app_card.dart';
import 'design_tokens.dart';

/// One soft card holding rows separated by thin, inset hairline dividers.
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final Color dividerColor = DesignTokens.hairline(context);

    return AppCard(
      padding: EdgeInsets.zero,
      verticalMargin: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int index = 0; index < children.length; index++) ...<Widget>[
            if (index > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: DesignTokens.dividerInset,
                endIndent: DesignTokens.space2,
                color: dividerColor,
              ),
            children[index],
          ],
        ],
      ),
    );
  }
}
