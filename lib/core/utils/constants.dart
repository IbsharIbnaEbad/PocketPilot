import 'dart:ui';

const List<String> defaultCategories = ['Food', 'Transport', 'Bills', 'Entertainment', 'Shopping'];
const Color primaryBlue = Color(0xFF4A90E2);
const Color successGreen = Color(0xFF28A745);
const Color errorRed = Color(0xFFDC3545);

extension GroupByExtension<T> on Iterable<T> {
  Map<K, List<T>> groupBy<K>(K Function(T) keyFunction) => fold(
    <K, List<T>>{},
        (Map<K, List<T>> map, T element) => map..update(
      keyFunction(element),
          (list) => list..add(element),
      ifAbsent: () => [element],
    ),
  );
}