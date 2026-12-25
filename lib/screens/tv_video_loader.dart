// ignore_for_file: use_build_context_synchronously

import 'package:TheatreTime/constants/app_constants.dart';
import 'package:TheatreTime/provider/darktheme_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hls_parser/flutter_hls_parser.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:pod_player/pod_player.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../constants/api_constants.dart';
import '../utils/html_scraper.dart';
import 'player.dart';

class TVVideoLoader extends StatefulWidget {
  const TVVideoLoader(
      {required this.imdbID,
      required this.episodeNumber,
      required this.seasonNumber,
      required this.videoTitle,
      required this.isDark,
      this.scraper,
      Key? key})
      : super(key: key);
  final String imdbID;
  final int seasonNumber;
  final int episodeNumber;
  final String videoTitle;
  final bool isDark;

  /// Scraper for the 2embed player page. Tests pass one backed by a mock
  /// HTTP client.
  final HtmlScraper? scraper;

  @override
  State<TVVideoLoader> createState() => _TVVideoLoaderState();
}

class _TVVideoLoaderState extends State<TVVideoLoader> {
  List<VideoQalityUrls>? videoUrls = [];
  late Uri completem3u8;
  late final HtmlScraper webScraper =
      widget.scraper ?? HtmlScraper(TWOEMBED_BASE_URL);
  List<Map<String, dynamic>>? videoSrc;

  @override
  void initState() {
    parseHls();
    super.initState();
  }

  Future<void> parseHls([HlsMasterPlaylist? masterPlaylist]) async {
    if (await webScraper.loadWebPage(
        '/play/series.php?imdb=${widget.imdbID}&sea=${widget.seasonNumber}&epi=${widget.episodeNumber}')) {
      videoSrc = webScraper.getElement('#player > source', ['src', 'type']);
    }
    if (!mounted) return;
    if (videoSrc == null || videoSrc!.isEmpty) {
      _videoNotFound();
      return;
    }
    HlsPlaylist playlist;
    var dio = Dio();
    try {
      completem3u8 = await dio
          .getUri(
            Uri.parse('https://2embed.biz/play/'
                '${videoSrc![0]['attributes']['src']}'),
          )
          .then((value) => value.redirects[0].location);
    } catch (_) {
      // No redirect (or a network error) means there is no stream to play.
      if (mounted) _videoNotFound();
      return;
    }
    if (!mounted) return;
    if (completem3u8.host.isEmpty) {
      _videoNotFound();
      return;
    }
    final data = await http.get(completem3u8).then((res) => res.body);
    final bodyLength =
        await http.get(completem3u8).then((value) => value.bodyBytes.length);
    if (bodyLength <= 110) {
      videoUrls!.add(VideoQalityUrls(quality: 0, url: completem3u8.toString()));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: ((context) {
        return Player(
          videoUrl: videoUrls!,
          videoTitle: widget.videoTitle,
        );
      })));
    }
    playlist = await HlsPlaylistParser.create(masterPlaylist: masterPlaylist)
        .parseString(completem3u8, data);
    if (playlist is HlsMasterPlaylist) {
      // master m3u8 file
      playlist.variants
        ..sort((a, b) => b.format.bitrate! - a.format.bitrate!)
        ..forEach((v) {
          setState(() {
            videoUrls!.add(VideoQalityUrls(
                quality: v.format.height!, url: v.url.toString()));
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: ((context) {
              return Player(
                videoUrl: videoUrls!,
                videoTitle: widget.videoTitle,
              );
            })));
          });
        });
      videoUrls!
          .insert(0, VideoQalityUrls(quality: 0, url: completem3u8.toString()));

      return parseHls(playlist);
    } else if (playlist is HlsMediaPlaylist) {}
  }

  /// Leaves the loader and tells the user the video isn't available.
  void _videoNotFound() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
      'Couldn\'t find the video on the server :(',
      style: TextStyle(
          color: widget.isDark ? Colors.white : Colors.black,
          fontFamily: 'PoppinsSB'),
    )));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<DarkthemeProvider>(context).darktheme;
    SpinKitChasingDots spinKitChasingDots = SpinKitChasingDots(
      color: isDark ? Colors.white : Colors.black,
      size: 60,
    );
    return Scaffold(
      body: Container(
        color:
            widget.isDark ? const Color(0xFF202124) : const Color(0xFFFFFFFF),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              spinKitChasingDots,
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text(
                  'Initializing player',
                  style: kTextSmallHeaderStyle,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
