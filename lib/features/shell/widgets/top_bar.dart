import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/prumo_snack.dart';
import '../../menu/menu_sheet.dart';

/// Barra superior comum às telas: "Menu" à esquerda e "Ouvir junto" à direita.
class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.topBarHeight,
      child: Row(
        children: [
          PillButton(
            label: AppStrings.menu,
            icon: Icons.menu_rounded,
            onPressed: () => showMenuSheet(context),
          ),
          const Spacer(),
          PillButton(
            label: AppStrings.listenTogether,
            icon: Icons.group_rounded,
            onPressed: () =>
                showPrumoSnack(context, AppStrings.listenTogetherSoon),
          ),
        ],
      ),
    );
  }
}
