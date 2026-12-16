import 'package:flutter/foundation.dart';

class HoveringItem<T> extends ValueNotifier<T> {
  final HoveringSelectionNotifier selectionNotifier =
      HoveringSelectionNotifier();
  T? _hovering;
  T _selected;
  bool cancelHoverExit = false;

  HoveringItem(this._selected) : super(_selected);

  @override
  void dispose() {
    selectionNotifier.dispose();
    super.dispose();
  }

  void onHover(T t) {
    cancelHoverExit = true;
    super.value = _hovering = t;
  }

  void onHoverExit([T? t]) {
    if (_hovering == null) {
      return;
    }

    cancelHoverExit = false;
    Future.microtask(() {
      if (cancelHoverExit) {
        return;
      }

      if (t == null || _hovering == t) {
        _hovering = null;
        super.value = selected;
      }
    });
  }

  @override
  set value(T t) {
    _hovering = null;
    super.value = _selected = t;
    selectionNotifier.ping();
  }

  T get selected => _selected;
}

class HoveringSelectionNotifier extends ChangeNotifier {
  void ping() {
    notifyListeners();
  }
}
