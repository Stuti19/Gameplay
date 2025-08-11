class GameInfo {
  final String name;
  final String packageName;
  final String? thumbnailUrl;
  final String? imageUrl; // <-- add this
  final String? videoUrl;
  final List<String>? screenshots;
  final String? description;
  final List<String>? features; // <-- add this

  GameInfo({
    required this.name,
    required this.packageName,
    this.thumbnailUrl,
    this.imageUrl, // <-- add this
    this.videoUrl,
    this.screenshots,
    this.description,
    this.features, // <-- add this
  });

  factory GameInfo.fromJson(Map<String, dynamic> json) {
    return GameInfo(
      name: json['title'] ?? '',
      packageName: json['packageName'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? json['imageUrl'],
      imageUrl: json['imageUrl'], // <-- add this
      videoUrl: json['videoUrl'],
      screenshots: (json['screenshots'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      description: json['description'],
      features: (json['features'] as List?)
          ?.map((e) => e.toString())
          .toList(), // <-- add this
    );
  }
}
