import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:where_to_fly/theme/app_haptics.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Slider with two handles, for a band between 0 and [max].
///
/// Each handle can be dragged, moved with the arrow keys, and adjusted by a
/// screen reader.
class AppRangeSlider extends StatefulWidget {
  const AppRangeSlider({
    required this.start,
    required this.end,
    required this.max,
    required this.onChanged,
    required this.startLabel,
    required this.endLabel,
    required this.formatValue,
    this.step = 1,
    this.adjustStep = 5,
    super.key,
  });

  final double start;
  final double end;
  final double max;
  final void Function(double start, double end) onChanged;

  /// Screen reader names of the handles.
  final String startLabel;
  final String endLabel;
  final String Function(double value) formatValue;

  /// Values snap to multiples of this while dragging.
  final double step;

  /// Change per screen reader gesture or key press.
  final double adjustStep;

  @override
  State<AppRangeSlider> createState() => _AppRangeSliderState();
}

enum _Handle { start, end }

class _AppRangeSliderState extends State<AppRangeSlider> {
  static const _handleSize = 28.0;
  static const _target = AppSize.minTapTarget;

  _Handle? _dragged;

  double _snap(double value) =>
      ((value / widget.step).round() * widget.step).clamp(0, widget.max);

  void _set(_Handle handle, double raw) {
    // The far end stays reachable when it is not a multiple of the step.
    final value = raw >= widget.max ? widget.max : _snap(raw);
    final start =
        handle == _Handle.start ? math.min(value, widget.end) : widget.start;
    final end =
        handle == _Handle.end ? math.max(value, widget.start) : widget.end;
    if (start == widget.start && end == widget.end) return;
    AppHaptics.selection();
    widget.onChanged(start, end);
  }

  double _valueAt(double dx, double width) =>
      (dx - _target / 2) / (width - _target) * widget.max;

  double _left(double value, double width) =>
      widget.max == 0 ? 0 : value / widget.max * (width - _target);

  _Handle _nearest(double value) {
    if (widget.start == widget.end) {
      return value < widget.start ? _Handle.start : _Handle.end;
    }
    return (value - widget.start).abs() < (value - widget.end).abs()
        ? _Handle.start
        : _Handle.end;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (details) {
            final value = _valueAt(details.localPosition.dx, width);
            _set(_nearest(value), value);
          },
          onHorizontalDragStart: (details) => setState(
            () =>
                _dragged = _nearest(_valueAt(details.localPosition.dx, width)),
          ),
          onHorizontalDragUpdate: (details) {
            final handle = _dragged;
            if (handle == null) return;
            _set(handle, _valueAt(details.localPosition.dx, width));
          },
          onHorizontalDragEnd: (_) => setState(() => _dragged = null),
          onHorizontalDragCancel: () => setState(() => _dragged = null),
          child: SizedBox(
            height: 52,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned(
                  left: _target / 2,
                  right: _target / 2,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: palette.controlBorder.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Positioned(
                  left: _left(widget.start, width) + _target / 2,
                  width: _left(widget.end, width) - _left(widget.start, width),
                  child: Container(height: 6, color: palette.ink),
                ),
                _handle(
                  _Handle.start,
                  value: widget.start,
                  label: widget.startLabel,
                  left: _left(widget.start, width),
                ),
                _handle(
                  _Handle.end,
                  value: widget.end,
                  label: widget.endLabel,
                  left: _left(widget.end, width),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _handle(
    _Handle handle, {
    required double value,
    required String label,
    required double left,
  }) {
    final min = handle == _Handle.start ? 0.0 : widget.start;
    final max = handle == _Handle.start ? widget.end : widget.max;
    final up = math.min(value + widget.adjustStep, max);
    final down = math.max(value - widget.adjustStep, min);
    return Positioned(
      left: left,
      child: Semantics(
        container: true,
        slider: true,
        label: label,
        value: widget.formatValue(value),
        increasedValue: widget.formatValue(up),
        decreasedValue: widget.formatValue(down),
        onIncrease: up == value ? null : () => _set(handle, up),
        onDecrease: down == value ? null : () => _set(handle, down),
        child: _HandleKnob(
          size: _handleSize,
          active: _dragged == handle,
          onKeyAdjust: (direction) =>
              _set(handle, value + direction * widget.adjustStep),
        ),
      ),
    );
  }
}

class _AdjustIntent extends Intent {
  const _AdjustIntent(this.direction);

  final int direction;
}

class _HandleKnob extends StatefulWidget {
  const _HandleKnob({
    required this.size,
    required this.active,
    required this.onKeyAdjust,
  });

  final double size;
  final bool active;
  final ValueChanged<int> onKeyAdjust;

  @override
  State<_HandleKnob> createState() => _HandleKnobState();
}

class _HandleKnobState extends State<_HandleKnob> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FocusableActionDetector(
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowRight): _AdjustIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _AdjustIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _AdjustIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _AdjustIntent(-1),
      },
      actions: {
        _AdjustIntent: CallbackAction<_AdjustIntent>(
          onInvoke: (intent) => widget.onKeyAdjust(intent.direction),
        ),
      },
      child: SizedBox.square(
        dimension: AppSize.minTapTarget,
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.quick),
            width: widget.active ? widget.size + 4 : widget.size,
            height: widget.active ? widget.size + 4 : widget.size,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              shape: BoxShape.circle,
              border: Border.all(
                color: palette.isDark
                    ? palette.controlBorder
                    : const Color(0xFF0E1116),
                width: _focused ? 4 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
