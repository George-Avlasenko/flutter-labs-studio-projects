import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // События
  static Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  static Future<void> logSignUp(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  static Future<void> logProductView(String productId, String productName) async {
    await _analytics.logEvent(
      name: 'view_item',
      parameters: {
        'item_id': productId,
        'item_name': productName,
        'item_category': 'product',
      },
    );
  }

  static Future<void> logAddToFavorites(String productId, String productName) async {
    await _analytics.logEvent(
      name: 'add_to_wishlist',
      parameters: {
        'item_id': productId,
        'item_name': productName,
      },
    );
  }

  static Future<void> logRemoveFromFavorites(String productId) async {
    await _analytics.logEvent(
      name: 'remove_from_favorites',
      parameters: {'item_id': productId},
    );
  }

  static Future<void> logProductAdded(String productId, String productName) async {
    await _analytics.logEvent(
      name: 'product_added',
      parameters: {
        'item_id': productId,
        'item_name': productName,
      },
    );
  }

  static Future<void> logProductUpdated(String productId) async {
    await _analytics.logEvent(
      name: 'product_updated',
      parameters: {'item_id': productId},
    );
  }

  static Future<void> logProductDeleted(String productId) async {
    await _analytics.logEvent(
      name: 'product_deleted',
      parameters: {'item_id': productId},
    );
  }

  static Future<void> logSearch(String searchTerm) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }

  static Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }
}

