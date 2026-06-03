import '../utils/json_reader.dart';

class MemberPlanModel {
  const MemberPlanModel({
    this.id = 0,
    this.name = '',
    this.memberLevel = 0,
    this.durationDays = 0,
    this.priceCent = 0,
    this.adFree = false,
    this.benefitJson = '',
    this.platform = '',
    this.sortWeight = 0,
  });

  final int id;
  final String name;
  final int memberLevel;
  final int durationDays;
  final int priceCent;
  final bool adFree;
  final String benefitJson;
  final String platform;
  final int sortWeight;

  String get displayName => name.trim().isEmpty ? 'VIP' : name.trim();

  String get priceText {
    final amount = priceCent / 100;
    final amountText = amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '\u00A5$amountText';
  }

  factory MemberPlanModel.fromJson(dynamic value) {
    final json = JsonReader.mapOf(value);
    return MemberPlanModel(
      id: JsonReader.intValue(json, const ['id', 'planId', 'plan_id']),
      name: JsonReader.string(json, const ['name', 'planName', 'plan_name']),
      memberLevel: JsonReader.intValue(json, const [
        'memberLevel',
        'member_level',
        'level',
      ]),
      durationDays: JsonReader.intValue(json, const [
        'durationDays',
        'duration_days',
        'days',
      ]),
      priceCent: JsonReader.intValue(json, const [
        'priceCent',
        'price_cent',
        'price',
      ]),
      adFree: JsonReader.boolValue(json, const [
        'adFree',
        'ad_free',
      ]),
      benefitJson: JsonReader.string(json, const [
        'benefitJson',
        'benefit_json',
      ]),
      platform: JsonReader.string(json, const ['platform']),
      sortWeight: JsonReader.intValue(json, const [
        'sortWeight',
        'sort_weight',
      ]),
    );
  }
}
