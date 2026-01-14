import 'dart:convert';
import 'package:spabuisiness/src/services/http-client.dart';

class StatisticsService {
  Future<Map> getResourcesStatisticsData() async {
    try {
      final response =
          await SPAHttpClient().post('/dashboard', includeUserIdInBody: true);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      }
    } catch (error) {
      print('Error: $error');
    }
    return {'status': false};
  }
}
