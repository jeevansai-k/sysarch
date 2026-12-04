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
  'stream' => CupertinoIcons.arrow_right_arrow_left_circle,
  'map' => CupertinoIcons.map,
  'people' => CupertinoIcons.person_3,
  'star' => CupertinoIcons.star,
  _ => CupertinoIcons.circle_grid_3x3,
};
