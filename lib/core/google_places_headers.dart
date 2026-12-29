import 'package:di360_flutter/core/api_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class GooglePlacesHeaders {
  static const MethodChannel _channel =
      MethodChannel('di360/google_places_identity');

  static Future<Map<String, String>> create({
    required String fieldMask,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'X-Goog-Api-Key': ApiConst.googleAPIKey,
      'X-Goog-FieldMask': fieldMask,
    };

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final identity =
          await _channel.invokeMapMethod<String, String>('getAndroidAppIdentity');
      final packageName = identity?['packageName'];
      final certificateSha1 = identity?['certificateSha1'];

      if (packageName == null ||
          packageName.isEmpty ||
          certificateSha1 == null ||
          certificateSha1.isEmpty) {
        throw StateError('Unable to read the Android app signing identity.');
      }

      headers['X-Android-Package'] = packageName;
      headers['X-Android-Cert'] = certificateSha1;
    }

    return headers;
  }
}
