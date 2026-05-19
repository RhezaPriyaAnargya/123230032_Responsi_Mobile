import 'dart:convert';
import 'package:_123230032_responsi_mobile/models/game_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://www.freetogame.com/api';

  // Fetch daftar shows untuk Home Page, me-return List of ShowModel
  Future<List<GameModel>> fetchShows() async {
    final response = await http.get(Uri.parse('$baseUrl/games'));
    
    if (response.statusCode == 200) {
      List<dynamic> body = json.decode(response.body);
      // Mapping setiap item JSON menjadi GameModel
      return body.map((dynamic item) => GameModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat data shows');
    }
  }

  // Fetch detail show, me-return sebuah GameModel tunggal
  Future<GameModel> fetchShowDetail(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/game?id=$id'));
    
    if (response.statusCode == 200) {
      return GameModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal memuat detail show');
    }
  }
}