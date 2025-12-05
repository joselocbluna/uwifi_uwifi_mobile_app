import '../../domain/entities/customer_points.dart';

class CustomerPointsModel extends CustomerPoints {
  const CustomerPointsModel({
    required super.customerId,
    required super.principalPoints,
    required super.affiliatePoints,
    required super.totalPointsEarned,
    required super.secondsWatched,
    required super.adsWatched,
    required super.adsLiked,
    required super.billingStart,
    required super.billingEnd,
    super.affiliatesArray,
  });

  factory CustomerPointsModel.fromJson(Map<String, dynamic> json) {
    return CustomerPointsModel(
      customerId: json['customer_id'] as int,
      principalPoints: json['principal_points'] as int,
      affiliatePoints: json['affiliate_points'] as int,
      totalPointsEarned: json['total_points_earned'] as int,
      secondsWatched: json['seconds_watched'] as int,
      adsWatched: List<String>.from(json['ads_watched'] as List),
      adsLiked: List<String>.from(json['ads_liked'] as List),
      affiliatesArray: json['affiliates_array'] != null
          ? List<int>.from(json['affiliates_array'] as List)
          : null,
      billingStart: json['billing_start'] as String,
      billingEnd: json['billing_end'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'principal_points': principalPoints,
      'affiliate_points': affiliatePoints,
      'total_points_earned': totalPointsEarned,
      'seconds_watched': secondsWatched,
      'ads_watched': adsWatched,
      'ads_liked': adsLiked,
      'affiliates_array': affiliatesArray,
      'billing_start': billingStart,
      'billing_end': billingEnd,
    };
  }
}
