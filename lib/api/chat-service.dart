import 'package:dio/dio.dart';
import '../main.dart';

class ApiService {
  final String _baseUrl = "http://localhost:8000";

  final Dio _dio = Dio();

  Future<Map<String, dynamic>> sendMessage(
    String message,
    List<ChatMessage> history,
  ) async {
    try {
      final historyPayload = history
          .map((msg) => {'role': msg.role, 'content': msg.text})
          .toList();

      final response = await _dio.post(
        "$_baseUrl/api/chat",
        data: {"message": message, "history": historyPayload},
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception("Error: No se pudo conectar al servidor.");
      }
    } catch (e) {
      print("Error en la llamada a la API: $e");
      throw Exception("Error: Ocurrió un problema de conexión.");
    }
  }
}
