
import 'dart:convert';

class BalanceModel {
  bool? status;
  String? balance;
  String? currency;

  BalanceModel({this.status, this.balance, this.currency});

  factory BalanceModel.fromRawJson(String str) =>
      BalanceModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BalanceModel.fromJson(Map<String, dynamic> json) => BalanceModel(
    status: json["status"],
    balance: json["balance"],
    currency: json["currency"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "balance": balance,
    "currency": currency,
  };
}
