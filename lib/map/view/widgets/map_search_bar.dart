import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Search field over the map. While [active], it sits on the search results
/// instead, with a border and no shadow.
class MapSearchBar extends StatelessWidget {
  const MapSearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    this.active = false,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final text = context.text;
    return AppPanel(
      radius: AppSize.mapControl / 2,
      color: active ? palette.surface : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.mapControl),
        child: CupertinoTextField(
          key: const ValueKey('map_search_field'),
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          onChanged: onChanged,
          onSubmitted: (_) => onSubmitted(),
          placeholder: l10n.searchHint,
          placeholderStyle: text.body.copyWith(color: palette.secondary),
          style: text.body,
          cursorColor: palette.ink,
          decoration: null,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: 13,
          ),
          prefix: Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
            child: Icon(
              CupertinoIcons.search,
              size: 19,
              color: palette.secondary,
            ),
          ),
          suffix: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              if (controller.text.isEmpty) return const SizedBox(width: 8);
              return AppIconButton(
                key: const ValueKey('map_search_clear'),
                icon: CupertinoIcons.clear_circled_solid,
                label: l10n.clearSearch,
                iconSize: 18,
                color: palette.secondary,
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
