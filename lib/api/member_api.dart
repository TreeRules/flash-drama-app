import '../core/network/dio_client.dart';
import '../models/member_plan_model.dart';
import '../utils/json_reader.dart';
import 'api_paths.dart';

class MemberApi {
  MemberApi._();

  static Future<List<MemberPlanModel>> fetchPlans() {
    return DioClient.instance.get<List<MemberPlanModel>>(
      ApiPaths.memberPlans,
      queryParameters: const {'platform': 'APP'},
      decoder: parsePlans,
      showLoading: false,
      showError: false,
    );
  }

  static List<MemberPlanModel> parsePlans(dynamic data) {
    final plans = _readPlanList(data)
        .map(MemberPlanModel.fromJson)
        .where((plan) => plan.id > 0 && plan.durationDays > 0)
        .toList();
    plans.sort((a, b) {
      final byWeight = b.sortWeight.compareTo(a.sortWeight);
      if (byWeight != 0) {
        return byWeight;
      }
      return a.priceCent.compareTo(b.priceCent);
    });
    return plans;
  }

  static List<dynamic> _readPlanList(dynamic data) {
    if (data is List) {
      return data;
    }
    final json = JsonReader.mapOf(data);
    final picked = JsonReader.pick(json, const [
      'list',
      'records',
      'items',
      'rows',
      'plans',
      'memberPlans',
      'data',
    ]);
    if (picked is List) {
      return picked;
    }
    if (picked != null) {
      return _readPlanList(picked);
    }
    return const [];
  }
}
