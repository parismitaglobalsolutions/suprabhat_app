class ApiImage {
  final String id;
  final String smallUrl;
  final String originalUrl;
  final String photographer;

  const ApiImage({
    required this.id,
    required this.smallUrl,
    required this.originalUrl,
    required this.photographer,
  });

  factory ApiImage.fromPexels(Map<String, dynamic> json) {
    final src = json['src'] as Map<String, dynamic>;
    return ApiImage(
      id: json['id'].toString(),
      smallUrl: src['small'] as String,
      originalUrl: src['large2x'] as String,
      photographer: json['photographer'] as String,
    );
  }
}
