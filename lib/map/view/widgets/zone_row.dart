import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localized_labels.dart';
import 'package:where_to_fly/map/map_format.dart';
import 'package:where_to_fly/map/zone_name_display.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Round icon in the colour of a zone category, as on the map.
class ZoneBadge extends StatelessWidget {
  const ZoneBadge({required this.category, this.size = 32, super.key});

  final ZoneCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brightness = context.palette.brightness;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppTheme.zoneColor(category, brightness: brightness),
          shape: BoxShape.circle,
        ),
        child: Icon(
          AppTheme.zoneIcon(category),
          size: size * 0.5,
          color: brightness == Brightness.dark
              ? const Color(0xFF0E1116)
              : const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}

/// Whether the permit covers a zone, with a mark and in words.
class ZoneCoverage extends StatelessWidget {
  const ZoneCoverage({required this.covered, super.key});

  final bool covered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = context.palette
        .tone(covered ? AppTone.positive : AppTone.critical)
        .foreground;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(18),
          child: Icon(
            covered ? CupertinoIcons.checkmark_alt : CupertinoIcons.xmark,
            size: covered ? 14 : 12,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            covered ? l10n.coversZone : l10n.notCoversZone,
            style: context.text.footnoteStrong.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// What is known about one zone.
class ZoneFacts extends StatelessWidget {
  const ZoneFacts({required this.zone, super.key});

  final FlyZone zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (zone.details.trim().isNotEmpty)
          Text(zone.details.trim(), style: text.callout),
        if (!zone.hasVerticalLimits) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.zoneVerticalUnknown, style: text.callout),
        ],
        if (ZoneNameDisplay.isShortened(l10n, zone)) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.zoneOfficialName(zone.name), style: text.footnote),
        ],
      ],
    );
  }
}

/// Zones of the answer. The deciding one comes first, and heliports share one
/// row when there are several.
class ZoneGroup extends StatelessWidget {
  const ZoneGroup({
    required this.zones,
    required this.point,
    required this.coverageOf,
    required this.onShowOnMap,
    super.key,
  });

  final List<FlyZone> zones;
  final LatLng point;

  /// Whether the permit covers a zone. Null when it does not matter.
  final bool? Function(FlyZone zone) coverageOf;
  final ValueChanged<FlyZone> onShowOnMap;

  /// From this many on, heliports are grouped.
  static const _heliportGroup = 3;

  @override
  Widget build(BuildContext context) {
    final heliports = zones.where(ZoneNameDisplay.isHeliport).toList();
    final grouped = heliports.length >= _heliportGroup;
    var groupPlaced = false;
    final rows = <Widget>[];
    for (final (index, zone) in zones.indexed) {
      final inGroup = grouped && index > 0 && ZoneNameDisplay.isHeliport(zone);
      if (!inGroup) {
        rows.add(_row(zone));
      } else if (!groupPlaced) {
        groupPlaced = true;
        final rest = [
          for (final heliport in heliports)
            if (heliport != zones.first) heliport,
        ];
        rows.add(
          _HeliportsRow(
            heliports: rest,
            point: point,
            covered: rest.every((zone) => coverageOf(zone) ?? true),
            children: rest.map(_row).toList(),
          ),
        );
      }
    }
    return AppGroup(
      color: context.palette.background,
      dividerIndent: 60,
      children: rows,
    );
  }

  Widget _row(FlyZone zone) => _ZoneRow(
        key: ValueKey('zone_${zone.id}'),
        zone: zone,
        covered: coverageOf(zone),
        onShowOnMap: () => onShowOnMap(zone),
      );
}

class _ZoneRow extends StatelessWidget {
  const _ZoneRow({
    required this.zone,
    required this.covered,
    required this.onShowOnMap,
    super.key,
  });

  final FlyZone zone;
  final bool? covered;
  final VoidCallback onShowOnMap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ExpandingRow(
      category: zone.category,
      title: ZoneNameDisplay.label(l10n, zone),
      subtitle: l10n.extentOf(zone),
      covered: covered,
      childPadding: const EdgeInsets.fromLTRB(60, 0, AppSpacing.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZoneFacts(zone: zone),
          AppPressable(
            effect: AppPressEffect.dim,
            onPressed: onShowOnMap,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSize.minTapTarget,
              ),
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(CupertinoIcons.map, size: 16),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.showOnMap,
                      style: context.text.calloutStrong,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeliportsRow extends StatelessWidget {
  const _HeliportsRow({
    required this.heliports,
    required this.point,
    required this.covered,
    required this.children,
  });

  final List<FlyZone> heliports;
  final LatLng point;
  final bool covered;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const distance = Distance();
    final nearest = heliports
        .map((zone) => distance.as(LengthUnit.Meter, point, zone.center))
        .reduce((a, b) => a < b ? a : b);
    // One heliport can have an inner and an outer zone.
    final count = heliports
        .map((zone) => zone.id.replaceFirst('_outer', ''))
        .toSet()
        .length;
    return _ExpandingRow(
      category: heliports.first.category,
      title: l10n.heliportsCount(count),
      subtitle: '${heliports.first.category.l10nLabel(l10n)} · '
          '${l10n.heliportNearest(l10n.kilometers(nearest))}',
      covered: covered,
      childPadding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in children) ...[
            const AppDivider(indent: 60),
            child,
          ],
        ],
      ),
    );
  }
}

class _ExpandingRow extends StatefulWidget {
  const _ExpandingRow({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.covered,
    required this.childPadding,
    required this.child,
  });

  final ZoneCategory category;
  final String title;
  final String subtitle;
  final bool? covered;
  final EdgeInsets childPadding;
  final Widget child;

  @override
  State<_ExpandingRow> createState() => _ExpandingRowState();
}

class _ExpandingRowState extends State<_ExpandingRow> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final duration = AppMotion.of(context, AppMotion.standard);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPressable(
          effect: AppPressEffect.highlight,
          radius: AppRadius.sm,
          expanded: _expanded,
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZoneBadge(category: widget.category),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: text.headline),
                      const SizedBox(height: 1),
                      Text(widget.subtitle, style: text.footnote),
                      if (widget.covered case final covered?) ...[
                        const SizedBox(height: 3),
                        ZoneCoverage(covered: covered),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: duration,
                  child: Icon(
                    CupertinoIcons.chevron_down,
                    size: 15,
                    color: context.palette.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Padding(padding: widget.childPadding, child: widget.child)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
