import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Legend, zoom and location buttons at the edge of the map.
class MapControls extends StatelessWidget {
  const MapControls({
    required this.legendOpen,
    required this.locating,
    required this.onToggleLegend,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onLocate,
    this.room = double.infinity,
    super.key,
  });

  final bool legendOpen;
  final bool locating;
  final VoidCallback onToggleLegend;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onLocate;

  /// Height available. When it is short the zoom buttons go first, since the
  /// map also zooms with a pinch or a double tap, and then the location one,
  /// which the closed sheet also offers.
  final double room;

  static const _size = AppSize.mapControl;
  static const _gap = AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showZoom = room >= _size * 4 + _gap * 2;
    final showLocate = room >= _size * 2 + _gap;
    if (room < _size) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppPanel(
          radius: _size / 2,
          child: SizedBox(
            width: _size,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIconButton(
                  icon: legendOpen
                      ? CupertinoIcons.layers_fill
                      : CupertinoIcons.layers,
                  label: l10n.mapLegend,
                  size: _size,
                  selected: legendOpen,
                  onPressed: onToggleLegend,
                ),
                if (showZoom) ...[
                  const AppDivider(),
                  AppIconButton(
                    icon: CupertinoIcons.plus,
                    label: l10n.zoomIn,
                    size: _size,
                    onPressed: onZoomIn,
                  ),
                  const AppDivider(),
                  AppIconButton(
                    icon: CupertinoIcons.minus,
                    label: l10n.zoomOut,
                    size: _size,
                    onPressed: onZoomOut,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (showLocate) ...[
          const SizedBox(height: _gap),
          AppPanel(
            radius: _size / 2,
            child: locating
                ? SizedBox.square(
                    dimension: _size,
                    child: CupertinoActivityIndicator(
                      color: context.palette.ink,
                    ),
                  )
                : AppIconButton(
                    icon: CupertinoIcons.location,
                    label: l10n.locateMe,
                    size: _size,
                    onPressed: onLocate,
                  ),
          ),
        ],
      ],
    );
  }
}
