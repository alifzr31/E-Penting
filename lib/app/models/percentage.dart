// To parse this JSON data, do
//
//     final percentage = percentageFromJson(jsonString);


import 'package:equatable/equatable.dart';

Percentage percentageFromJson(dynamic data) => Percentage.fromJson(data);

List<Percentage> listPercentageFromJson(dynamic data) =>
    data.map<Percentage>((x) => Percentage.fromJson(x)).toList();

class Percentage extends Equatable {
  final String? jenisKelamin;
  final int? total;
  final double? percent;

  const Percentage({this.jenisKelamin, this.total, this.percent});

  @override
  List<Object?> get props => [jenisKelamin, total, percent];

  factory Percentage.fromJson(Map<String, dynamic> json) => Percentage(
    jenisKelamin: json["jenis_kelamin"],
    total: json["total"],
    percent: json["percentage"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "jenis_kelamin": jenisKelamin,
    "total": total,
    "percentage": percent,
  };
}
