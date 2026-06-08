class SellerPageModel {
  final String? title;
  final String? content;

  SellerPageModel({this.title, this.content});

  factory SellerPageModel.fromJson(Map<String, dynamic> json) {
    return SellerPageModel(
      title: json['title']?.toString(),
      content: json['content']?.toString(),
    );
  }

  static SellerPageModel? parse(dynamic data) {
    if (data == null) return null;
    if (data is! Map) return null;

    final map = Map<String, dynamic>.from(data);
    if (map['data'] is Map) {
      return SellerPageModel.fromJson(Map<String, dynamic>.from(map['data']));
    }
    if (map.containsKey('title') || map.containsKey('content')) {
      return SellerPageModel.fromJson(map);
    }
    return null;
  }
}
