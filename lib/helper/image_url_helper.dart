class ImageUrlHelper {
  static bool looksLikeImagePath(String? value) {
    if (value == null || value.trim().isEmpty || value == 'null') {
      return false;
    }
    final trimmed = value.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return true;
    }
    final lower = trimmed.toLowerCase();
    if (lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif')) {
      return true;
    }
    return RegExp(r'^\d{4}-\d{2}-\d{2}-').hasMatch(trimmed);
  }

  static String? resolve(String? path, String? baseUrl) {
    if (path == null || path.trim().isEmpty || path == 'null') return null;
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (baseUrl == null || baseUrl.isEmpty) return trimmed;
    final cleanBase =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$cleanBase/$cleanPath';
  }

  static String? resolveShopLogo(String? path, String? shopImageBase) {
    return resolve(path, shopImageBase);
  }

  static String? resolveShopBanner(String? path, String? shopImageBase) {
    if (path == null || path.trim().isEmpty || path == 'null') return null;
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (shopImageBase == null || shopImageBase.isEmpty) return trimmed;
    final cleanBase = shopImageBase.endsWith('/')
        ? shopImageBase.substring(0, shopImageBase.length - 1)
        : shopImageBase;
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$cleanBase/banner/$cleanPath';
  }

  static String? firstImagePath(List<String?> candidates) {
    for (final candidate in candidates) {
      if (looksLikeImagePath(candidate)) return candidate!.trim();
    }
    return null;
  }

  static String appendCacheBuster(String url, int version) {
    final uri = Uri.parse(url);
    final params = Map<String, String>.from(uri.queryParameters);
    params['v'] = version.toString();
    return uri.replace(queryParameters: params).toString();
  }

  static String? resolveCached(String? path, String? baseUrl, int cacheVersion) {
    final resolved = resolve(path, baseUrl);
    if (resolved == null) return null;
    if (resolved.startsWith('http://') || resolved.startsWith('https://')) {
      return appendCacheBuster(resolved, cacheVersion);
    }
    return resolved;
  }
}
