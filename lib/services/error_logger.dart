import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class ErrorLogger {
  final _logger = Logger();

  ErrorLogger._privateConstructor();
  static final ErrorLogger _instance = ErrorLogger._privateConstructor();

  factory ErrorLogger() {
    return _instance;
  }

  void logError({String? methodName, required Object obj}) {
    switch (obj.runtimeType) {
      case DioError:
        final res = (obj as DioError).response;
        _logger.e('$methodName failed : ${res?.statusCode} -> ${res?.statusMessage}');
        break;
      default:
        _logger.e('$methodName failed : Unknown error');
        break;
    }
  }
}