import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Recibe los archivos que el usuario abre con Sked & Task desde otras apps.
/// Solo Android lo admite; en las demás plataformas no hace nada.
class OpenedFileService {
  static const MethodChannel channel = MethodChannel('sked_task/opened_file');

  bool _handling = false;

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Atiende el archivo con el que se abrió la app y los que lleguen después,
  /// de uno en uno: el siguiente espera a que termine [onFile].
  Future<void> start({
    required Future<void> Function(String content) onFile,
    required void Function(String message) onError,
  }) async {
    if (!isSupported) return;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'fileAvailable') await _handlePending(onFile, onError);
    });
    await _handlePending(onFile, onError);
  }

  Future<void> _handlePending(
    Future<void> Function(String content) onFile,
    void Function(String message) onError,
  ) async {
    if (_handling) return;
    _handling = true;
    try {
      while (true) {
        final String? content;
        try {
          content = await channel.invokeMethod<String>('takeFile');
        } on PlatformException catch (e) {
          onError(e.message ?? 'No se pudo leer el archivo.');
          continue;
        } on MissingPluginException {
          return;
        }
        if (content == null) return;
        await onFile(content);
      }
    } finally {
      _handling = false;
    }
  }

  void dispose() {
    if (isSupported) channel.setMethodCallHandler(null);
  }
}
