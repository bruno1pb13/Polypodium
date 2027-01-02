import 'package:flutter/widgets.dart';

/// Width to decode a photo at, for a box [logicalWidth] wide that it covers,
/// instead of the whole photo taking some 50 MB of memory each.
///
/// Half as much again as the box, since a landscape photo is wider than the
/// square it is cropped to.
int photoCacheWidth(BuildContext context, double logicalWidth) =>
    (logicalWidth * 1.5 * MediaQuery.devicePixelRatioOf(context)).ceil();
