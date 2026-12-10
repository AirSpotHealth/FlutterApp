enum UIMode {
  graph,
  bar,
  plain;

  String get displayName {
    switch (this) {
      case UIMode.plain:
        return 'Plain';
      case UIMode.graph:
        return 'Graph';
      case UIMode.bar:
        return 'Colour Bars';
    }
  }

  static UIMode fromValue(int value) {
    return UIMode.values[value];
  }
}
