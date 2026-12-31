import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/wind_colorscale.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Colours of the wind layer with their speeds.
class WindSpeedLegend extends StatelessWidget {
  const WindSpeedLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = context.text.caption.tabular;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.mapWindLegendTitle, style: context.text.footnoteStrong),
        const SizedBox(height: 6),
        Container(
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: LinearGradient(
              colors: WindColorscale.legendColors,
              stops: WindColorscale.legendStops,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final tick in WindColorscale.legendTicks)
                Expanded(child: Text('$tick', style: style)),
            ],
          ),
        ),
        Text(l10n.windLegendMax(WindColorscale.legendMax), style: style),
      ],
    );
  }
}
