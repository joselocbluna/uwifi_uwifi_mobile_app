import '../../domain/entities/customer_points.dart';

class CustomerPointsModel extends CustomerPoints {
  const CustomerPointsModel({
    required super.customerId,
    required super.principalImpressionPoints,
    required super.affiliateImpressionPoints,
    required super.totalImpressionPoints,
    required super.principalClickPoints,
    required super.affiliateClickPoints,
    required super.totalClickPoints,
    required super.totalPoints,
    required super.principalDollars,
    required super.affiliateDollars,
    required super.totalDollars,
    required super.secondsWatched,
    required super.adsWatched,
    required super.adsClicked,
    required super.adsLiked,
    required super.billingStart,
    required super.billingEnd,
    super.affiliatesArray,
  });

  factory CustomerPointsModel.fromJson(Map<String, dynamic> json) {
    return CustomerPointsModel(
      customerId: json['customer_id'] as int,
      principalImpressionPoints: json['principal_impression_points'] as int,
      affiliateImpressionPoints: json['affiliate_impression_points'] as int,
      totalImpressionPoints: json['total_impression_points'] as int,
      principalClickPoints: json['principal_click_points'] as int,
      affiliateClickPoints: json['affiliate_click_points'] as int,
      totalClickPoints: json['total_click_points'] as int,
      totalPoints: json['total_points'] as int,
      principalDollars: (json['principal_dollars'] as num).toDouble(),
      affiliateDollars: (json['affiliate_dollars'] as num).toDouble(),
      totalDollars: (json['total_dollars'] as num).toDouble(),
      secondsWatched: json['seconds_watched'] as int,
      adsWatched: List<String>.from(json['ads_watched'] as List),
      adsClicked: List<String>.from(json['ads_clicked'] as List),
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
      'principal_impression_points': principalImpressionPoints,
      'affiliate_impression_points': affiliateImpressionPoints,
      'total_impression_points': totalImpressionPoints,
      'principal_click_points': principalClickPoints,
      'affiliate_click_points': affiliateClickPoints,
      'total_click_points': totalClickPoints,
      'total_points': totalPoints,
      'principal_dollars': principalDollars,
      'affiliate_dollars': affiliateDollars,
      'total_dollars': totalDollars,
      'seconds_watched': secondsWatched,
      'ads_watched': adsWatched,
      'ads_clicked': adsClicked,
      'ads_liked': adsLiked,
      'affiliates_array': affiliatesArray,
      'billing_start': billingStart,
      'billing_end': billingEnd,
    };
  }
}
