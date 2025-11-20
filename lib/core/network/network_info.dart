import 'package:http/http.dart' as http;

class NetworkInfo {
  final http.Client client;

  NetworkInfo(this.client);

  Future<bool> get isConnected async {
    try {
      final response = await client.get(Uri.parse('https://www.google.com'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
