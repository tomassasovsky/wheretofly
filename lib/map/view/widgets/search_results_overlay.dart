import 'package:geocoding_repository/geocoding_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Places found by the search, in place of the map.
class SearchResultsOverlay extends StatelessWidget {
  const SearchResultsOverlay({
    required this.searching,
    required this.results,
    required this.error,
    required this.onResultSelected,
    this.onRetry,
    this.onUseLocation,
    super.key,
  });

  final bool searching;
  final List<GeocodeResult> results;
  final GeocodingFailure? error;
  final ValueChanged<GeocodeResult> onResultSelected;
  final VoidCallback? onRetry;

  /// Offered before anything is searched.
  final VoidCallback? onUseLocation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (results.isEmpty) {
      if (searching) return AppLoadingView(label: l10n.searching);
      switch (error) {
        case GeocodingFailure.noResults:
          return AppStateView(
            icon: CupertinoIcons.search,
            title: l10n.searchNoResults,
            message: l10n.searchNoResultsBody,
          );
        case _?:
          return AppStateView(
            icon: CupertinoIcons.wifi_slash,
            title: l10n.searchFailedTitle,
            message: l10n.searchFailedBody,
            actionLabel: onRetry == null ? null : l10n.retry,
            onAction: onRetry,
          );
        case null:
          break;
      }
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.paddingOf(context).bottom +
            MediaQuery.viewInsetsOf(context).bottom +
            AppSpacing.md,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (results.isNotEmpty)
          AppGroup(
            dividerIndent: 48,
            children: [
              for (final result in results)
                _ResultRow(
                  result: result,
                  onPressed: () => onResultSelected(result),
                ),
            ],
          )
        else if (onUseLocation != null)
          AppGroup(
            children: [
              AppRow(
                leading: const Icon(CupertinoIcons.location_fill, size: 19),
                title: l10n.checkMyLocation,
                onPressed: onUseLocation,
              ),
            ],
          ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.result, required this.onPressed});

  final GeocodeResult result;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final comma = result.label.indexOf(',');
    final name =
        comma < 0 ? result.label : result.label.substring(0, comma).trim();
    final rest = comma < 0 ? '' : result.label.substring(comma + 1).trim();
    return AppRow(
      leading: Icon(
        CupertinoIcons.placemark,
        size: 19,
        color: context.palette.secondary,
      ),
      title: name,
      subtitle: rest.isEmpty ? null : rest,
      onPressed: onPressed,
    );
  }
}
