import 'package:equatable/equatable.dart';

class CustomerPoints extends Equatable {
  final int customerId;
  
  // Puntos de impresión (visualizaciones)
  final int principalImpressionPoints;
  final int affiliateImpressionPoints;
  final int totalImpressionPoints;
  
  // Puntos de clicks
  final int principalClickPoints;
  final int affiliateClickPoints;
  final int totalClickPoints;
  
  // Total de puntos
  final int totalPoints;
  
  // Dólares ganados
  final double principalDollars;
  final double affiliateDollars;
  final double totalDollars;
  
  // Métricas de actividad
  final int secondsWatched;
  final List<String> adsWatched;
  final List<String> adsClicked;
  final List<String> adsLiked;
  
  // Afiliados y periodo de facturación
  final List<int>? affiliatesArray;
  final String billingStart;
  final String billingEnd;

  const CustomerPoints({
    required this.customerId,
    required this.principalImpressionPoints,
    required this.affiliateImpressionPoints,
    required this.totalImpressionPoints,
    required this.principalClickPoints,
    required this.affiliateClickPoints,
    required this.totalClickPoints,
    required this.totalPoints,
    required this.principalDollars,
    required this.affiliateDollars,
    required this.totalDollars,
    required this.secondsWatched,
    required this.adsWatched,
    required this.adsClicked,
    required this.adsLiked,
    required this.billingStart,
    required this.billingEnd,
    this.affiliatesArray,
  });

  // Getters de compatibilidad para código existente
  int get principalPoints => principalImpressionPoints + principalClickPoints;
  int get affiliatePoints => affiliateImpressionPoints + affiliateClickPoints;
  int get totalPointsEarned => totalPoints;

  @override
  List<Object?> get props => [
    customerId,
    principalImpressionPoints,
    affiliateImpressionPoints,
    totalImpressionPoints,
    principalClickPoints,
    affiliateClickPoints,
    totalClickPoints,
    totalPoints,
    principalDollars,
    affiliateDollars,
    totalDollars,
    secondsWatched,
    adsWatched,
    adsClicked,
    adsLiked,
    affiliatesArray,
    billingStart,
    billingEnd,
  ];
}
