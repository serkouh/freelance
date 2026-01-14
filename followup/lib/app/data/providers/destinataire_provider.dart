import 'package:get/get.dart';

import '../models/destinataire_model.dart';

class DestinataireProvider extends GetConnect {
  
  @override
  void onInit() {
    httpClient.baseUrl = 'YOUR-API-URL';
    httpClient.defaultDecoder = (map) {
      if (map is Map<String, dynamic>) return Destinataire.fromJson(map);
      if (map is List) return map.map((item) => Destinataire.fromJson(item)).toList();
    };
  }

  Future<Destinataire?> getDestinataire(int id) async {
    final response = await get('destinataire/$id');
    return response.body;
  }

  Future<Response<Destinataire>> postDestinataire(Destinataire destinataire) async => await post('destinataire', destinataire);
  Future<Response> deleteDestinataire(int id) async => await delete('destinataire/$id');
}
