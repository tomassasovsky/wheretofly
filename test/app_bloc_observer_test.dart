import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/bootstrap.dart';

class _State {
  static int written = 0;

  @override
  String toString() {
    written++;
    return 'state';
  }
}

class _TestCubit extends Cubit<_State> {
  _TestCubit() : super(_State());
}

void main() {
  group(AppBlocObserver, () {
    test('does not write the states, which can hold every zone', () {
      _State.written = 0;
      final cubit = _TestCubit();
      addTearDown(cubit.close);

      const AppBlocObserver().onChange(
        cubit,
        Change(currentState: _State(), nextState: _State()),
      );

      expect(_State.written, 0);
    });
  });
}
