import 'package:cupertino_ui/cupertino_ui.dart';

/// Track icon names from the content pipeline → Cupertino icons.
IconData trackIcon(String name) => switch (name) {
  'flag' => CupertinoIcons.flag,
  'gauge' => CupertinoIcons.gauge,
  'cube' => CupertinoIcons.cube,
  'database' => CupertinoIcons.square_stack_3d_up,
  'antenna' => CupertinoIcons.antenna_radiowaves_left_right,
  'person' => CupertinoIcons.person,
  'book' => CupertinoIcons.book,
  _ => CupertinoIcons.circle_grid_3x3,
};
