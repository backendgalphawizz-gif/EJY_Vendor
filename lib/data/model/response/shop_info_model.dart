class ShopModel {
  int? id;
  String? name;
  String? address;
  String? contact;
  String? image;
  String? createdAt;
  String? updatedAt;
  String? banner;
  String? bottomBanner;
  double? ratting;
  int? rattingCount;
  int? temporaryClose;
  String? vacationEndDate;
  String? vacationStartDate;
  int? vacationStatus;



  ShopModel(
      {this.id,
        this.name,
        this.address,
        this.contact,
        this.image,
        this.createdAt,
        this.updatedAt,
        this.banner,
        this.bottomBanner,
        this.ratting,
        this.rattingCount,
        this.temporaryClose,
        this.vacationEndDate,
        this.vacationStartDate,
        this.vacationStatus
      });

  ShopModel.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    name = _asString(json['name']);
    address = _asString(json['address']);
    contact = _asString(json['contact']);
    image = _asString(json['image']);
    createdAt = _asString(json['created_at']);
    updatedAt = _asString(json['updated_at']);
    banner = _asString(json['banner']);
    bottomBanner = _asString(json['bottom_banner']);
    ratting = _asDouble(json['rating']) ?? 0;
    rattingCount = _asInt(json['rating_count']) ?? 0;
    temporaryClose = _asInt(json['temporary_close']) ?? 0;
    vacationEndDate = _asString(json['vacation_end_date']);
    vacationStartDate = _asString(json['vacation_start_date']);
    vacationStatus = _asInt(json['vacation_status']) ?? 0;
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
    data['name'] = name;
    data['address'] = address;
    data['contact'] = contact;
    data['image'] = image;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['banner'] = banner;
    data['rating'] = ratting;
    data['rating_count'] = rattingCount;
    data['temporary_close'] = temporaryClose;
    data['vacation_end_date'] = vacationEndDate;
    data['vacation_start_date'] = vacationStartDate;
    data['vacation_status'] = vacationStatus;

    return data;
  }
}
