import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:TheatreTime/models/function.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _url = 'https://api.themoviedb.org/3/movie/popular?page=1';

/// Runs [body] with every top-level `http` call answered by [handler].
Future<T> _withServer<T>(
        Future<T> Function() body, MockClientHandler handler) =>
    http.runWithClient(body, () => MockClient(handler));

/// Answers every request with [json] and records the requested URLs.
MockClientHandler _json(Object json, {List<Uri>? log, int status = 200}) =>
    (request) async {
      log?.add(request.url);
      return http.Response(jsonEncode(json), status,
          headers: {'content-type': 'application/json'});
    };

Map<String, dynamic> _movie(int id) => {
      'id': id,
      'title': 'Movie $id',
      'genre_ids': [18],
    };

void main() {
  group('fetchMovies', () {
    test('GETs the URL it is given and parses the results', () async {
      final log = <Uri>[];
      final movies = await _withServer(
          () => fetchMovies(_url),
          _json({
            'page': 1,
            'results': [_movie(1), _movie(2)]
          }, log: log));

      expect(log, [Uri.parse(_url)]);
      expect(movies.map((m) => m.title), ['Movie 1', 'Movie 2']);
    });

    test('returns an empty list for a TMDB error body', () async {
      final movies = await _withServer(
          () => fetchMovies(_url),
          _json({'status_code': 7, 'status_message': 'Invalid API key'},
              status: 401));

      expect(movies, isEmpty);
    });

    test('fails with a FormatException when the network is down', () async {
      await expectLater(
          _withServer(() => fetchMovies(_url),
              (_) async => throw const SocketException('offline')),
          throwsFormatException);
    });

    test('gives up after the request timeout', () {
      fakeAsync((async) {
        Object? error;
        final never = Completer<http.Response>();
        _withServer(() => fetchMovies(_url), (_) => never.future)
            .then<void>((_) {}, onError: (Object e) => error = e);

        async.elapse(requestTimeout - const Duration(milliseconds: 1));
        expect(error, isNull);

        async.elapse(const Duration(milliseconds: 2));
        expect(error, isA<FormatException>());
      });
    });
  });

  group('list fetchers', () {
    test('fetchTV parses TV results', () async {
      final shows = await _withServer(
          () => fetchTV(_url),
          _json({
            'results': [
              {'id': 1399, 'name': 'Game of Thrones', 'genre_ids': [18]}
            ]
          }));

      expect(shows.single.name, 'Game of Thrones');
    });

    test('fetchGenre parses genres', () async {
      final genres = await _withServer(
          () => fetchGenre(_url),
          _json({
            'genres': [
              {'id': 28, 'name': 'Action'}
            ]
          }));

      expect(genres.single.genreName, 'Action');
    });

    test('fetchPerson parses people', () async {
      final people = await _withServer(
          () => fetchPerson(_url),
          _json({
            'results': [
              {'id': 287, 'name': 'Brad Pitt'}
            ]
          }));

      expect(people.single.name, 'Brad Pitt');
    });

    test('fetchCollectionMovies parses the collection parts', () async {
      final movies = await _withServer(
          () => fetchCollectionMovies(_url),
          _json({
            'parts': [_movie(11), _movie(12)]
          }));

      expect(movies.map((m) => m.id), [11, 12]);
    });

    test('fetchPersonMovies and fetchPersonTV merge cast and crew', () async {
      final movies = await _withServer(
          () => fetchPersonMovies(_url),
          _json({
            'cast': [_movie(1)],
            'crew': [_movie(2)]
          }));
      final shows = await _withServer(
          () => fetchPersonTV(_url),
          _json({
            'cast': [
              {'id': 3, 'genre_ids': []}
            ],
            'crew': [
              {'id': 4, 'genre_ids': []}
            ]
          }));

      expect(movies.map((m) => m.id), [1, 2]);
      expect(shows.map((s) => s.id), [3, 4]);
    });

    test('list fetchers return an empty list when the key is missing',
        () async {
      final empty = _json({});

      expect(await _withServer(() => fetchTV(_url), empty), isEmpty);
      expect(await _withServer(() => fetchGenre(_url), empty), isEmpty);
      expect(await _withServer(() => fetchPerson(_url), empty), isEmpty);
      expect(
          await _withServer(() => fetchCollectionMovies(_url), empty), isEmpty);
      expect(await _withServer(() => fetchPersonMovies(_url), empty), isEmpty);
      expect(await _withServer(() => fetchPersonTV(_url), empty), isEmpty);
    });
  });

  group('detail fetchers', () {
    test('fetchMovieDetails', () async {
      final details = await _withServer(
          () => fetchMovieDetails(_url),
          _json({'id': 550, 'runtime': 139, 'imdb_id': 'tt0137523'}));

      expect(details.runtime, 139);
      expect(details.imdbId, 'tt0137523');
    });

    test('fetchTVDetails', () async {
      final details = await _withServer(() => fetchTVDetails(_url),
          _json({'id': 1399, 'number_of_seasons': 8}));

      expect(details.numberOfSeasons, 8);
    });

    test('fetchPersonDetails', () async {
      final person = await _withServer(() => fetchPersonDetails(_url),
          _json({'id': 287, 'name': 'Brad Pitt'}));

      expect(person.name, 'Brad Pitt');
    });

    test('fetchCredits', () async {
      final credits = await _withServer(
          () => fetchCredits(_url),
          _json({
            'cast': [
              {'id': 819, 'name': 'Edward Norton'}
            ]
          }));

      expect(credits.cast!.single.name, 'Edward Norton');
    });

    test('fetchImages and fetchPersonImages', () async {
      final images = await _withServer(
          () => fetchImages(_url),
          _json({
            'posters': [
              {'file_path': '/p.jpg'}
            ]
          }));
      final personImages = await _withServer(
          () => fetchPersonImages(_url),
          _json({
            'profiles': [
              {'file_path': '/f.jpg'}
            ]
          }));

      expect(images.poster!.single.posterPath, '/p.jpg');
      expect(personImages.profile!.single.filePath, '/f.jpg');
    });

    test('fetchVideos', () async {
      final videos = await _withServer(
          () => fetchVideos(_url),
          _json({
            'results': [
              {'name': 'Trailer', 'key': 'abc'}
            ]
          }));

      expect(videos.result!.single.videoLink, 'abc');
    });

    test('fetchWatchProviders', () async {
      final providers = await _withServer(
          () => fetchWatchProviders(_url),
          _json({
            'results': {
              'US': {
                'flatrate': [
                  {'provider_id': 8, 'provider_name': 'Netflix'}
                ]
              }
            }
          }));

      expect(providers.flatRate!.single.providerName, 'Netflix');
    });

    test('fetchSocialLinks', () async {
      final links = await _withServer(() => fetchSocialLinks(_url),
          _json({'imdb_id': 'tt0137523', 'twitter_id': 'fightclub'}));

      expect(links.imdbId, 'tt0137523');
      expect(links.twitterUsername, 'fightclub');
    });

    test('fetchBelongsToCollection and fetchCollectionDetails', () async {
      final collection = await _withServer(
          () => fetchBelongsToCollection(_url),
          _json({
            'belongs_to_collection': {'id': 10, 'name': 'Saga'}
          }));
      final details = await _withServer(() => fetchCollectionDetails(_url),
          _json({'overview': 'A saga'}));

      expect(collection.name, 'Saga');
      expect(details.overview, 'A saga');
    });

    test('checkForUpdate', () async {
      final update = await _withServer(
          () => checkForUpdate('https://example.com/update.json'),
          _json({'versionnumber': '2.0.0', 'changelog': 'New'}));

      expect(update.versionNumber, '2.0.0');
      expect(update.changeLog, 'New');
    });
  });
}
