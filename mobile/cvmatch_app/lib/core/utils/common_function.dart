import 'package:cvmatch_app/core/theme/app_colors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

/// Message to show to the user when a request fails.
/// [unauthorized] is used when the backend answers 401.
String errorMessage(
  Object error, {
  String unauthorized = 'Session expired. Please log in again.',
}) {
  if (error is DioException) {
    final data = error.response?.data;
    final status = error.response?.statusCode;

    if (status == 401) return unauthorized;

    if (status == 400 && data is Map && data['message'] is String) {
      return data['message'] as String;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'Connection problem. Check your network.';
      default:
        break;
    }
  }

  return 'Something went wrong. Please try again.';
}

/// Show a short message at the bottom of the page
void showMessage(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
}

/// Accepts an empty phone number, or one with 7 to 15 digits
String? validateOptionalPhone(String? value) {
  final phone = value?.trim() ?? '';
  final digits = RegExp(r'\d').allMatches(phone).length;

  if (phone.isEmpty) return null;

  if (!RegExp(r'^\+?[\d\s().-]+$').hasMatch(phone) ||
      phone.length > 20 ||
      digits < 7 ||
      digits > 15) {
    return 'Enter a valid phone number.';
  }

  return null;
}
