import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorHandler {
  static String mapException(dynamic error) {
    if (error is SocketException) {
      return 'Network connection lost. Please check your internet connection.';
    }
    if (error is AuthException) {
      if (error.message.toLowerCase().contains('invalid login credentials')) {
        return 'Invalid email or password.';
      }
      return error.message;
    }
    if (error is PostgrestException) {
      return 'Database Error: ${error.message}';
    }
    
    final strError = error.toString();
    if (strError.contains('SocketException')) {
      return 'Network connection lost. Please check your internet connection.';
    }
    
    return 'An unexpected error occurred. Please try again.';
  }
}
