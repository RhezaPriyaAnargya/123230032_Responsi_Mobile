class GameModel {
  final int id;
  final String title;
  final String thumbnail;
  final String short_description;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String release_date;
  final List<String> screenshot;

  GameModel({
  required this.id,
  required this.title,
  required this.thumbnail,
  required this.short_description,
  required this.genre,
  required this.platform,
  required this.publisher,
  required this.developer,
  required this.release_date,
  required this.screenshot
  });

  // Factory constructor untuk mem-parsing data JSON
  factory GameModel.fromJson(Map<String, dynamic> json) {
    // Helper untuk membersihkan tag HTML pada summary
    String cleanSummary(String? htmlString) {
      if (htmlString == null) return 'No Summary Available';
      RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
      return htmlString.replaceAll(exp, '');
    }

    return GameModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      thumbnail: json['thumbnail'] ?? 'No thumbnail',
      short_description: json['short_description'] ?? 'No short_description',
      genre: json['genre'] ?? 'No genre',
      platform: json['platform'] ?? 'No platform',
      publisher: json['publisher'] ?? 'No publisher',
      developer: json['developer'] ?? 'No developer',
      release_date: json['release_date'] ?? 'No release_date',
      screenshot: json['screenshot'] != null ? List<String>.from(json['screenshot']) : [],
    );
  }
}