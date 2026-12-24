class SellerModel {
  int? id;
  String? fName;
  String? lName;
  String? phone;
  String? image;
  String? email;
  String? password;
  String? status;
  bool? isActive;
  String? rememberToken;
  String? createdAt;
  String? updatedAt;
  String? bankName;
  String? branch;
  String? accountNo;
  String? ifsc;
  String? holderName;
  String? authToken;
  double? salesCommissionPercentage;
  String? gst;
  int? productCount;
  int? ordersCount;
  String? wallet_maintain;
  String? certificate;
  double? earning_wallet;
  Wallet? wallet;
  String? type;
  String? address;
  String? city;
  String? area;
  String? state;
  String? zipCode;
  String? latitude;
  String? longitude;
  String? shopName;
  String? aadhar;
  String? panCard;
  String? aadharFrontImage;
  String? aadharBackImage;
  String? adharFrontFullUrl;
  String? adharBackFullUrl;
  String? panImage;
  String? shopLogo;
  String? shopBanner;
  String? shopBottomBanner;
  double? walletTotalEarning;
  double? reservedCashCommission;
  double? walletWithdrawableAmount;

  SellerModel(
      {this.id,
      this.fName,
      this.lName,
      this.phone,
      this.image,
      this.email,
      this.password,
      this.status,
      this.isActive,
      this.rememberToken,
      this.createdAt,
      this.updatedAt,
      this.bankName,
      this.branch,
      this.accountNo,
      this.ifsc,
      this.holderName,
      this.authToken,
      this.salesCommissionPercentage,
      this.gst,
      this.productCount,
      this.ordersCount,
      this.certificate,
      this.earning_wallet,
      this.wallet,
      this.type,
      this.address,
      this.area,
      this.city,
      this.state,
      this.zipCode,
      this.latitude,
      this.longitude,
      this.shopName,
      this.aadhar,
      this.panCard,
      this.aadharFrontImage,
      this.aadharBackImage,
      this.adharFrontFullUrl,
      this.adharBackFullUrl,
      this.panImage,
      this.shopLogo,
      this.shopBanner,
      this.shopBottomBanner});

  SellerModel.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    fName = _asString(json['f_name']);
    lName = _asString(json['l_name']);
    phone = _asString(json['phone']);
    image = _asString(json['image']);
    email = _asString(json['email']);
    password = _asString(json['password']);
    status = _asString(json['status']);
    isActive = _parseIsActive(
      json['is_active'] ?? json['isActive'] ?? json['active'],
    );
    rememberToken = _asString(json['remember_token']);
    createdAt = _asString(json['created_at']);
    updatedAt = _asString(json['updated_at']);
    bankName = _asString(json['bank_name']);
    branch = _asString(json['branch']);
    accountNo = _asString(json['account_no'] ?? json['account_number']);
    ifsc = _asString(json['ifsc']);
    holderName = _asString(json['holder_name']);
    authToken = _asString(json['auth_token']);
    wallet_maintain = _asString(json['minimum_wallet_maintain'] ??
        json['wallet_maintain']);
    certificate = _asString(json['certificate']);
    earning_wallet = _asDouble(json['earning_wallet']) ?? 0;
    walletTotalEarning = _asDouble(json['wallet_total_earning']);
    reservedCashCommission = _asDouble(json['reserved_cash_commission']);
    walletWithdrawableAmount = _asDouble(json['wallet_withdrawable_amount']);
    salesCommissionPercentage = _asDouble(json['sales_commission_percentage']);
    gst = _asString(json['gst'] ?? json['gst_number']);
    productCount = _asInt(json['product_count']);
    ordersCount = _asInt(json['orders_count']);
    type = _asString(json['type']);
    wallet = json['wallet'] is Map
        ? Wallet.fromJson(Map<String, dynamic>.from(json['wallet']))
        : null;
    address = _asString(json['address'] ?? json['shop_address']);
    zipCode = _asString(json['zipcode'] ?? json['zip_code']);
    area = _asString(json['area']);
    city = _asString(json['city']);
    state = _asString(json['state']);
    latitude = _asString(json['latitude']);
    longitude = _asString(json['longitude']);
    shopName = _asString(json['shop_name']);
    aadharFrontImage = _resolveImageField(json, [
      'aadhar_front_img',
      'aadhar_front',
      'adhar_front',
      'aadharfront',
    ]);
    aadharBackImage = _resolveImageField(json, [
      'aadhar_back_img',
      'aadhar_back',
      'adhar_back',
      'aadharback',
    ]);
    adharFrontFullUrl = _asFullImageUrl(json['adhar_front'] ?? json['aadharfront']);
    adharBackFullUrl = _asFullImageUrl(json['adhar_back'] ?? json['aadharback']);
    panImage = _resolveImageField(json, ['pan_image', 'panImage']);
    final aadharRaw = _asString(
        json['aadhar'] ?? json['aadhar_card'] ?? json['adhar_number']);
    if (aadharFrontImage == null && _looksLikeImagePath(aadharRaw)) {
      aadharFrontImage = aadharRaw;
      aadhar = null;
    } else {
      aadhar = aadharRaw;
    }
    final panRaw = _asString(json['pan_card'] ?? json['pan_number']);
    if (panImage == null && _looksLikeImagePath(panRaw)) {
      panImage = panRaw;
      panCard = null;
    } else {
      panCard = panRaw;
    }
    if (json['shop'] is Map) {
      final shop = Map<String, dynamic>.from(json['shop']);
      shopName ??= _asString(shop['name']);
      address ??= _asString(shop['address']);
      shopLogo = _asString(shop['image']);
      shopBanner = _asString(shop['banner']);
      shopBottomBanner = _asString(shop['bottom_banner']);
    }
  }

  double get displayWalletBalance =>
      walletTotalEarning ?? wallet?.totalEarning ?? earning_wallet ?? 0;

  double get reservedCash => reservedCashCommission ?? 0;

  double get withdrawableAmount =>
      walletWithdrawableAmount ?? displayWalletBalance;

  String withdrawLimitMessage() {
    String money(double value) {
      final abs = value.abs();
      final text = abs == abs.roundToDouble()
          ? abs.toStringAsFixed(0)
          : abs.toStringAsFixed(2);
      return '₹$text';
    }

    final minimum = double.tryParse(wallet_maintain ?? '') ?? 0;
    return [
      'You can withdraw up to ${money(withdrawableAmount)}.',
      if (reservedCash > 0)
        '${money(reservedCash)} is reserved for your active cash bookings.',
      if (minimum > 0) '${money(minimum)} must stay in the wallet.',
    ].join(' ');
  }

  static String? _resolveImageField(
      Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = _asString(json[key]);
      if (value != null &&
          !value.startsWith('http://') &&
          !value.startsWith('https://') &&
          _looksLikeImagePath(value)) {
        return value;
      }
    }
    for (final key in keys) {
      final value = _asString(json[key]);
      if (value != null &&
          (value.startsWith('http://') || value.startsWith('https://'))) {
        return value;
      }
    }
    return null;
  }

  static String? _asFullImageUrl(dynamic value) {
    final text = _asString(value);
    if (text == null) return null;
    if (text.startsWith('http://') || text.startsWith('https://')) {
      return text;
    }
    return null;
  }

  static bool _looksLikeImagePath(String? value) {
    if (value == null || value.isEmpty) return false;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return true;
    }
    final lower = value.toLowerCase();
    if (lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif')) {
      return true;
    }
    return RegExp(r'^\d{4}-\d{2}-\d{2}-').hasMatch(value);
  }

  static bool? _parseIsActive(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is num) return value == 1;
    final text = value.toString().trim().toLowerCase();
    if (text == '1' || text == 'true' || text == 'active') return true;
    if (text == '0' || text == 'false' || text == 'inactive') return false;
    return null;
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['f_name'] = fName;
    data['l_name'] = lName;
    data['phone'] = phone;
    data['earning_wallet'] = earning_wallet;
    data['image'] = image;
    data['certificate'] = certificate;
    data['wallet_maintain'] = wallet_maintain;
    data['email'] = email;
    data['password'] = password;
    data['status'] = status;
    data['is_active'] = isActive;
    data['remember_token'] = rememberToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['bank_name'] = bankName;
    data['branch'] = branch;
    data['account_no'] = accountNo;
    data['ifsc'] = ifsc;
    data['holder_name'] = holderName;
    data['auth_token'] = authToken;
    data['sales_commission_percentage'] = salesCommissionPercentage;
    data['gst'] = gst;
    data['product_count'] = productCount;
    data['orders_count'] = ordersCount;
    data['address'] = address;
    data['zipcode'] = zipCode;
    data['area'] = area;
    data['city'] = city;
    data['state'] = state;
    data['type'] = type;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['shop_name'] = shopName;
    data['aadhar'] = aadhar;
    data['pan_card'] = panCard;
    data['aadhar_front_img'] = aadharFrontImage;
    data['aadhar_back_img'] = aadharBackImage;
    data['pan_image'] = panImage;
    if (wallet != null) {
      data['wallet'] = wallet!.toJson();
    }
    return data;
  }
}

class Wallet {
  int? id;
  double? totalEarning;
  double? withdrawn;
  String? createdAt;
  String? updatedAt;
  String? minimum_wallet;
  double? commissionGiven;
  double? pendingWithdraw;
  double? deliveryChargeEarned;
  double? collectedCash;
  double? totalTaxCollected;

  Wallet(
      {this.id,
      this.totalEarning,
      this.withdrawn,
      this.createdAt,
      this.updatedAt,
      this.commissionGiven,
      this.pendingWithdraw,
      this.deliveryChargeEarned,
      this.collectedCash,
      this.totalTaxCollected});

  Wallet.fromJson(Map<String, dynamic> json) {
    id = SellerModel._asInt(json['id']);
    totalEarning = SellerModel._asDouble(json['total_earning']) ?? 0;
    withdrawn = SellerModel._asDouble(json['withdrawn']) ?? 0;
    createdAt = SellerModel._asString(json['created_at']);
    updatedAt = SellerModel._asString(json['updated_at']);
    minimum_wallet = SellerModel._asString(json['minimum_wallet']);
    commissionGiven = SellerModel._asDouble(json['commission_given']) ?? 0;
    pendingWithdraw = SellerModel._asDouble(json['pending_withdraw']) ?? 0;
    deliveryChargeEarned =
        SellerModel._asDouble(json['delivery_charge_earned']) ?? 0;
    collectedCash = SellerModel._asDouble(json['collected_cash']) ?? 0;
    totalTaxCollected = SellerModel._asDouble(json['total_tax_collected']) ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['total_earning'] = totalEarning;
    data['withdrawn'] = withdrawn;
    data['created_at'] = createdAt;
    data['minimum_wallet'] = minimum_wallet;
    data['updated_at'] = updatedAt;
    data['commission_given'] = commissionGiven;
    data['pending_withdraw'] = pendingWithdraw;
    data['delivery_charge_earned'] = deliveryChargeEarned;
    data['collected_cash'] = collectedCash;
    data['total_tax_collected'] = totalTaxCollected;
    return data;
  }
}
