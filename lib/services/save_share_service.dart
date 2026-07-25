import 'dart:io';
import 'dart:typed_data';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Result of a save-to-gallery attempt. The UI uses this to show a clear
/// message — including a "Open settings" path when the user has permanently
/// denied photo access.
enum SaveStatus { success, permissionDenied, failed }

class SaveShareService {
  static const _albumName = 'Suprabhat';

  /// Save the PNG to the device's public photo gallery (MediaStore on Android,
  /// Photos library on iOS) under an album named [_albumName].
  ///
  /// Returns [SaveStatus.permissionDenied] if the OS denied access — caller
  /// should offer to open app settings.
  static Future<SaveStatus> saveToGallery(Uint8List pngBytes) async {
    try {
      // `gal` requests the right permission per-platform internally.
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: true);
        if (!granted) return SaveStatus.permissionDenied;
      }
      await Gal.putImageBytes(pngBytes, album: _albumName);
      return SaveStatus.success;
    } on GalException catch (e) {
      if (e.type == GalExceptionType.accessDenied) {
        return SaveStatus.permissionDenied;
      }
      return SaveStatus.failed;
    } catch (_) {
      return SaveStatus.failed;
    }
  }

  /// Opens the OS settings page for this app so the user can grant photo
  /// permission after a previous denial.
  static Future<void> openGallerySettings() => Gal.open();

  /// Write to the app's private documents dir for share intent. Not visible in
  /// the gallery — used only as a backing file for share_plus.
  static Future<String?> _savePrivate(Uint8List pngBytes) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path =
          '${dir.path}/suprabhat_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(path).writeAsBytes(pngBytes);
      return path;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> shareImage(Uint8List pngBytes) async {
    final path = await _savePrivate(pngBytes);
    if (path == null) return false;
    await Share.shareXFiles(
      [XFile(path, mimeType: 'image/png')],
      text: '🌅 सुप्रभात! Good Morning! 🙏\nCreated with Suprabhat App',
    );
    return true;
  }
}
