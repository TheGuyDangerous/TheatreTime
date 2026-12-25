import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../provider/darktheme_provider.dart';
import '../utils/html_scraper.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({
    Key? key,
  }) : super(key: key);

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  late TabController tabController;
  int selectedIndex = 0;

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Provider.of<DarkthemeProvider>(context).darktheme;
    return Column(
      children: [
        Container(
          color: isDark ? const Color(0xFF202124) : const Color(0xFFF7F7F7),
          width: double.infinity,
          child: TabBar(
            isScrollable: true,
            onTap: (value) {
              setState(() {
                selectedIndex = value;
              });
            },
            tabs: [
              Tab(
                  child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(
                      Icons.movie_creation_rounded,
                      color: isDark
                          ? const Color(0xFFF7F7F7)
                          : const Color(0xFF202124),
                    ),
                  ),
                  Text('Movie news',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFF7F7F7)
                            : const Color(0xFF202124),
                      )),
                ],
              )),
              Tab(
                  child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Icon(
                        Icons.live_tv_rounded,
                        color: isDark
                            ? const Color(0xFFF7F7F7)
                            : const Color(0xFF202124),
                      )),
                  Text(
                    'TV news',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFF7F7F7)
                          : const Color(0xFF202124),
                    ),
                  ),
                ],
              )),
              Tab(
                  child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FaIcon(
                        FontAwesomeIcons.user,
                        color: isDark
                            ? const Color(0xFFF7F7F7)
                            : const Color(0xFF202124),
                      )),
                  Text(
                    'Celebrity news',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFF7F7F7)
                          : const Color(0xFF202124),
                    ),
                  ),
                ],
              )),
            ],
            indicatorColor: isDark ? Colors.white : Colors.black,
            indicatorWeight: 3,
            //isScrollable: true,
            labelStyle: const TextStyle(
              fontFamily: 'PoppinsSB',
              color: Colors.black,
              fontSize: 17,
            ),
            unselectedLabelStyle:
                const TextStyle(fontFamily: 'Poppins', color: Colors.black87),
            labelColor: Colors.black,
            controller: tabController,
            indicatorSize: TabBarIndicatorSize.tab,
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: selectedIndex,
            // controller: tabController,
            children: const [
              NewsView(
                newsType: '/news/movie',
              ),
              NewsView(newsType: '/news/tv'),
              NewsView(
                newsType: '/news/celebrity',
              )
            ],
          ),
        )
      ],
    );
    // return Container(
    //   child: Text('data'),
    // );
  }

  @override
  bool get wantKeepAlive => true;
}

class NewsView extends StatefulWidget {
  const NewsView({
    Key? key,
    required this.newsType,
    this.scraper,
  }) : super(key: key);
  final String newsType;

  /// Scraper used to load the IMDb news page. Defaults to one for imdb.com;
  /// tests pass one backed by a mock HTTP client.
  final HtmlScraper? scraper;

  @override
  State<NewsView> createState() => _NewsViewState();
}

class _NewsViewState extends State<NewsView>
    with AutomaticKeepAliveClientMixin {
  late final HtmlScraper webScraper =
      widget.scraper ?? HtmlScraper('https://imdb.com');
  List<Map<String, dynamic>>? articleNames;
  List<Map<String, dynamic>>? atricleImage;
  List<Map<String, dynamic>>? articleWebsite;

  @override
  void initState() {
    super.initState();
    getMovieNews();
  }

  Future<void> getMovieNews() async {
    final loaded = await webScraper.loadWebPage(widget.newsType);
    if (!mounted) return;
    setState(() {
      // A failed load leaves the lists empty so the "no news" message shows
      // instead of an endless spinner.
      articleNames = loaded
          ? webScraper.getElement(
              'h2.news-article__title > a.tracked-offsite-link', ['href'])
          : [];
      atricleImage = loaded
          ? webScraper.getElement('img.news-article__image', ['src'])
          : [];
      articleWebsite = loaded
          ? webScraper.getElement(
              'ul.news-article__header-detail > li.ipl-inline-list__item > a.tracked-offsite-link',
              ['class'])
          : [];
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (articleNames == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    // The three lists come from separate selectors, so only show the rows
    // that have a title, an image and a source.
    final itemCount = [
      articleNames!.length,
      atricleImage!.length,
      articleWebsite!.length,
    ].reduce(min);
    if (itemCount == 0) {
      return const Center(
        child: Text('No news to show right now.'),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: ListView.builder(
              itemBuilder: ((context, index) {
                final String? imageUrl =
                    atricleImage![index]['attributes']['src'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: SizedBox(
                              height: 150,
                              width: 100,
                              child: imageUrl == null
                                  ? const SizedBox.shrink()
                                  : Image.network(
                                      imageUrl,
                                      errorBuilder: (context, error, stack) =>
                                          const SizedBox.shrink(),
                                    ))),
                      Expanded(
                        flex: 2,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(articleNames![index]['title']),
                            Text(articleWebsite![index]['title']),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              }),
              itemCount: itemCount,
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
