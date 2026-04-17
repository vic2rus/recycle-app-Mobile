import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';

/// Utility class for capturing receipt widgets as images and saving/sharing them.
class ReceiptCaptureHelper {
  /// Requests storage permission for saving images to gallery.
  /// Returns true if permission is granted, false otherwise.
  static Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      // For Android 13+ (API 33+), we need different permissions
      if (await Permission.photos.isGranted || 
          await Permission.storage.isGranted) {
        return true;
      }
      
      // Request appropriate permission based on Android version
      final PermissionStatus photosStatus = await Permission.photos.request();
      if (photosStatus.isGranted) {
        return true;
      }
      
      // Fallback to storage permission for older Android versions
      final PermissionStatus storageStatus = await Permission.storage.request();
      return storageStatus.isGranted;
    } else if (Platform.isIOS) {
      // iOS uses photo library permission
      if (await Permission.photos.isGranted) {
        return true;
      }
      final PermissionStatus status = await Permission.photos.request();
      return status.isGranted;
    }
    return false;
  }
  /// Captures a widget as an image using its GlobalKey.
  /// Returns the image as bytes (PNG format) or null if capture fails.
  static Future<Uint8List?> captureWidgetAsImage(GlobalKey key) async {
    try {
      // Get the RenderRepaintBoundary from the key
      final RenderRepaintBoundary? boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        debugPrint('ReceiptCaptureHelper: Boundary not found');
        return null;
      }

      // Wait for the next frame to ensure the widget is fully rendered
      await Future.delayed(const Duration(milliseconds: 100));

      // Capture the image with high quality (3x pixel ratio)
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      // Convert to byte data
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        debugPrint('ReceiptCaptureHelper: Failed to convert image to bytes');
        return null;
      }

      return byteData.buffer.asUint8List();
    } catch (e) {
      debugPrint('ReceiptCaptureHelper: Error capturing widget - $e');
      return null;
    }
  }

  /// Saves image bytes to the device gallery.
  /// Returns true if successful, false otherwise.
  static Future<bool> saveImageToGallery(Uint8List imageBytes,
      {String filename = 'receipt'}) async {
    try {
      // Get temporary directory
      final Directory tempDir = await getTemporaryDirectory();

      // Create unique filename with timestamp
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String filePath = '${tempDir.path}/${filename}_$timestamp.png';

      // Write bytes to file
      final File file = File(filePath);
      await file.writeAsBytes(imageBytes);

      // Save to gallery using Gal package
      await Gal.putImage(filePath, album: 'Recycler App');

      // Clean up temporary file
      try {
        await file.delete();
      } catch (e) {
        debugPrint('ReceiptCaptureHelper: Failed to delete temp file - $e');
      }

      return true;
    } catch (e) {
      debugPrint('ReceiptCaptureHelper: Error saving to gallery - $e');
      return false;
    }
  }

  /// Shares an image file using the native share dialog.
  /// Returns true if successful, false otherwise.
  static Future<bool> shareImage(
    Uint8List imageBytes,
    BuildContext context, {
    String filename = 'receipt',
    String text = 'Receipt',
  }) async {
    try {
      // Get temporary directory
      final Directory tempDir = await getTemporaryDirectory();

      // Create unique filename with timestamp
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String filePath = '${tempDir.path}/${filename}_$timestamp.png';

      // Write bytes to file
      final File file = File(filePath);
      await file.writeAsBytes(imageBytes);

      // Check if context is still mounted after async operation
      if (!context.mounted) return false;

      // Get the position for iOS share dialog
      final RenderBox? box = context.findRenderObject() as RenderBox?;
      final Rect? sharePositionOrigin = box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : null;

      // Share file as image (without text to avoid showing plain text instead of image preview)
      final XFile xFile = XFile(
        filePath,
        mimeType: 'image/png',
        name: '$filename.png',
      );
      
      await Share.shareXFiles(
        [xFile],
        subject: text, // Use subject instead of text for better image sharing
        sharePositionOrigin: sharePositionOrigin,
      );

      // Delete after a short delay — the share sheet may still be reading the
      // file when shareXFiles returns, so an immediate delete can cause a blank
      // share on some platforms. 5 seconds is enough for the sheet to latch on.
      Future.delayed(const Duration(seconds: 5), () {
        file.exists().then((exists) {
          if (exists) file.delete().ignore();
        });
      });

      return true;
    } catch (e) {
      debugPrint('ReceiptCaptureHelper: Error sharing image - $e');
      return false;
    }
  }

  /// Convenience method to capture and save a receipt widget to gallery.
  /// Shows appropriate feedback to the user via context.
  static Future<void> captureAndSave(
    GlobalKey key,
    BuildContext context, {
    String filename = 'receipt',
  }) async {
    if (!context.mounted) return;
    
    // On Android, check and request permission first
    // On iOS, Gal package handles permission automatically
    if (Platform.isAndroid) {
      final bool hasPermission = await _requestStoragePermission();
      
      if (!hasPermission) {
        if (context.mounted) {
          ToastService.showError(
            context,
            'Storage permission is required to save images',
            actionText: 'Settings',
            onActionPressed: () => openAppSettings(),
          );
        }
        return;
      }
    }

    // Show loading indicator
    if (context.mounted) {
      ToastService.showInfo(context, 'Saving receipt...');
    }

    // Capture widget
    final Uint8List? imageBytes = await captureWidgetAsImage(key);

    if (imageBytes == null) {
      if (context.mounted) {
        ToastService.showError(context, 'Failed to capture receipt');
      }
      return;
    }

    // Save to gallery
    final bool success = await saveImageToGallery(imageBytes, filename: filename);

    // Show result
    if (context.mounted) {
      if (success) {
        ToastService.showSuccess(context, 'Receipt saved to gallery!');
      } else {
        ToastService.showError(context, 'Failed to save receipt to gallery');
      }
    }
  }

  /// Convenience method to capture and share a receipt widget.
  /// Shows appropriate feedback to the user via context.
  static Future<void> captureAndShare(
    GlobalKey key,
    BuildContext context, {
    String filename = 'receipt',
    String text = 'Receipt',
  }) async {
    if (!context.mounted) return;

    // Show loading indicator
    ToastService.showInfo(context, 'Preparing to share...');

    // Capture widget
    final Uint8List? imageBytes = await captureWidgetAsImage(key);

    if (imageBytes == null) {
      if (context.mounted) {
        ToastService.showError(context, 'Failed to capture receipt');
      }
      return;
    }

    // Check if context is still mounted after async operation
    if (!context.mounted) return;

    // Share image
    final bool success =
        await shareImage(imageBytes, context, filename: filename, text: text);

    // Only show error if sharing failed
    if (!success && context.mounted) {
      ToastService.showError(context, 'Failed to share receipt');
    }
  }
}

