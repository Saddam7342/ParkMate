/// ParkMate animation system — tokens, route transitions, and the
/// reusable animation widgets. Import this single barrel to reach all
/// of them:
///
/// ```dart
/// import 'package:parkmate/app/core/animation/animations.dart';
/// ```
library;

// Tokens & transitions
export 'app_animations.dart';
export 'app_transitions.dart';

// Shared engines (exposed for advanced/custom animations)
export 'ambient_builder.dart';
export 'entrance_builder.dart';

// Entrance
export 'fade_in_animation.dart';
export 'slide_up_animation.dart';

// Ambient loops
export 'float_animation.dart';
export 'glow_animation.dart';
export 'pulse_animation.dart';
export 'ripple_effect_animation.dart';

// Interaction & target-driven
export 'compass_rotation_animation.dart';
export 'scale_tap_animation.dart';
