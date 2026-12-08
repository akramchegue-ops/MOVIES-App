
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import 'home_page.dart' show MoviesFooter;

const red = Color(0xFFE50914);
const black = Color(0xFF0A0A0A);
const surface = Color(0xFF171717);

class MoviesPage extends StatefulWidget {
  const MoviesPage({super.key});

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  final searchController = TextEditingController();
  final catalogueKey = GlobalKey();

  final List<Movie> movies = [];
  List<MovieGenre> genres = [];

  int? selectedGenre;
  bool topRated = false;
  bool loading = false;

  int currentPage = 0;
  int totalPages = 1;
  int generation = 0;

  String query = '';
  String error = '';

  Timer? debounce;

  @override
  void initState() {
    super.initState();
    loadGenres();
    reloadMovies();
  }

  @override
  void dispose() {
    debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  // GENRES

  Future<void> loadGenres() async {
    try {
      final result = await TmdbService.getGenres();

      if (!mounted) return;

      setState(() {
        genres = result;
      });
    } catch (e) {
      debugPrint('Erreur genres: $e');
    }
  }

  // RECHARGER LES FILMS

  Future<void> reloadMovies() async {
    final requestId = ++generation;

    setState(() {
      movies.clear();
      currentPage = 0;
      totalPages = 1;
      loading = true;
      error = '';
    });

    await fetchMovies(requestId, initial: true);
  }

  // RECUPERER LES FILMS

  Future<void> fetchMovies(
      int requestId, {
        bool initial = false,
      }) async {
    try {
      final count = initial ? 2 : 1;

      for (int i = 0; i < count; i++) {
        if (!mounted ||
            requestId != generation ||
            currentPage >= totalPages) {
          break;
        }

        final data = await TmdbService.getMovies(
          page: currentPage + 1,
          query: query,
          genreId: selectedGenre,
          topRated: topRated,
        );

        if (!mounted || requestId != generation) {
          return;
        }

        final List results = data['results'] ?? [];

        final newMovies = results.map((json) {
          return Movie.fromJson(
            Map<String, dynamic>.from(json),
          );
        }).toList();

        setState(() {
          for (final movie in newMovies) {
            if (query.isNotEmpty &&
                selectedGenre != null &&
                !movie.genreIds.contains(selectedGenre)) {
              continue;
            }

            if (!movies.any((m) => m.id == movie.id)) {
              movies.add(movie);
            }
          }

          currentPage++;

          totalPages = (data['total_pages'] as int? ?? 0)
              .clamp(0, 500)
              .toInt();
        });
      }
    } catch (e) {
      if (!mounted || requestId != generation) return;

      setState(() {
        error = e.toString();
      });

      debugPrint('Erreur films: $e');
    } finally {
      if (mounted && requestId == generation) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // CHARGER PLUS

  void loadMore() {
    if (loading || currentPage >= totalPages) return;

    setState(() {
      loading = true;
      error = '';
    });

    fetchMovies(generation);
  }

  // RECHERCHE

  void searchChanged(String value) {
    debounce?.cancel();

    debounce = Timer(
      const Duration(milliseconds: 400),
          () {
        if (!mounted) return;

        query = value.trim();
        reloadMovies();
      },
    );
  }

  // POPULAIRES / MIEUX NOTES

  void selectMode(bool value) {
    debounce?.cancel();

    searchController.clear();
    query = '';

    setState(() {
      topRated = value;
    });

    reloadMovies();
  }

  // GENRES

  void selectGenre(int? id) {
    debounce?.cancel();

    setState(() {
      selectedGenre = id;
    });

    query = searchController.text.trim();

    reloadMovies();
  }

  String movieMetadata(Movie movie) {
    final names = genres
        .where((genre) => movie.genreIds.contains(genre.id))
        .map((genre) => genre.name)
        .join(', ');

    return [
      if (names.isNotEmpty) names,
      if (movie.year.isNotEmpty) movie.year,
    ].join(' • ');
  }

  // DETAILS

  void openMovie(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovieDetailsPage(
          movie: movie,
          metadata: movieMetadata(movie),
        ),
      ),
    );
  }

  // HERO SECTION

  Widget heroSection(bool desktop) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: desktop ? 610 : 450,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/cinema.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return Container(color: black);
              },
            ),
          ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    black,
                    black.withValues(alpha: 0.88),
                    black.withValues(alpha: 0.25),
                  ],
                  stops: const [0, 0.48, 1],
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    black.withValues(alpha: 0.95),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(
              desktop ? 100 : 24,
              65,
              24,
              65,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 610,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WELCOME TO MOVIES APP',
                    style: TextStyle(
                      color: red,
                      fontSize: 13,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: desktop ? 65 : 39,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Découvrez votre prochain ',
                        ),
                        TextSpan(
                          text: 'film préféré.',
                          style: TextStyle(color: red),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Explorez une grande collection de films. '
                        'Retrouvez vos classiques et découvrez '
                        'les nouveautés du cinéma.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.8,
                    ),
                  ),

                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: () {
                      final target = catalogueKey.currentContext;

                      if (target != null) {
                        Scrollable.ensureVisible(
                          target,
                          duration: const Duration(milliseconds: 550),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: const Text(
                      'Explorer les films →',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // RECHERCHE

  Widget searchBar() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 695),
      child: TextField(
        controller: searchController,
        textInputAction: TextInputAction.search,
        onChanged: searchChanged,
        onSubmitted: (value) {
          debounce?.cancel();
          query = value.trim();
          reloadMovies();
        },
        decoration: InputDecoration(
          hintText: 'Rechercher un film...',
          prefixIcon: const Icon(
            Icons.search,
            color: red,
          ),
          suffixIcon: IconButton(
            onPressed: () {
              searchController.clear();
              query = '';
              reloadMovies();
            },
            icon: const Icon(Icons.close),
          ),
        ),
      ),
    );
  }

  // MODE BUTTONS

  Widget modeButton(bool top) {
    final selected = topRated == top;

    return ElevatedButton.icon(
      onPressed: () => selectMode(top),
      icon: Icon(
        top
            ? Icons.movie
            : Icons.local_fire_department,
        color: top ? Colors.white : Colors.orange,
        size: 22,
      ),
      label: Text(
        top
            ? 'Films les mieux notés'
            : 'Films populaires',
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? red : surface,
        foregroundColor: Colors.white,
        side: BorderSide(
          color: selected ? red : const Color(0xFF303030),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 17,
        ),
      ),
    );
  }

  // GENRE CHIP

  Widget genreChip(String name, int? id) {
    final selected = selectedGenre == id;

    return ChoiceChip(
      label: Text(name),
      selected: selected,
      showCheckmark: false,
      selectedColor: red,
      backgroundColor: surface,
      side: BorderSide(
        color: selected ? red : const Color(0xFF292929),
      ),
      labelStyle: TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),
      onSelected: (_) => selectGenre(id),
    );
  }

  // GENRES BAR

  Widget genresBar() {
    const visibleGenres = {
      28: 'Action',
      12: 'Aventure',
      16: 'Animation',
      35: 'Comédie',
      80: 'Crime',
      18: 'Drame',
      10751: 'Famille',
      14: 'Fantastique',
      27: 'Horreur',
      10749: 'Romance',
      878: 'Science-fiction',
      53: 'Thriller',
    };

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        genreChip('Tous', null),
        ...visibleGenres.entries.map(
              (entry) => genreChip(entry.value, entry.key),
        ),
      ],
    );
  }

  // GRID FILMS

  Widget moviesGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + 20) / 205)
            .floor()
            .clamp(2, 12);

        final cardWidth =
            (constraints.maxWidth - (columns - 1) * 20) /
                columns;

        return GridView.builder(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: movies.length,
          gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 20,
            mainAxisSpacing: 28,
            mainAxisExtent: cardWidth * 1.5 + 120,
          ),
          itemBuilder: (context, index) {
            final movie = movies[index];

            return MovieCard(
              key: ValueKey(movie.id),
              movie: movie,
              metadata: movieMetadata(movie),
              onTap: () => openMovie(movie),
            );
          },
        );
      },
    );
  }

  // MAIN BUILD

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth > 800;
        final margin = desktop ? 86.0 : 18.0;

        return SingleChildScrollView(
          child: Column(
            children: [
              heroSection(desktop),

              Padding(
                padding: EdgeInsets.fromLTRB(
                  margin, 20, margin, 90,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CINÉMA À VOLONTÉ',
                      key: catalogueKey,
                      style: const TextStyle(
                        color: red,
                        fontSize: 13,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Explorez les films',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${movies.length} films affichés',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    searchBar(),

                    const SizedBox(height: 30),

                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        modeButton(false),
                        modeButton(true),
                      ],
                    ),

                    const SizedBox(height: 23),

                    genresBar(),

                    const SizedBox(height: 32),

                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          error,
                          style: const TextStyle(
                            color: Colors.redAccent,
                          ),
                        ),
                      ),

                    if (loading && movies.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(
                            color: red,
                          ),
                        ),
                      ),

                    if (!loading &&
                        movies.isEmpty &&
                        error.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Text('Aucun film trouvé'),
                        ),
                      ),

                    moviesGrid(),

                    const SizedBox(height: 45),

                    Center(
                      child: loading && movies.isNotEmpty
                          ? const CircularProgressIndicator(
                        color: red,
                      )
                          : ElevatedButton(
                        onPressed:
                        currentPage < totalPages &&
                            !loading
                            ? loadMore
                            : null,
                        child: const Text(
                          'Charger plus de films →',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const MoviesFooter(),

              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'This product uses the TMDB API but is '
                      'not endorsed or certified by TMDB.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================
// MOVIE CARD
// ======================================

class MovieCard extends StatefulWidget {
  final Movie movie;
  final String metadata;
  final VoidCallback onTap;

  const MovieCard({
    super.key,
    required this.movie,
    required this.metadata,
    required this.onTap,
  });

  @override
  State<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<MovieCard> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),

      child: GestureDetector(
        onTap: widget.onTap,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,

              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),

                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: hovered ? 1.045 : 1,
                      duration: const Duration(milliseconds: 200),

                      child: MovieImage(
                        url: widget.movie.image,
                      ),
                    ),

                    AnimatedOpacity(
                      opacity: hovered ? 1 : 0,
                      duration: const Duration(milliseconds: 200),

                      child: Container(
                        color: Colors.black54,

                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: red,
                                child: Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Voir les détails',
                                style: TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      top: 12,
                      right: 10,

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${widget.movie.rating.toStringAsFixed(1)}/10',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              widget.movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1.35,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              widget.metadata,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================
// MOVIE IMAGE
// ======================================

class MovieImage extends StatelessWidget {
  final String url;

  const MovieImage({
    super.key,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const ColoredBox(
        color: surface,
        child: Center(
          child: Icon(
            Icons.movie,
            color: Colors.white54,
            size: 50,
          ),
        ),
      );
    }

    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,

      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return const ColoredBox(
          color: surface,
          child: Center(
            child: CircularProgressIndicator(
              color: red,
            ),
          ),
        );
      },

      errorBuilder: (context, error, stackTrace) {
        debugPrint('Erreur image TMDB: $url');
        debugPrint('$error');

        return const ColoredBox(
          color: surface,
          child: Center(
            child: Icon(
              Icons.broken_image,
              color: Colors.white54,
              size: 50,
            ),
          ),
        );
      },
    );
  }
}

// ======================================
// MOVIE DETAILS
// ======================================

class MovieDetailsPage extends StatelessWidget {
  final Movie movie;
  final String metadata;

  const MovieDetailsPage({
    super.key,
    required this.movie,
    required this.metadata,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: black,

      appBar: AppBar(
        title: Text(movie.title),
      ),

      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 900,
            ),

            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),

                    child: AspectRatio(
                      aspectRatio: 16 / 9,

                      child: MovieImage(
                        url: movie.backdrop.isNotEmpty
                            ? movie.backdrop
                            : movie.image,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    movie.title,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    '★ ${movie.rating.toStringAsFixed(1)}/10',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 20,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    metadata,
                    style: const TextStyle(
                      color: Colors.white60,
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Synopsis',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    movie.description.isEmpty
                        ? 'Synopsis non disponible.'
                        : movie.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      height: 1.7,
                    ),
                  ),

                  const SizedBox(height: 25),

                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('← Retour aux films'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
