import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000';
    
    // Si es Android, usamos la IP especial del emulador.
    // Si es iOS o Windows Desktop, usamos localhost.
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000'; 
    }
    
    return 'http://127.0.0.1:8000';
  }
}