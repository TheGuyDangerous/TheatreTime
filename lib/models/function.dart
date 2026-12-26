import 'dart:convert';

import 'package:theatretime/models/update.dart';
import 'package:http/http.dart' as http;

import '/models/credits.dart';
import '/models/genres.dart';
import '/models/images.dart';
import '/models/movie.dart';
import '/models/person.dart';
import '/models/tv.dart';
import '/models/videos.dart';
import '/models/watch_providers.dart';

const Duration requestTimeout = Duration(seconds: 10);

Future<Map<String, dynamic>> _getJson(String api) async {
  final res = await http
      .get(Uri.parse(api))
      .timeout(requestTimeout, onTimeout: () => http.Response('Error', 408))
      .onError((error, stackTrace) => http.Response('Error', 408));
  return jsonDecode(res.body) as Map<String, dynamic>;
}

Future<List<Movie>> fetchMovies(String api) async =>
    MovieList.fromJson(await _getJson(api)).movies ?? [];

Future<List<Movie>> fetchCollectionMovies(String api) async =>
    CollectionMovieList.fromJson(await _getJson(api)).movies ?? [];

Future<CollectionDetails> fetchCollectionDetails(String api) async =>
    CollectionDetails.fromJson(await _getJson(api));

Future<List<Movie>> fetchPersonMovies(String api) async =>
    PersonMoviesList.fromJson(await _getJson(api)).movies ?? [];

Future<Images> fetchImages(String api) async =>
    Images.fromJson(await _getJson(api));

Future<PersonImages> fetchPersonImages(String api) async =>
    PersonImages.fromJson(await _getJson(api));

Future<Videos> fetchVideos(String api) async =>
    Videos.fromJson(await _getJson(api));

Future<Credits> fetchCredits(String api) async =>
    Credits.fromJson(await _getJson(api));

Future<List<Person>> fetchPerson(String api) async =>
    PersonList.fromJson(await _getJson(api)).person ?? [];

Future<List<Genres>> fetchGenre(String api) async =>
    GenreList.fromJson(await _getJson(api)).genre ?? [];

Future<ExternalLinks> fetchSocialLinks(String api) async =>
    ExternalLinks.fromJson(await _getJson(api));

Future<BelongsToCollection> fetchBelongsToCollection(String api) async =>
    BelongsToCollection.fromJson(await _getJson(api));

Future<MovieDetails> fetchMovieDetails(String api) async =>
    MovieDetails.fromJson(await _getJson(api));

Future<PersonDetails> fetchPersonDetails(String api) async =>
    PersonDetails.fromJson(await _getJson(api));

Future<WatchProviders> fetchWatchProviders(String api) async =>
    WatchProviders.fromJson(await _getJson(api));

Future<List<TV>> fetchTV(String api) async =>
    TVList.fromJson(await _getJson(api)).tvSeries ?? [];

Future<TVDetails> fetchTVDetails(String api) async =>
    TVDetails.fromJson(await _getJson(api));

Future<List<TV>> fetchPersonTV(String api) async =>
    PersonTVList.fromJson(await _getJson(api)).tv ?? [];

Future<UpdateChecker> checkForUpdate(String api) async =>
    UpdateChecker.fromJson(await _getJson(api));
