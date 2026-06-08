class AccountStatusHelper {
  static const Set<String> _inactiveStatusValues = {
    '0',
    'inactive',
    'disabled',
    'deactivated',
    'blocked',
    'suspended',
    'rejected',
    'banned',
    'off',
    'pending',
    'denied',
  };

  static const Set<String> _activeStatusValues = {
    '1',
    'true',
    'active',
    'approved',
    'enabled',
    'on',
    'verified',
  };

  static bool isActiveSellerStatus(dynamic status) {
    if (status == null) return false;
    if (status is bool) return status;
    if (status is num) return status == 1;
    final value = status.toString().trim().toLowerCase();
    if (value.isEmpty) return false;
    return _activeStatusValues.contains(value);
  }

  /// Seller account status only — not API envelope `status: true/false/0/1`.
  static bool isInactiveSellerStatus(dynamic status) {
    if (status == null) return false;
    if (isActiveSellerStatus(status)) return false;
    if (status is bool) return false;
    if (status is num) return status == 0;
    final value = status.toString().trim().toLowerCase();
    if (value.isEmpty) return false;
    return _inactiveStatusValues.contains(value);
  }

  static bool isExplicitlyActive(dynamic isActive) {
    return isActive == true ||
        isActive == 1 ||
        isActive == '1' ||
        isActive == 'true' ||
        isActive == 'active';
  }

  static bool isExplicitlyInactiveFlag(dynamic isActive) {
    return isActive == false ||
        isActive == 0 ||
        isActive == '0' ||
        isActive == 'false' ||
        isActive == 'inactive';
  }

  static bool isSellerAccountInactive({
    dynamic status,
    dynamic isActive,
  }) {
    if (isExplicitlyActive(isActive)) return false;
    if (isExplicitlyInactiveFlag(isActive)) return true;
    if (status == null) return false;
    if (isActiveSellerStatus(status)) return false;
    return isInactiveSellerStatus(status);
  }

  static bool isInactiveAccountMessage(String? message) {
    if (message == null || message.trim().isEmpty) return false;
    final lower = message.toLowerCase();

    if (_isAuthOrSessionMessage(lower)) return false;

    const keywords = [
      'account is inactive',
      'account inactive',
      'account is not active',
      'account is disabled',
      'account is deactivated',
      'account is blocked',
      'account is suspended',
      'account has been deactivated',
      'account has been disabled',
      'account has been blocked',
      'account has been suspended',
      'vendor account is inactive',
      'seller account is inactive',
      'your vendor account is inactive',
      'your seller account is inactive',
      'your account is inactive',
      'not approved yet',
      'waiting for approval',
      'pending approval',
      'account not approved',
    ];
    return keywords.any(lower.contains);
  }

  static bool _isAuthOrSessionMessage(String lower) {
    const authKeywords = [
      'session token',
      'does not authorize',
      'auth-001',
      'unauthorized',
      'unauthenticated',
      'token expired',
      'invalid token',
      'invalid credential',
      'wrong password',
      'login failed',
      'otp',
      'does not match',
      'incorrect password',
      'account no verified',
      'not verified yet',
      'not verified',
    ];
    return authKeywords.any(lower.contains);
  }

  static Map<String, dynamic>? extractSellerMap(dynamic body) {
    if (body is! Map) return null;
    final map = Map<String, dynamic>.from(body);

    if (map['seller'] is Map) {
      return Map<String, dynamic>.from(map['seller'] as Map);
    }

    if (map['data'] is Map) {
      final data = Map<String, dynamic>.from(map['data'] as Map);
      if (data['seller'] is Map) {
        return Map<String, dynamic>.from(data['seller'] as Map);
      }
      if (data.containsKey('id') ||
          data.containsKey('f_name') ||
          data.containsKey('phone')) {
        return data;
      }
    }

    if (map.containsKey('id') ||
        map.containsKey('f_name') ||
        map.containsKey('phone')) {
      return map;
    }

    return null;
  }

  static Map<String, dynamic>? extractShopMap(dynamic body) {
    if (body is! Map) return null;
    final map = Map<String, dynamic>.from(body);

    if (map['shop'] is Map) {
      return Map<String, dynamic>.from(map['shop'] as Map);
    }

    if (map['data'] is Map) {
      final data = Map<String, dynamic>.from(map['data'] as Map);
      if (data['shop'] is Map) {
        return Map<String, dynamic>.from(data['shop'] as Map);
      }
      if (data.containsKey('name') ||
          data.containsKey('id') ||
          data.containsKey('address')) {
        return data;
      }
    }

    if (map.containsKey('name') ||
        map.containsKey('id') ||
        map.containsKey('address')) {
      return map;
    }

    return null;
  }

  static String? extractLoginToken(dynamic data) {
    if (data is! Map) return null;

    String? readToken(dynamic value) {
      if (value == null) return null;
      final token = value.toString().trim();
      return token.isEmpty ? null : token;
    }

    final direct = readToken(data['token'] ?? data['access_token']);
    if (direct != null) return direct;

    final nested = data['data'];
    if (nested is Map) {
      final nestedToken =
          readToken(nested['token'] ?? nested['access_token']);
      if (nestedToken != null) return nestedToken;
    }

    return null;
  }

  static bool isInactiveFromLoginData(dynamic data) {
    if (data is! Map) return false;
    if (isInactiveAccountMessage(data['message']?.toString())) {
      return true;
    }
    final seller = data['seller'];
    if (seller is Map &&
        isInactiveAccountMessage(seller['message']?.toString())) {
      return true;
    }
    return false;
  }

  static bool shouldBlockLogin({
    String? apiMessage,
    dynamic data,
  }) {
    return isInactiveAccountMessage(apiMessage) ||
        isInactiveFromLoginData(data);
  }

  static bool shouldLogoutSellerProfile({
    dynamic status,
    dynamic isActive,
  }) {
    if (isExplicitlyActive(isActive)) return false;
    return isExplicitlyInactiveFlag(isActive);
  }

  static String resolveInactiveMessage({
    String? apiMessage,
    String fallback =
        'Your vendor account is inactive. Please contact the administrator for assistance.',
  }) {
    if (apiMessage != null &&
        apiMessage.trim().isNotEmpty &&
        isInactiveAccountMessage(apiMessage)) {
      return apiMessage.trim();
    }
    return fallback;
  }

  static bool shouldShowInactiveMessage({
    String? apiMessage,
    dynamic data,
  }) {
    return shouldBlockLogin(apiMessage: apiMessage, data: data);
  }
}
