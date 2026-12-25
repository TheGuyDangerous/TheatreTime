import 'package:theatretime/models/credits.dart';
import 'package:theatretime/models/genres.dart';
import 'package:theatretime/models/images.dart';
import 'package:theatretime/models/movie.dart';
import 'package:theatretime/models/person.dart';
import 'package:theatretime/models/tv.dart';
import 'package:theatretime/models/update.dart';
import 'package:theatretime/models/videos.dart';
import 'package:theatretime/models/watch_providers.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _movie(int id, {String title = 'Fight Club'}) => {
      'id': id,
      'title': title,
      'original_title': title,
      'vote_count': 30000,
      'vote_average': 8.4,
      'popularity': 61.4,
      'poster_path': '/poster.jpg',
      'backdrop_path': '/backdrop.jpg',
      'original_language': 'en',
      'genre_ids': [18, 53],
      'adult': false,
      'video': false,
      'overview': 'An insomniac office worker...',
      'release_date': '1999-10-15',
    };

Map<String, dynamic> _tv(int id) => {
      'id': id,
      'name': 'Game of Thrones',
      'original_name': 'Game of Thrones',
      'vote_count': 22000,
      'vote_average': 8.4,
      'popularity': 300.5,
      'poster_path': '/got.jpg',
      'backdrop_path': '/got-bg.jpg',
      'original_language': 'en',
      'genre_ids': [10765, 18],
      'overview': 'Seven noble families...',
      'first_air_date': '2011-04-17',
      'adult': false,
    };

void main() {
  group('MovieList.fromJson', () {
    test('parses paging and every result', () {
      final list = MovieList.fromJson({
        'page': 2,
        'total_results': 40,
        'total_pages': 2,
        'results': [_movie(550), _movie(551, title: 'Other')],
      });

      expect(list.page, 2);
      expect(list.totalMovies, 40);
      expect(list.totalPages, 2);
      expect(list.movies!.map((m) => m.id), [550, 551]);
    });

    test('leaves movies null when TMDB sends no results', () {
      final list = MovieList.fromJson(
          {'status_code': 7, 'status_message': 'Invalid API key'});

      expect(list.movies, isNull);
    });
  });

  group('Movie.fromJson', () {
    test('maps the TMDB fields', () {
      final movie = Movie.fromJson(_movie(550));

      expect(movie.id, 550);
      expect(movie.title, 'Fight Club');
      expect(movie.voteAverage, 8.4);
      expect(movie.genreIds, [18, 53]);
      expect(movie.posterPath, '/poster.jpg');
      expect(movie.releaseDate, '1999-10-15');
      expect(movie.adult, isFalse);
    });

    test('round-trips through toJson', () {
      final json = _movie(550);
      final again = Movie.fromJson(Movie.fromJson(json).toJson());

      expect(again.id, 550);
      expect(again.title, 'Fight Club');
      expect(again.genreIds, [18, 53]);
    });
  });

  group('MovieDetails.fromJson', () {
    test('parses details and nested lists', () {
      final details = MovieDetails.fromJson({
        'id': 550,
        'runtime': 139,
        'tagline': 'Mischief. Mayhem. Soap.',
        'status': 'Released',
        'budget': 63000000,
        'revenue': 100853753,
        'imdb_id': 'tt0137523',
        'adult': false,
        'original_title': 'Fight Club',
        'production_companies': [
          {'name': 'Regency Enterprises'},
          {'name': 'Fox 2000 Pictures'},
        ],
        'production_countries': [
          {'name': 'United States of America'}
        ],
        'spoken_languages': [
          {'english_name': 'English'}
        ],
      });

      expect(details.runtime, 139);
      expect(details.imdbId, 'tt0137523');
      expect(details.budget, 63000000);
      expect(details.productionCompanies!.map((c) => c.name),
          ['Regency Enterprises', 'Fox 2000 Pictures']);
      expect(details.productionCountries!.single.name,
          'United States of America');
      expect(details.spokenLanguages!.single.englishName, 'English');
    });
  });

  group('collections', () {
    test('CollectionMovieList reads the parts', () {
      final list = CollectionMovieList.fromJson({
        'parts': [_movie(1), _movie(2)]
      });

      expect(list.movies!.map((m) => m.id), [1, 2]);
    });

    test('BelongsToCollection reads the collection', () {
      final collection = BelongsToCollection.fromJson({
        'belongs_to_collection': {
          'id': 10,
          'name': 'Star Wars Collection',
          'poster_path': '/sw.jpg',
          'backdrop_path': '/sw-bg.jpg',
        }
      });

      expect(collection.id, 10);
      expect(collection.name, 'Star Wars Collection');
      expect(collection.posterPath, '/sw.jpg');
    });

    test('BelongsToCollection is empty for a standalone movie', () {
      final collection =
          BelongsToCollection.fromJson({'belongs_to_collection': null});

      expect(collection.id, isNull);
      expect(collection.name, isNull);
    });

    test('CollectionDetails reads the overview', () {
      expect(CollectionDetails.fromJson({'overview': 'A saga'}).overview,
          'A saga');
    });
  });

  group('PersonMoviesList.fromJson', () {
    test('combines cast and crew credits', () {
      final list = PersonMoviesList.fromJson({
        'cast': [_movie(1)],
        'crew': [_movie(2), _movie(3)],
      });

      expect(list.movies!.map((m) => m.id), [1, 2, 3]);
    });

    test('works with crew credits only', () {
      final list = PersonMoviesList.fromJson({
        'crew': [_movie(2)],
      });

      expect(list.movies!.single.id, 2);
    });
  });

  group('TV', () {
    test('TVList parses the results', () {
      final list = TVList.fromJson({
        'page': 1,
        'total_results': 1,
        'total_pages': 1,
        'results': [_tv(1399)],
      });

      final show = list.tvSeries!.single;
      expect(show.id, 1399);
      expect(show.name, 'Game of Thrones');
      expect(show.genreIds, [10765, 18]);
      expect(show.firstAirDate, '2011-04-17');
    });

    test('TVDetails parses seasons, creators and networks', () {
      final details = TVDetails.fromJson({
        'id': 1399,
        'episode_run_time': [60],
        'original_name': 'Game of Thrones',
        'status': 'Ended',
        'number_of_seasons': 8,
        'number_of_episodes': 73,
        'in_production': false,
        'seasons': [
          {
            'id': 3624,
            'name': 'Season 1',
            'season_number': 1,
            'episode_count': 10,
            'air_date': '2011-04-17',
          }
        ],
        'created_by': [
          {'id': 9813, 'name': 'David Benioff', 'gender': 2}
        ],
        'networks': [
          {'id': 49, 'name': 'HBO', 'logo_path': '/hbo.png'}
        ],
      });

      expect(details.numberOfSeasons, 8);
      expect(details.runtime, [60]);
      expect(details.inProduction, isFalse);
      expect(details.seasons!.single.seasonNumber, 1);
      expect(details.seasons!.single.episodeCount, 10);
      expect(details.createdBy!.single.name, 'David Benioff');
      expect(details.networks!.single.networkName, 'HBO');
    });

    test('PersonTVList combines cast and crew credits', () {
      final list = PersonTVList.fromJson({
        'cast': [_tv(1)],
        'crew': [_tv(2)],
      });

      expect(list.tv!.map((t) => t.id), [1, 2]);
    });
  });

  group('Credits.fromJson', () {
    test('parses cast, crew and guest stars', () {
      final credits = Credits.fromJson({
        'id': 550,
        'cast': [
          {
            'id': 819,
            'name': 'Edward Norton',
            'character': 'The Narrator',
            'order': 0,
            'profile_path': '/norton.jpg',
          }
        ],
        'crew': [
          {'id': 7467, 'name': 'David Fincher', 'job': 'Director'}
        ],
        'guest_stars': [
          {'id': 1, 'name': 'Guest', 'character': 'Someone'}
        ],
      });

      expect(credits.id, 550);
      expect(credits.cast!.single.name, 'Edward Norton');
      expect(credits.cast!.single.character, 'The Narrator');
      expect(credits.crew!.single.job, 'Director');
      expect(credits.episodeGuestStars!.single.character, 'Someone');
    });
  });

  group('people', () {
    test('PersonList parses search results', () {
      final list = PersonList.fromJson({
        'page': 1,
        'results': [
          {
            'id': 287,
            'name': 'Brad Pitt',
            'known_for_department': 'Acting',
            'profile_path': '/pitt.jpg',
            'adult': false,
          }
        ],
      });

      expect(list.person!.single.name, 'Brad Pitt');
      expect(list.person!.single.department, 'Acting');
    });

    test('PersonDetails maps the biography fields', () {
      final person = PersonDetails.fromJson({
        'id': 287,
        'name': 'Brad Pitt',
        'biography': 'An actor.',
        'birthday': '1963-12-18',
        'place_of_birth': 'Shawnee, Oklahoma, USA',
        'known_for_department': 'Acting',
      });

      expect(person.birthday, '1963-12-18');
      expect(person.birthPlace, 'Shawnee, Oklahoma, USA');
      expect(person.department, 'Acting');
    });

    test('ExternalLinks maps the social ids', () {
      final links = ExternalLinks.fromJson({
        'imdb_id': 'nm0000093',
        'facebook_id': 'bradpitt',
        'instagram_id': 'bradpitt',
        'twitter_id': null,
      });

      expect(links.imdbId, 'nm0000093');
      expect(links.facebookUsername, 'bradpitt');
      expect(links.twitterUsername, isNull);
    });
  });

  group('media', () {
    test('Images parses backdrops, posters, stills and logos', () {
      final images = Images.fromJson({
        'backdrops': [
          {'file_path': '/b1.jpg'},
          {'file_path': '/b2.jpg'}
        ],
        'posters': [
          {'file_path': '/p1.jpg'}
        ],
        'stills': [
          {'file_path': '/s1.jpg'}
        ],
        'logos': [
          {'file_path': '/l1.png'}
        ],
      });

      expect(images.backdrop!.map((b) => b.filePath), ['/b1.jpg', '/b2.jpg']);
      expect(images.poster!.single.posterPath, '/p1.jpg');
      expect(images.still!.single.stillPath, '/s1.jpg');
      expect(images.logos!.single.stillPath, '/l1.png');
    });

    test('PersonImages parses the profiles', () {
      final images = PersonImages.fromJson({
        'profiles': [
          {'file_path': '/face.jpg'}
        ]
      });

      expect(images.profile!.single.filePath, '/face.jpg');
    });

    test('Videos keeps the YouTube key as the link', () {
      final videos = Videos.fromJson({
        'results': [
          {'name': 'Official Trailer', 'key': 'qtRKdVHc-cE', 'site': 'YouTube'}
        ]
      });

      expect(videos.result!.single.name, 'Official Trailer');
      expect(videos.result!.single.videoLink, 'qtRKdVHc-cE');
    });

    test('Genres parse the id and name', () {
      final genres = GenreList.fromJson({
        'genres': [
          {'id': 28, 'name': 'Action'},
          {'id': 35, 'name': 'Comedy'},
        ]
      });

      expect(genres.genre!.map((g) => g.genreName), ['Action', 'Comedy']);
      expect(genres.genre!.first.genreID, 28);
    });
  });

  group('WatchProviders.fromJson', () {
    test('reads the US buy, rent, flatrate and ads providers', () {
      final providers = WatchProviders.fromJson({
        'results': {
          'US': {
            'buy': [
              {'provider_id': 2, 'provider_name': 'Apple TV', 'logo_path': '/a.jpg'}
            ],
            'rent': [
              {'provider_id': 3, 'provider_name': 'Google Play Movies'}
            ],
            'flatrate': [
              {'provider_id': 8, 'provider_name': 'Netflix'}
            ],
            'ads': [
              {'provider_id': 300, 'provider_name': 'Pluto TV'}
            ],
          },
          'GB': {
            'flatrate': [
              {'provider_id': 9, 'provider_name': 'Amazon Prime Video'}
            ]
          },
        }
      });

      expect(providers.buy!.single.providerName, 'Apple TV');
      expect(providers.buy!.single.logoPath, '/a.jpg');
      expect(providers.rent!.single.providerId, 3);
      expect(providers.flatRate!.single.providerName, 'Netflix');
      expect(providers.ads!.single.providerName, 'Pluto TV');
    });

    test('is empty when the title is not available in the US', () {
      final providers = WatchProviders.fromJson({
        'results': {
          'GB': {
            'flatrate': [
              {'provider_id': 9, 'provider_name': 'Amazon Prime Video'}
            ]
          }
        }
      });

      expect(providers.buy, isNull);
      expect(providers.flatRate, isNull);
      expect(providers.rent, isNull);
      expect(providers.ads, isNull);
    });
  });

  group('UpdateChecker.fromJson', () {
    test('reads the version, link and changelog', () {
      final update = UpdateChecker.fromJson({
        'versionnumber': '1.0.1',
        'downloadlink': 'https://example.com/app.apk',
        'changelog': 'Bug fixes',
      });

      expect(update.versionNumber, '1.0.1');
      expect(update.downloadLink, 'https://example.com/app.apk');
      expect(update.changeLog, 'Bug fixes');
    });
  });
}
