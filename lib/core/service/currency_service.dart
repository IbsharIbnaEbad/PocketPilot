import 'package:http/http.dart' as http;
import 'dart:convert';

class CurrencyService {
  static const String apiUrl = 'https://api.exchangerate-api.com/v4/latest/USD';

  static Future<double> convert(double amount, String from, String to) async {
    if (from == to) return amount;
    final response = await http.get(Uri.parse('$apiUrl?base=$from'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return amount * (data['rates'][to] as double);
    }
    return amount;  // Fallback
  }
}