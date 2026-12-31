import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/map_format.dart';
import 'package:where_to_fly/map/view/widgets/config_sheet.dart';
import 'package:where_to_fly/map/view/widgets/sheet_row.dart';
import 'package:where_to_fly/ui/ui.dart';

/// The flight the answer is for: permit, type of flight and altitude. Opens
/// the sheet that changes them.
class ConfigBar extends StatelessWidget {
  const ConfigBar({super.key});

  /// Finds the bar in integration tests.
  static const tapKey = ValueKey('map_config_bar');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<MapCubit, MapState>(
      buildWhen: (previous, current) =>
          previous.permission != current.permission ||
          previous.modality != current.modality ||
          previous.altitudeRange != current.altitudeRange,
      builder: (context, state) {
        return SheetRow(
          key: tapKey,
          icon: CupertinoIcons.slider_horizontal_3,
          title: l10n.flightOf(state),
          subtitle: l10n.flightSetup,
          onPressed: () => unawaited(showConfigSheet(context)),
        );
      },
    );
  }
}
