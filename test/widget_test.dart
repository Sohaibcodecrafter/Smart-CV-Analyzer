import 'package:flutter_test/flutter_test.dart';
import 'package:smartcvanalyazer/core/config/api_config.dart';

void main() {
  test('API configuration is supplied from dart defines', () {
    expect(ApiConfig.geminiApiKey, isA<String>());
    expect(ApiConfig.cloudinaryCloudName, isA<String>());
    expect(ApiConfig.cloudinaryUploadPreset, isA<String>());
  });
}
