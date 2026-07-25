import '../services/pexels_cache_service.dart';
import '../services/remote_config_service.dart';

/// A decorative overlay (rendered on top of the background at adjustable
/// opacity) fetched from Pexels using [query]. We pick photo-style queries
/// that work well as semi-transparent overlays (bokeh, sparkles, floral
/// patterns) — the user dials the strength via the opacity slider.
class FrameItem implements PexelsResolvable {
  @override
  final String id;
  final String name;
  /// Compile-time default query; the live [query] getter checks Remote
  /// Config first so ops can re-theme frames without shipping an update.
  final String defaultQuery;

  const FrameItem({
    required this.id,
    required this.name,
    required String query,
  }) : defaultQuery = query;

  @override
  String get query => RemoteConfigService.frameQuery(id) ?? defaultQuery;
}

const List<FrameItem> kFrames = [
  FrameItem(
      id: 'f1', name: 'Floral', query: 'floral border decoration ornament'),
  FrameItem(id: 'f2', name: 'Bokeh', query: 'gold bokeh light blur'),
  FrameItem(id: 'f3', name: 'Sparkle', query: 'sparkle stars glitter overlay'),
  FrameItem(id: 'f4', name: 'Vintage', query: 'vintage paper texture border'),
  FrameItem(id: 'f5', name: 'Festive', query: 'rangoli pattern decoration'),
];
