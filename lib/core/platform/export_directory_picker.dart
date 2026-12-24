import 'dart:io';

import 'package:flutter/services.dart';

/// Native folder picker for Android and iOS.
class ExportDirectoryPicker {
  ExportDirectoryPicker._();

  static const _channel = MethodChannel(
    'com.limonnyemalchiki.mycharacterlist/export_directory',
  );

  static bool get isSupported => Platform.isAndroid || Platform.isIOS;

  /// On Android the picker opens in Downloads/MyCharacterList.
  static Future<String?> pickDirectory() async {
    if (!isSupported) {
      return null;
    }

    final path = await _channel.invokeMethod<String>('pickDirectory');
    if (path == null || path.isEmpty) {
      return null;
    }

    return path;
  }

  static Future<void> stopAccessing() async {
    if (!Platform.isIOS) {
      return;
    }

    await _channel.invokeMethod<void>('stopAccessingDirectory');
  }
}
