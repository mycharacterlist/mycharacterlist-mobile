import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:mycharacterlist/features/randomizer/domain/entities/randomizer_animation.dart';

class RandomizerSettingsLocalDataSource {
  const RandomizerSettingsLocalDataSource();

  static const _fileName = 'randomizer_settings.json';
  static const _animationKey = 'animation';

  /// Returns null when nothing valid has been saved yet.
  Future<RandomizerAnimation?> getAnimation() async {
    try {
      final file = await _settingsFile();
      if (!await file.exists()) {
        return null;
      }

      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map
          ? RandomizerAnimation.values.asNameMap()[decoded[_animationKey]]
          : null;
    } on Object {
      return null;
    }
  }

  Future<void> saveAnimation(RandomizerAnimation animation) async {
    final file = await _settingsFile();
    await file.writeAsString(jsonEncode({_animationKey: animation.name}));
  }

  Future<File> _settingsFile() async {
    final directory = await getApplicationSupportDirectory();
    return File(p.join(directory.path, _fileName));
  }
}
