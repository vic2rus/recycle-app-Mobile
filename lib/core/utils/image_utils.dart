import 'dart:typed_data';

/// Utility functions for handling image data and base64 encoding with proper MIME type prefixes
class ImageUtils {
  /// Determines the MIME type of an image based on its byte signature
  static String _getMimeType(Uint8List bytes) {
    if (bytes.length < 4) return 'image/jpeg'; // Default fallback
    
    // Check for PNG signature (89 50 4E 47)
    if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) {
      return 'image/png';
    }
    
    // Check for JPEG signature (FF D8)
    if (bytes[0] == 0xFF && bytes[1] == 0xD8) {
      return 'image/jpeg';
    }
    
    // Check for WebP signature (52 49 46 46 ... 57 45 42 50)
    if (bytes.length >= 12 && 
        bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
        bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) {
      return 'image/webp';
    }
    
    // Default to JPEG if unknown
    return 'image/jpeg';
  }
  
  /// Adds the data URI prefix to a base64 encoded image string for web compatibility
  static String addDataUriPrefix(String base64String, Uint8List imageBytes) {
    // Check if prefix already exists to avoid duplication
    if (base64String.startsWith('data:image/')) {
      return base64String;
    }
    
    final mimeType = _getMimeType(imageBytes);
    return 'data:$mimeType;base64,$base64String';
  }
  
  /// Removes the data URI prefix from a base64 string if it exists
  static String removeDataUriPrefix(String dataUri) {
    if (dataUri.startsWith('data:image/')) {
      final commaIndex = dataUri.indexOf(',');
      if (commaIndex != -1 && commaIndex < dataUri.length - 1) {
        return dataUri.substring(commaIndex + 1);
      }
    }
    return dataUri;
  }
}