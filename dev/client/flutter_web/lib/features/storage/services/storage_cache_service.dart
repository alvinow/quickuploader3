import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/storage_model.dart';

class StorageCacheService {
  static const String _lastRequestTimeKey = 'storage_last_request_timestamp';
  static const int _requestLimitMinutes = 1;
  
  /// Check if we can make a storage request (1-minute limit)
  static Future<bool> canMakeRequest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastRequestTimestamp = prefs.getInt(_lastRequestTimeKey);
      
      if (lastRequestTimestamp == null) {
        return true; // No previous request
      }
      
      final now = DateTime.now().millisecondsSinceEpoch;
      final timeDifference = now - lastRequestTimestamp;
      final minutesPassed = timeDifference / (1000 * 60);
      
      return minutesPassed >= _requestLimitMinutes;
    } catch (e) {
      // If there's any error with SharedPreferences, allow the request
      return true;
    }
  }
  
  /// Mark that a request was made
  static Future<void> markRequestMade() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastRequestTimeKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Ignore SharedPreferences errors
    }
  }
  
  /// Clear request timestamp (for testing)
  static Future<void> clearRequestHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_lastRequestTimeKey);
    } catch (e) {
      // Ignore errors
    }
  }
}