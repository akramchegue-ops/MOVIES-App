import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class TmdbService {
  static const String token =
  String.fromEnvironment('TMDB_TOKEN');

  static Future<Map<String, dynamic>> request(
      String path,
      Map<String, String> params,
      ) async {

    if (token.isEmpty) {
      throw Exception('Token TMDB manquant');
    }

    final uri = Uri.https(
      'api.themoviedb.org',
      '/3$path',
      params,
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur TMDB : ${response.statusCode}',
      );
    }

    return jsonDecode(response.body)
    as Map<String, dynamic>;
  }

  // RECUPERATION DES FILMS

  static Future<Map<String, dynamic>> getMovies({
    int page = 1,
    String query = '',
    int? genreId,
    bool topRated = false,
  }) {

    final params = {
      'language': 'fr-FR',
      'page': '$page',
      'include_adult': 'false',
    };

    if (query.trim().isNotEmpty) {
      return request('/search/movie', {
        ...params,
        'query': query.trim(),
      });
    }

    if (topRated && genreId == null) {
      return request('/movie/top_rated', params);
    }

    return request('/discover/movie', {
      ...params,

      'include_video': 'false',

      'sort_by': topRated
          ? 'vote_average.desc'
          : 'popularity.desc',

      if (topRated)
        'vote_count.gte': '200',

      if (genreId != null)
        'with_genres': '$genreId',
    });
  }

  // RECUPERATION DES GENRES

  static Future<List<MovieGenre>> getGenres() async {
    final data = await request(
      '/genre/movie/list',
      {'language': 'fr-FR'},
    );

    final List genres = data['genres'] ?? [];

    return genres.map((json) {
      return MovieGenre.fromJson(
        Map<String, dynamic>.from(json),
      );
    }).toList();
  }

  // FILMS LES MIEUX NOTES

  static Future<List<Movie>> getTopRated() async {
    final data = await getMovies(topRated: true);

    final List results = data['results'] ?? [];

    return results.map((json) {
      return Movie.fromJson(
        Map<String, dynamic>.from(json),
      );
    }).toList();
  }

  // DETAILS

  static Future<Map<String, dynamic>> getMovieDetails(
      int id,
      ) {
    return request('/movie/$id', {
      'language': 'fr-FR',
    });
  }
}