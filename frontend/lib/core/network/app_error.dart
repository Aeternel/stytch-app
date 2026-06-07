import 'package:dio/dio.dart';

class AppError implements Exception {
  const AppError(this.message);

  final String message;

  @override
  String toString() => message;
}

AppError appErrorFrom(Object error) {
  if (error is AppError) {
    return error;
  }

  if (error is DioException) {
    return AppError(_messageFromDio(error));
  }

  return AppError(error.toString());
}

String readableError(Object error) => appErrorFrom(error).message;

String _messageFromDio(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Could not reach the backend. Check that the API server is running and the phone can access it.';
    case DioExceptionType.connectionError:
      return 'The app could not connect to the backend. Check the API base URL and your network.';
    case DioExceptionType.badCertificate:
      return 'Secure connection failed while contacting the backend.';
    case DioExceptionType.cancel:
      return 'The request was cancelled.';
    case DioExceptionType.badResponse:
      return _messageFromResponse(
        error.response?.data,
        error.response?.statusCode,
      );
    case DioExceptionType.unknown:
      return _messageFromResponse(
        error.response?.data,
        error.response?.statusCode,
      );
  }
}

String _messageFromResponse(dynamic data, int? statusCode) {
  final extracted = _extractMessage(data);
  if (extracted.isNotEmpty) {
    return extracted;
  }
  if (statusCode == 401) {
    return 'Incorrect username or password.';
  }
  if (statusCode == 403) {
    return 'You are not allowed to do that right now.';
  }
  if (statusCode == 404) {
    return 'The requested resource was not found.';
  }
  if (statusCode != null && statusCode >= 500) {
    return 'The backend hit an internal error. Please try again in a moment.';
  }
  return 'Something went wrong while talking to the backend.';
}

String _extractMessage(dynamic data) {
  if (data == null) {
    return '';
  }
  if (data is String) {
    return data;
  }
  if (data is List) {
    return data
        .map(_extractMessage)
        .where((item) => item.isNotEmpty)
        .join('\n');
  }
  if (data is Map) {
    for (final key in const ['detail', 'message', 'error']) {
      final value = _extractMessage(data[key]);
      if (value.isNotEmpty) {
        return value;
      }
    }

    final fieldMessages = <String>[];
    data.forEach((key, value) {
      final message = _extractMessage(value);
      if (message.isEmpty) {
        return;
      }
      if (key == 'non_field_errors') {
        fieldMessages.add(message);
      } else {
        fieldMessages.add('${_labelize('$key')}: $message');
      }
    });
    return fieldMessages.join('\n');
  }
  return '';
}

String _labelize(String raw) {
  final spaced = raw.replaceAll('_', ' ').trim();
  if (spaced.isEmpty) {
    return 'Field';
  }
  return spaced[0].toUpperCase() + spaced.substring(1);
}
