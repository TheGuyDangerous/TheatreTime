import 'package:theatretime/api/endpoints.dart';
import 'package:theatretime/constants/api_constants.dart';
import 'package:flutter_test/flutter_test.dart';

/// Replaces the API key so a failing expectation never prints it.
String _redact(String url) => url.replaceAll(TMDB_API_KEY, '<key>');

void main() {
  group('Endpoints', () {
    test('every URL targets TMDB v3 and carries the API key', () {
      final urls = <String>[
        Endpoints.discoverMoviesUrl(1),
        Endpoints.nowPlayingMoviesUrl(1),
        Endpoints.topRatedUrl(1),
        Endpoints.popularMoviesUrl(1),
        Endpoints.trendingMoviesUrl(1, false),
        Endpoints.upcomingMoviesUrl(1),
        Endpoints.movieDetailsUrl(550),
        Endpoints.movieGenresUrl(),
        Endpoints.tvGenresUrl(),
        Endpoints.getCreditsUrl(550),
        Endpoints.getImages(550),
        Endpoints.getVideos(550),
        Endpoints.tvDetailsUrl(1399),
        Endpoints.getSeasonDetails(1399, 1),
        Endpoints.getEpisodeCredits(1399, 1, 1),
        Endpoints.getCollectionDetails(10),
        Endpoints.getPerson(287),
        Endpoints.movieSearchUrl('dune', false),
        Endpoints.tvSearchUrl('dune', false),
        Endpoints.personSearchUrl('dune', false),
      ];

      for (final url in urls) {
        final uri = Uri.parse(url);
        expect(uri.scheme, 'https', reason: _redact(url));
        expect(uri.host, 'api.themoviedb.org', reason: _redact(url));
        expect(uri.path, startsWith('/3/'), reason: _redact(url));
        expect(uri.queryParameters['api_key'] == TMDB_API_KEY, isTrue,
            reason: 'api_key missing from ${_redact(url)}');
      }
    });

    test('builds movie list URLs with the page', () {
      expect(
          _redact(Endpoints.popularMoviesUrl(3)),
          'https://api.themoviedb.org/3/movie/popular'
          '?api_key=<key>&page=3');
      expect(
          _redact(Endpoints.topRatedUrl(2)),
          'https://api.themoviedb.org/3/movie/top_rated'
          '?api_key=<key>&page=2&region=US');
    });

    test('builds detail URLs from the id', () {
      expect(_redact(Endpoints.movieDetailsUrl(550)),
          'https://api.themoviedb.org/3/movie/550?api_key=<key>');
      expect(_redact(Endpoints.tvDetailsUrl(1399)),
          'https://api.themoviedb.org/3/tv/1399?api_key=<key>');
      expect(
          _redact(Endpoints.getSeasonDetails(1399, 2)),
          'https://api.themoviedb.org/3/tv/1399/season/2'
          '?api_key=<key>&language=en-US');
    });

    test('builds genre discovery URLs', () {
      final uri = Uri.parse(Endpoints.getMoviesForGenre(28, 4));
      expect(uri.path, '/3/discover/movie');
      expect(uri.queryParameters['with_genres'], '28');
      expect(uri.queryParameters['page'], '4');
      expect(uri.queryParameters['sort_by'], 'popularity.desc');
    });

    test('builds watch provider discovery URLs for the US region', () {
      final uri = Uri.parse(Endpoints.watchProvidersMovies(8, 1));
      expect(uri.path, '/3/discover/movie');
      expect(uri.queryParameters['with_watch_providers'], '8');
      expect(uri.queryParameters['watch_region'], 'US');
    });

    group('search', () {
      test('passes the adult flag through', () {
        final uri = Uri.parse(Endpoints.movieSearchUrl('dune', true));
        expect(uri.path, '/3/search/movie');
        expect(uri.queryParameters['query'], 'dune');
        expect(uri.queryParameters['include_adult'], 'true');
      });

      test('encodes the query so & and # stay part of it', () {
        const query = 'Fast & Furious #9 100%';
        for (final url in [
          Endpoints.movieSearchUrl(query, false),
          Endpoints.tvSearchUrl(query, false),
          Endpoints.personSearchUrl(query, false),
        ]) {
          final uri = Uri.parse(url);
          expect(uri.queryParameters['query'], query, reason: _redact(url));
          expect(uri.queryParameters['include_adult'], 'false',
              reason: _redact(url));
          expect(uri.queryParameters['api_key'] == TMDB_API_KEY, isTrue,
              reason: 'api_key lost in ${_redact(url)}');
        }
      });
    });
  });
}
