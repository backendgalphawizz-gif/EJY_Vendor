import 'dart:convert';
import 'package:sixvalley_vendor_app/helper/booking_status_helper.dart';
import 'package:sixvalley_vendor_app/helper/service_order_summary_helper.dart';
import 'package:intl/intl.dart';

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.round();
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null') return null;
  return int.tryParse(text.split('.').first);
}

Map<String, dynamic> _asStringMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<Data> _parseBookingList(dynamic raw) {
  if (raw == null || raw is! List) return [];

  final bookings = <Data>[];
  for (final item in raw) {
    if (item is! Map) continue;
    try {
      bookings.add(Data.fromJson(_asStringMap(item)));
    } catch (e, stack) {
      // ignore: avoid_print
      print('MyBooking item parse error: $e\n$stack');
    }
  }
  return bookings;
}

DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  final raw = value.toString().trim();
  if (raw.isEmpty || raw == 'null') return null;
  return DateTime.tryParse(raw)?.toLocal();
}

String? _parseString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null') return null;
  return text;
}

String? _readImageField(dynamic value) {
  if (value == null) return null;
  if (value is List && value.isNotEmpty) {
    return value.first?.toString();
  }
  if (value is String) return value;
  return value.toString();
}

String? _encodeImagesField(dynamic value) {
  if (value == null) return null;
  if (value is List) return json.encode(value);
  if (value is String) return value;
  return value.toString();
}

List<int> _parseIntList(dynamic raw) {
  if (raw == null) return [];
  if (raw is! List) return [];
  return raw
      .map((e) => _parseInt(e))
      .whereType<int>()
      .toList();
}

List<String> _collectImagePaths({String? thumbnail, String? imagesRaw}) {
  final paths = <String>[];
  void add(String? path) {
    if (path == null) return;
    final value = path.trim();
    if (value.isEmpty || value == 'null') return;
    if (!paths.contains(value)) paths.add(value);
  }

  add(thumbnail);
  if (imagesRaw == null) return paths;

  try {
    final decoded = json.decode(imagesRaw);
    if (decoded is List) {
      for (final item in decoded) {
        add(item?.toString());
      }
    } else if (decoded is String) {
      add(decoded);
    }
  } catch (_) {
    add(imagesRaw);
  }
  return paths;
}

Service? _parseService(Map<String, dynamic> json) {
  final dynamic serviceJson = json['service'] ?? json['product'];
  if (serviceJson is Map) {
    return Service.fromJson(_asStringMap(serviceJson));
  }
  return null;
}

class LockedBookingStatus {
  final int status;
  final String? statusLabel;
  final DateTime? availableAt;
  final String? availableAtDisplay;
  final String? message;

  const LockedBookingStatus({
    required this.status,
    this.statusLabel,
    this.availableAt,
    this.availableAtDisplay,
    this.message,
  });

  factory LockedBookingStatus.fromJson(Map<String, dynamic> json) {
    return LockedBookingStatus(
      status: BookingStatusHelper.normalizeCode(json['status']),
      statusLabel: _parseString(json['status_label']),
      availableAt: _parseDateTime(json['available_at']),
      availableAtDisplay: _parseString(json['available_at_display']),
      message: _parseString(json['message']),
    );
  }
}

List<LockedBookingStatus> _parseLockedStatuses(dynamic raw) {
  if (raw is! List) return [];
  final items = <LockedBookingStatus>[];
  for (final item in raw) {
    if (item is! Map) continue;
    items.add(LockedBookingStatus.fromJson(_asStringMap(item)));
  }
  return items;
}

class MyBookingModel {
  MyBookingModel({
    required this.status,
    required this.data,
  });

  final bool? status;
  final List<Data> data;

  factory MyBookingModel.fromJson(Map<String, dynamic> json) {
    return MyBookingModel(
      status: json["status"] == true || json["status"] == 1,
      data: _parseBookingList(json["data"]),
    );
  }
}

class Data {
  Data({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.bookingType,
    required this.employeeId,
    required this.sellerId,
    required this.serviceId,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.patientEmail,
    required this.patientMobile,
    required this.houseNumber,
    required this.streetName,
    required this.locality,
    required this.pincode,
    required this.area,
    required this.landmark,
    required this.complaint,
    required this.bookingDatetime,
    required this.slotId,
    required this.bookingTime,
    required this.tillTime,
    required this.alternateDatetime,
    required this.paidAmount,
    required this.payableAmount,
    required this.isPaid,
    required this.couponCode,
    required this.couponAmount,
    required this.walletAmount,
    required this.subTotalRaw,
    required this.discountAmountRaw,
    required this.taxAmountRaw,
    required this.paymentMethod,
    required this.transactionId,
    required this.googleAddress,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.statusLabel,
    required this.nextStatuses,
    required this.lockedStatuses,
    required this.scheduledStartAt,
    required this.onTheWayAt,
    required this.startedAt,
    required this.completedAt,
    required this.statusUpdateBy,
    required this.createdAt,
    required this.updatedAt,
    required this.alternateMobile,
    required this.city,
    required this.state,
    required this.images,
    required this.serviceName,
    required this.serviceThumbnailFullUrl,
    required this.bookingDateDisplay,
    required this.timeSlotDisplay,
    required this.invoiceUrl,
    required this.sellerEarning,
    required this.adminCommission,
    required this.user,
    required this.service,
  });

  final int? id;
  final String? bookingId;
  final int? userId;
  final String? bookingType;
  final dynamic employeeId;
  final int? sellerId;
  final int? serviceId;
  final String? patientName;
  final dynamic patientAge;
  final dynamic patientGender;
  final String? patientEmail;
  final String? patientMobile;
  final dynamic houseNumber;
  final dynamic streetName;
  final dynamic locality;
  final int? pincode;
  final String? area;
  final dynamic landmark;
  final String? complaint;
  final DateTime? bookingDatetime;
  final int? slotId;
  final String? bookingTime;
  final String? tillTime;
  final dynamic alternateDatetime;
  final double? paidAmount;

  /// Full booking total including the wallet part, as the server settles it.
  final double? payableAmount;
  final int? isPaid;
  final dynamic couponCode;
  final String? couponAmount;
  final String? walletAmount;
  final String? subTotalRaw;
  final String? discountAmountRaw;
  final String? taxAmountRaw;
  final String? paymentMethod;
  final String? transactionId;
  final String? googleAddress;
  final String? latitude;
  final String? longitude;
  final int? status;
  final String? statusLabel;
  final List<int> nextStatuses;
  final List<LockedBookingStatus> lockedStatuses;
  final DateTime? scheduledStartAt;
  final DateTime? onTheWayAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final dynamic statusUpdateBy;
  final DateTime? createdAt;
  final dynamic updatedAt;
  final String? alternateMobile;
  final String? city;
  final String? state;
  final String? images;
  final String? serviceName;
  final String? serviceThumbnailFullUrl;
  final String? bookingDateDisplay;
  final String? timeSlotDisplay;
  final String? invoiceUrl;
  final double? sellerEarning;
  final double? adminCommission;
  final User? user;
  final Service? service;

  String get displayBookingId {
    final code = bookingId?.trim();
    if (code != null && code.isNotEmpty && code != 'null') return code;
    if (id != null) return id.toString();
    return 'N/A';
  }

  String get displayServiceName {
    final nested = service?.name?.trim();
    if (nested != null && nested.isNotEmpty && nested != 'null') return nested;
    final direct = serviceName?.trim();
    if (direct != null && direct.isNotEmpty && direct != 'null') return direct;
    return 'Service';
  }

  List<String> get serviceImagePaths {
    final paths = <String>[];
    void merge(List<String> list) {
      for (final path in list) {
        if (!paths.contains(path)) paths.add(path);
      }
    }

    merge(_collectImagePaths(
      thumbnail: service?.thumbnail,
      imagesRaw: service?.images,
    ));

    final meta = service?.metaImage?.toString().trim();
    if (meta != null && meta.isNotEmpty && meta != 'null') {
      merge([meta]);
    }

    merge(_collectImagePaths(imagesRaw: images));
    return paths;
  }

  String? get primaryServiceImagePath {
    final fullUrl = serviceThumbnailFullUrl?.trim();
    if (fullUrl != null && fullUrl.isNotEmpty && fullUrl != 'null') {
      return fullUrl;
    }
    final nestedFull = service?.thumbnailFullUrl?.trim();
    if (nestedFull != null && nestedFull.isNotEmpty && nestedFull != 'null') {
      return nestedFull;
    }
    return serviceImagePaths.isNotEmpty ? serviceImagePaths.first : null;
  }

  static String? resolveImageUrl(String? path, String? productImageBase) {
    if (path == null || path.trim().isEmpty || path == 'null') return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    if (productImageBase == null || productImageBase.isEmpty) return path;
    final cleanBase = productImageBase.endsWith('/')
        ? productImageBase.substring(0, productImageBase.length - 1)
        : productImageBase;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$cleanBase/$cleanPath';
  }

  List<String> resolvedServiceImageUrls(String? productImageBase) {
    return serviceImagePaths
        .map((path) => resolveImageUrl(path, productImageBase))
        .whereType<String>()
        .toList();
  }

  String get formattedTimeSlot {
    final display = timeSlotDisplay?.trim();
    if (display != null && display.isNotEmpty && display != 'null') {
      return display;
    }
    final from = _formatClockTime(bookingTime);
    final to = _formatClockTime(tillTime);
    if (from.isNotEmpty && to.isNotEmpty) return '$from - $to';
    return from.isNotEmpty ? from : to;
  }

  String get formattedSchedule {
    final slot = formattedTimeSlot;
    final displayDate = bookingDateDisplay?.trim();
    if (displayDate != null && displayDate.isNotEmpty && displayDate != 'null') {
      if (slot.isNotEmpty) return '$displayDate, $slot';
      return displayDate;
    }

    const datePattern = 'dd/MM/yy';
    const dateTimePattern = 'dd/MM/yy hh:mm a';
    if (bookingDatetime != null) {
      final dateStr =
          DateFormat(datePattern).format(bookingDatetime!.toLocal());
      if (slot.isNotEmpty) return '$dateStr, $slot';
      final local = bookingDatetime!.toLocal();
      if (local.hour != 0 || local.minute != 0) {
        return DateFormat(dateTimePattern).format(local);
      }
      return dateStr;
    }
    if (slot.isNotEmpty) return slot;
    return 'N/A';
  }

  LockedBookingStatus? lockFor(int statusCode) {
    for (final item in lockedStatuses) {
      if (item.status == statusCode) return item;
    }
    return null;
  }

  bool isStatusLocked(int statusCode) => lockFor(statusCode) != null;

  String get relativeScheduleLabel {
    final slot = formattedTimeSlot;
    final when = _relativeDayLabel();
    if (when != null) {
      if (slot.isNotEmpty) return '$when, $slot';
      return when;
    }
    return formattedSchedule;
  }

  String? _relativeDayLabel() {
    final date = scheduledStartAt ?? bookingDatetime;
    if (date == null) return null;
    final local = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    if (day == today) return 'Today';
    if (day == today.add(const Duration(days: 1))) return 'Tomorrow';
    return null;
  }

  String? get startsInLabel {
    if (!isStatusLocked(BookingStatusHelper.started)) return null;
    final start = scheduledStartAt;
    if (start == null) return null;
    final diff = start.toLocal().difference(DateTime.now());
    if (diff.isNegative) return null;
    if (diff.inDays >= 1) {
      final days = diff.inDays;
      return 'Starts in $days ${days == 1 ? 'day' : 'days'}';
    }
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    if (hours > 0 && minutes > 0) return 'Starts in ${hours}h ${minutes}m';
    if (hours > 0) return 'Starts in ${hours}h';
    if (minutes > 0) return 'Starts in ${minutes}m';
    return 'Starts in less than a minute';
  }

  String get formattedBookedOn {
    if (createdAt == null) return 'N/A';
    return DateFormat('dd/MM/yy hh:mm a').format(createdAt!.toLocal());
  }

  Data copyWithBookingFlow(Map<String, dynamic> json) {
    return Data(
      id: _parseInt(json['id']) ?? id,
      bookingId: _parseString(json['booking_id'] ?? json['bookingId']) ??
          bookingId,
      userId: userId,
      bookingType: bookingType,
      employeeId: employeeId,
      sellerId: sellerId,
      serviceId: serviceId,
      patientName: patientName,
      patientAge: patientAge,
      patientGender: patientGender,
      patientEmail: patientEmail,
      patientMobile: patientMobile,
      houseNumber: houseNumber,
      streetName: streetName,
      locality: locality,
      pincode: pincode,
      area: area,
      landmark: landmark,
      complaint: complaint,
      bookingDatetime: bookingDatetime,
      slotId: slotId,
      bookingTime: bookingTime,
      tillTime: tillTime,
      alternateDatetime: alternateDatetime,
      paidAmount: paidAmount,
      payableAmount: payableAmount,
      isPaid: isPaid,
      couponCode: couponCode,
      couponAmount: couponAmount,
      walletAmount: walletAmount,
      subTotalRaw: subTotalRaw,
      discountAmountRaw: discountAmountRaw,
      taxAmountRaw: taxAmountRaw,
      paymentMethod: paymentMethod,
      transactionId: transactionId,
      googleAddress: googleAddress,
      latitude: latitude,
      longitude: longitude,
      status: json.containsKey('status')
          ? BookingStatusHelper.normalizeCode(json['status'])
          : status,
      statusLabel: _parseString(json['status_label']) ?? statusLabel,
      nextStatuses: json.containsKey('next_statuses')
          ? _parseIntList(json['next_statuses'])
          : nextStatuses,
      lockedStatuses: json.containsKey('locked_statuses')
          ? _parseLockedStatuses(json['locked_statuses'])
          : lockedStatuses,
      scheduledStartAt: json.containsKey('scheduled_start_at')
          ? _parseDateTime(json['scheduled_start_at'])
          : scheduledStartAt,
      onTheWayAt: json.containsKey('on_the_way_at')
          ? _parseDateTime(json['on_the_way_at'])
          : onTheWayAt,
      startedAt: json.containsKey('started_at')
          ? _parseDateTime(json['started_at'])
          : startedAt,
      completedAt: json.containsKey('completed_at')
          ? _parseDateTime(json['completed_at'])
          : completedAt,
      statusUpdateBy: statusUpdateBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
      alternateMobile: alternateMobile,
      city: city,
      state: state,
      images: images,
      serviceName: serviceName,
      serviceThumbnailFullUrl: serviceThumbnailFullUrl,
      bookingDateDisplay: bookingDateDisplay,
      timeSlotDisplay: timeSlotDisplay,
      invoiceUrl: invoiceUrl,
      sellerEarning: sellerEarning,
      adminCommission: adminCommission,
      user: user,
      service: service,
    );
  }

  ServiceOrderSummary get orderSummary {
    final subTotal = ServiceOrderSummaryHelper.amountFrom(subTotalRaw) > 0
        ? ServiceOrderSummaryHelper.amountFrom(subTotalRaw)
        : (service?.unitPrice ?? 0).toDouble();

    return ServiceOrderSummaryHelper.build(
      subTotal: subTotal,
      tax: service?.tax,
      taxType: service?.taxType,
      taxModel: service?.taxModel,
      discount: service?.discount,
      discountType: service?.discountType,
      taxAmountRaw: taxAmountRaw,
      discountAmountRaw: discountAmountRaw,
      coupon: ServiceOrderSummaryHelper.amountFrom(couponAmount),
      wallet: ServiceOrderSummaryHelper.amountFrom(walletAmount),
      paidAmount: paidAmount ?? 0,
    );
  }

  static String _formatClockTime(String? time) {
    if (time == null || time.trim().isEmpty || time == 'null') return '';
    final value = time.trim();
    final lower = value.toLowerCase();
    if (lower.contains('am') || lower.contains('pm')) return value;

    try {
      final parts = value.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        return DateFormat('hh:mm a')
            .format(DateTime(2000, 1, 1, hour, minute));
      }
    } catch (_) {}

    return value;
  }

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: _parseInt(json["id"]),
      bookingId: _parseString(json["booking_id"] ?? json["bookingId"]),
      userId: _parseInt(json["user_id"]),
      bookingType: _parseString(json["booking_type"]),
      employeeId: json["employee_id"],
      sellerId: _parseInt(json["seller_id"]),
      serviceId: _parseInt(json["service_id"]),
      patientName: _parseString(json["patient_name"]),
      patientAge: json["patient_age"],
      patientGender: json["patient_gender"],
      patientEmail: _parseString(json["patient_email"]),
      patientMobile: _parseString(json["patient_mobile"]),
      houseNumber: json["house_number"],
      streetName: json["street_name"],
      locality: json["locality"],
      pincode: _parseInt(json["pincode"]),
      area: json["area"],
      landmark: json["landmark"],
      complaint: _parseString(json["complaint"]),
      bookingDatetime: _parseDateTime(json["booking_datetime"]),
      slotId: _parseInt(json["slot_id"]),
      bookingTime: _parseString(json["booking_time"]),
      tillTime: _parseString(json["till_time"]),
      alternateDatetime: json["alternate_datetime"],
      paidAmount: _parseDouble(json["paid_amount"]),
      payableAmount: _parseDouble(json["payable_amount"]),
      isPaid: _parseInt(json["is_paid"]),
      couponCode: json["coupon_code"],
      couponAmount: _parseString(json["coupon_amount"]),
      walletAmount: _parseString(json["wallet_amount"]),
      subTotalRaw: _parseString(json["sub_total"] ?? json["subtotal"]),
      discountAmountRaw:
          _parseString(json["discount_amount"] ?? json["discount"]),
      taxAmountRaw: _parseString(json["tax_amount"] ?? json["tax"]),
      paymentMethod: _parseString(json["payment_method"]),
      transactionId: _parseString(json["transaction_id"]),
      googleAddress: _parseString(json["google_address"]),
      latitude: _parseString(json["latitude"]),
      longitude: _parseString(json["longitude"]),
      status: BookingStatusHelper.normalizeCode(json["status"]),
      statusLabel: _parseString(json["status_label"]),
      nextStatuses: _parseIntList(json["next_statuses"]),
      lockedStatuses: _parseLockedStatuses(json["locked_statuses"]),
      scheduledStartAt: _parseDateTime(json["scheduled_start_at"]),
      onTheWayAt: _parseDateTime(json["on_the_way_at"]),
      startedAt: _parseDateTime(json["started_at"]),
      completedAt: _parseDateTime(json["completed_at"]),
      statusUpdateBy: json["status_update_by"],
      createdAt: _parseDateTime(json["created_at"]),
      updatedAt: json["updated_at"],
      alternateMobile: _parseString(json["alternate_mobile"]),
      city: _parseString(json["city"]),
      state: _parseString(json["state"]),
      images: _encodeImagesField(json["images"]),
      serviceName: _parseString(json["service_name"] ??
          json["serviceName"] ??
          (json["service"] is String ? json["service"] : null)),
      serviceThumbnailFullUrl: _parseString(json["service_thumbnail_full_url"]),
      bookingDateDisplay: _parseString(json["booking_date_display"]),
      timeSlotDisplay: _parseString(json["time_slot_display"] ??
          json["time_slot"] ??
          json["booking_time_display"]),
      invoiceUrl: _parseString(json["invoice_url"]),
      sellerEarning: _parseDouble(json["seller_earning"]),
      adminCommission: _parseDouble(
          json["admin_commission"] ?? json["commission"] ?? json["adminCommission"]),
      user: json["user"] == null
          ? null
          : User.fromJson(_asStringMap(json["user"])),
      service: _parseService(json),
    );
  }
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString());
}

class Service {
  Service({
    required this.id,
    required this.addedBy,
    required this.userId,
    required this.name,
    required this.slug,
    required this.productType,
    required this.categoryIds,
    required this.categoryId,
    required this.subCategoryId,
    required this.subSubCategoryId,
    required this.brandId,
    required this.unit,
    required this.minQty,
    required this.refundable,
    required this.digitalProductType,
    required this.digitalFileReady,
    required this.images,
    required this.colorImage,
    required this.thumbnail,
    required this.thumbnailFullUrl,
    required this.featured,
    required this.flashDeal,
    required this.videoProvider,
    required this.videoUrl,
    required this.colors,
    required this.variantProduct,
    required this.attributes,
    required this.choiceOptions,
    required this.variation,
    required this.published,
    required this.unitPrice,
    required this.purchasePrice,
    required this.tax,
    required this.taxType,
    required this.taxModel,
    required this.discount,
    required this.discountType,
    required this.currentStock,
    required this.minimumOrderQty,
    required this.details,
    required this.freeShipping,
    required this.attachment,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.featuredStatus,
    required this.metaTitle,
    required this.metaDescription,
    required this.metaImage,
    required this.requestStatus,
    required this.deniedNote,
    required this.shippingCost,
    required this.multiplyQty,
    required this.tempShippingCost,
    required this.isShippingCostUpdated,
    required this.code,
    required this.reviewsCount,
    required this.translations,
    required this.reviews,
  });

  final int? id;
  final String? addedBy;
  final int? userId;
  final String? name;
  final String? slug;
  final String? productType;
  final dynamic categoryIds;
  final String? categoryId;
  final dynamic subCategoryId;
  final dynamic subSubCategoryId;
  final dynamic brandId;
  final dynamic unit;
  final int? minQty;
  final int? refundable;
  final dynamic digitalProductType;
  final dynamic digitalFileReady;
  final String? images;
  final dynamic colorImage;
  final String? thumbnail;
  final String? thumbnailFullUrl;
  final dynamic featured;
  final dynamic flashDeal;
  final String? videoProvider;
  final dynamic videoUrl;
  final dynamic colors;
  final int? variantProduct;
  final dynamic attributes;
  final dynamic choiceOptions;
  final dynamic variation;
  final int? published;
  final double? unitPrice;
  final double? purchasePrice;
  final double? tax;
  final dynamic taxType;
  final String? taxModel;
  final double? discount;
  final String? discountType;
  final dynamic currentStock;
  final int? minimumOrderQty;
  final String? details;
  final int? freeShipping;
  final dynamic attachment;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? status;
  final int? featuredStatus;
  final dynamic metaTitle;
  final dynamic metaDescription;
  final dynamic metaImage;
  final int? requestStatus;
  final dynamic deniedNote;
  final double? shippingCost;
  final dynamic multiplyQty;
  final dynamic tempShippingCost;
  final dynamic isShippingCostUpdated;
  final dynamic code;
  final int? reviewsCount;
  final List<dynamic> translations;
  final List<dynamic> reviews;

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: _parseInt(json["id"]),
      addedBy: json["added_by"],
      userId: _parseInt(json["user_id"]),
      name: json["name"],
      slug: json["slug"],
      productType: json["product_type"],
      categoryIds: json["category_ids"],
      categoryId: json["category_id"],
      subCategoryId: json["sub_category_id"],
      subSubCategoryId: json["sub_sub_category_id"],
      brandId: json["brand_id"],
      unit: json["unit"],
      minQty: _parseInt(json["min_qty"]),
      refundable: _parseInt(json["refundable"]),
      digitalProductType: json["digital_product_type"],
      digitalFileReady: json["digital_file_ready"],
      images: _encodeImagesField(json["images"]),
      colorImage: json["color_image"],
      thumbnail: _readImageField(json["thumbnail"]),
      thumbnailFullUrl: _parseString(json["thumbnail_full_url"]),
      featured: json["featured"],
      flashDeal: json["flash_deal"],
      videoProvider: json["video_provider"],
      videoUrl: json["video_url"],
      colors: json["colors"],
      variantProduct: _parseInt(json["variant_product"]),
      attributes: json["attributes"],
      choiceOptions: json["choice_options"],
      variation: json["variation"],
      published: _parseInt(json["published"]),
      unitPrice: _parseDouble(json["unit_price"]),
      purchasePrice: _parseDouble(json["purchase_price"]),
      tax: _parseDouble(json["tax"]),
      taxType: json["tax_type"],
      taxModel: json["tax_model"],
      discount: _parseDouble(json["discount"]),
      discountType: json["discount_type"],
      currentStock: json["current_stock"],
      minimumOrderQty: _parseInt(json["minimum_order_qty"]),
      details: json["details"],
      freeShipping: _parseInt(json["free_shipping"]),
      attachment: json["attachment"],
      createdAt: DateTime.tryParse(json["created_at"]?.toString() ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"]?.toString() ?? ""),
      status: _parseInt(json["status"]),
      featuredStatus: _parseInt(json["featured_status"]),
      metaTitle: json["meta_title"],
      metaDescription: json["meta_description"],
      metaImage: json["meta_image"],
      requestStatus: _parseInt(json["request_status"]),
      deniedNote: json["denied_note"],
      shippingCost: _parseDouble(json["shipping_cost"]),
      multiplyQty: json["multiply_qty"],
      tempShippingCost: json["temp_shipping_cost"],
      isShippingCostUpdated: json["is_shipping_cost_updated"],
      code: json["code"],
      reviewsCount: _parseInt(json["reviews_count"]),
      translations: json["translations"] == null
          ? []
          : List<dynamic>.from(json["translations"]!.map((x) => x)),
      reviews: json["reviews"] == null
          ? []
          : List<dynamic>.from(json["reviews"]!.map((x) => x)),
    );
  }
}

class User {
  User({
    required this.id,
    required this.name,
    required this.fName,
    required this.lName,
    required this.phone,
    required this.image,
    required this.email,
    required this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.streetAddress,
    required this.age,
    required this.gender,
    required this.country,
    required this.city,
    required this.state,
    required this.zipcode,
    required this.area,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.houseNo,
    required this.apartmentNo,
    required this.cmFirebaseToken,
    required this.isActive,
    required this.paymentCardLastFour,
    required this.paymentCardBrand,
    required this.paymentCardFawryToken,
    required this.loginMedium,
    required this.socialId,
    required this.isPhoneVerified,
    required this.temporaryToken,
    required this.isEmailVerified,
    required this.walletBalance,
    required this.loyaltyPoint,
    required this.loginHitCount,
    required this.isTempBlocked,
    required this.tempBlockTime,
    required this.referralCode,
    required this.friendReferral,
    required this.planStatus,
    required this.planId,
    required this.planExpireDate,
    required this.dailyBonusAmount,
    required this.referralBonus,
    required this.repurchaseWallet,
    required this.withdrawalWallet,
    required this.isFrenchise,
    required this.fundWallet,
  });

  final int? id;
  final dynamic name;
  final String? fName;
  final String? lName;
  final String? phone;
  final String? image;
  final String? email;
  final dynamic emailVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic streetAddress;
  final dynamic age;
  final dynamic gender;
  final dynamic country;
  final String? city;
  final String? state;
  final String? zipcode;
  final String? area;
  final String? address;
  final String? latitude;
  final String? longitude;
  final dynamic houseNo;
  final dynamic apartmentNo;
  final String? cmFirebaseToken;
  final int? isActive;
  final dynamic paymentCardLastFour;
  final dynamic paymentCardBrand;
  final dynamic paymentCardFawryToken;
  final dynamic loginMedium;
  final dynamic socialId;
  final int? isPhoneVerified;
  final String? temporaryToken;
  final int? isEmailVerified;
  final double? walletBalance;
  final dynamic loyaltyPoint;
  final int? loginHitCount;
  final int? isTempBlocked;
  final dynamic tempBlockTime;
  final String? referralCode;
  final String? friendReferral;
  final int? planStatus;
  final dynamic planId;
  final dynamic planExpireDate;
  final double? dailyBonusAmount;
  final dynamic referralBonus;
  final double? repurchaseWallet;
  final double? withdrawalWallet;
  final int? isFrenchise;
  final double? fundWallet;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: _parseInt(json["id"]),
      name: json["name"],
      fName: json["f_name"],
      lName: json["l_name"],
      phone: json["phone"],
      image: json["image"],
      email: json["email"],
      emailVerifiedAt: json["email_verified_at"],
      createdAt: DateTime.tryParse(json["created_at"]?.toString() ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"]?.toString() ?? ""),
      streetAddress: json["street_address"],
      age: json["age"],
      gender: json["gender"],
      country: json["country"],
      city: json["city"],
      state: json["state"],
      zipcode: json["zipcode"],
      area: json["area"],
      address: json["address"],
      latitude: json["latitude"],
      longitude: json["longitude"],
      houseNo: json["house_no"],
      apartmentNo: json["apartment_no"],
      cmFirebaseToken: json["cm_firebase_token"],
      isActive: _parseInt(json["is_active"]),
      paymentCardLastFour: json["payment_card_last_four"],
      paymentCardBrand: json["payment_card_brand"],
      paymentCardFawryToken: json["payment_card_fawry_token"],
      loginMedium: json["login_medium"],
      socialId: json["social_id"],
      isPhoneVerified: _parseInt(json["is_phone_verified"]),
      temporaryToken: json["temporary_token"],
      isEmailVerified: _parseInt(json["is_email_verified"]),
      walletBalance: _parseDouble(json["wallet_balance"]),
      loyaltyPoint: json["loyalty_point"],
      loginHitCount: _parseInt(json["login_hit_count"]),
      isTempBlocked: _parseInt(json["is_temp_blocked"]),
      tempBlockTime: json["temp_block_time"],
      referralCode: json["referral_code"],
      friendReferral: json["friend_referral"],
      planStatus: _parseInt(json["plan_status"]),
      planId: json["plan_id"],
      planExpireDate: json["plan_expire_date"],
      dailyBonusAmount: _parseDouble(json["daily_bonus_amount"]),
      referralBonus: json["referral_bonus"],
      repurchaseWallet: _parseDouble(json["repurchase_wallet"]),
      withdrawalWallet: _parseDouble(json["withdrawal_wallet"]),
      isFrenchise: _parseInt(json["is_frenchise"]),
      fundWallet: _parseDouble(json["fund_wallet"]),
    );
  }
}
