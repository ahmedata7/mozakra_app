import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CsRegulationService {
  final Dio _apiDio = Dio(
    BaseOptions(
      baseUrl: 'https://mozakra-production.up.railway.app/api/list',
      validateStatus: (status) => true,
    ),
  );

  Future<Uint8List> fetchRegulationPdfBytes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('User not authenticated');
    }

    // 1️⃣ Call YOUR API (with baseUrl)
    final apiResponse = await _apiDio.get(
      'https://mozakra-production.up.railway.app/api/list',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );

    if (apiResponse.statusCode != 200) {
      throw Exception('API Error: ${apiResponse.statusCode}');
    }

    final data = apiResponse.data as Map<String, dynamic>;
    final List lists = data['lists'];

    final regulation = lists.firstWhere(
          (e) => e['name'].toString().toLowerCase().contains('regulation'),
      orElse: () => throw Exception('Regulation not found'),
    );

    final String pdfUrl = regulation['pdfUrl'];

    // 2️⃣ Download PDF from Cloudinary (NO baseUrl هنا)
    final Dio fileDio = Dio();

    final pdfResponse = await fileDio.get<List<int>>(
      pdfUrl,
      options: Options(responseType: ResponseType.bytes),
    );

    return Uint8List.fromList(pdfResponse.data!);
  }
}
