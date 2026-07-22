/// Model representing Home Banner for promotional displays (managed by Admin).
class BannerModel {
  final int id;
  final String title;
  final String imageUrl;
  final String? redirectUrl;
  final bool isActive;

  BannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.redirectUrl,
    required this.isActive,
  });

  /// Safely parses a dynamic JSON response from backend.
  /// Handles ID and is_active sent as string/int/bool formats.
  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? json['imageUrl']?.toString() ?? '',
      redirectUrl: json['redirect_url']?.toString() ?? json['redirectUrl']?.toString(),
      isActive: json['is_active']?.toString() == '1' ||
          json['is_active']?.toString().toLowerCase() == 'true' ||
          json['is_active'] == 1 ||
          json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'redirect_url': redirectUrl,
      'is_active': isActive ? 1 : 0,
    };
  }

  /// Extracts the movie ID from the redirect_url if available.
  /// e.g. https://api.themoviedb.org/3/movie/872585 -> 872585
  int? get movieId {
    if (redirectUrl == null || redirectUrl!.trim().isEmpty) return null;
    try {
      final uri = Uri.tryParse(redirectUrl!.trim());
      if (uri == null) return null;
      
      final segments = uri.pathSegments;
      if (segments.isEmpty) return null;
      
      // Look for the segment after 'movie' or the last segment
      for (int i = 0; i < segments.length; i++) {
        if (segments[i].toLowerCase() == 'movie' && i + 1 < segments.length) {
          return int.tryParse(segments[i + 1]);
        }
      }
      
      // Fallback: try parsing the last segment
      return int.tryParse(segments.last);
    } catch (_) {
      return null;
    }
  }
}
