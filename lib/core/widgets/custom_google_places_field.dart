import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:recycler_app_mobile/core/services/google_places_service.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Custom wrapper for Google Places Autocomplete using RawAutocomplete
/// Provides full control over the dropdown behavior and styling
class CustomGooglePlacesField extends StatefulWidget {
  final TextEditingController textEditingController;
  final String? hintText;
  final String? topLabelText;
  final bool isRequired;
  final Function(PlacePrediction) getPlaceDetailWithLatLng;
  final Function(PlacePrediction) itemClick;
  final int debounceTime;
  
  // Note: googleAPIKey is now handled by the service, but we keep it for backward compatibility
  // or in case we want to override it later.
  final String? googleAPIKey; 

  const CustomGooglePlacesField({
    super.key,
    required this.textEditingController,
    required this.getPlaceDetailWithLatLng,
    required this.itemClick,
    this.googleAPIKey,
    this.hintText,
    this.topLabelText,
    this.isRequired = false,
    this.debounceTime = 600,
  });

  @override
  State<CustomGooglePlacesField> createState() => _CustomGooglePlacesFieldState();
}

class _CustomGooglePlacesFieldState extends State<CustomGooglePlacesField> {
  final GooglePlacesService _placesService = GooglePlacesService();
  Timer? _debounce;
  List<PlacePrediction> _lastOptions = [];
  
  // To track if the text change was due to selection (avoid re-searching)
  bool _isSelection = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<Iterable<PlacePrediction>> _search(String text) async {
    if (text.isEmpty) return [];
    if (_isSelection) {
      _isSelection = false;
      return _lastOptions; // Return previous options or empty to avoid flicker, but usually overlay closes.
    }

    // Create a completer to return a future that resolves only when debounce finishes
    final completer = Completer<Iterable<PlacePrediction>>();

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(Duration(milliseconds: widget.debounceTime), () async {
      try {
        if (!mounted) return;
        final results = await _placesService.getPredictions(text);
        if (!mounted) return;
        
        _lastOptions = results;
        if (!completer.isCompleted) completer.complete(results);
      } catch (e) {
        if (kDebugMode) debugPrint('Error searching places: $e');
        if (!completer.isCompleted) completer.complete([]);
      }
    });

    return completer.future;
  }

  void _onSelected(PlacePrediction prediction) async {
    _isSelection = true; // Prevent immediate re-search on text update
    
    // Update text field
    widget.textEditingController.text = prediction.description;
    widget.textEditingController.selection = TextSelection.fromPosition(
      TextPosition(offset: prediction.description.length),
    );

    // Call itemClick callback
    widget.itemClick(prediction);
    
    // Unfocus to close keyboard
    FocusScope.of(context).unfocus();

    // Fetch details (Lat/Lng)
    try {
      final detailedPrediction = await _placesService.getPlaceDetails(prediction);
      if (detailedPrediction != null) {
        widget.getPlaceDetailWithLatLng(detailedPrediction);
      } else {
        // Fallback if details fail, pass original prediction
        widget.getPlaceDetailWithLatLng(prediction);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error getting place details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top label
        if (widget.topLabelText != null) ...[
          Row(
            children: [
              Text(
                widget.topLabelText!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              if (widget.isRequired)
                Text(
                  ' *',
                  style: TextStyle(color: cs.error, fontWeight: FontWeight.bold),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],

        // Autocomplete Field
        LayoutBuilder(
          builder: (context, constraints) {
            return RawAutocomplete<PlacePrediction>(
              textEditingController: widget.textEditingController,
              focusNode: FocusNode(), // Internal focus node
              
              // Search logic
              optionsBuilder: (TextEditingValue textEditingValue) {
                return _search(textEditingValue.text);
              },

              // Display string (what appears in text field after selection)
              displayStringForOption: (PlacePrediction option) => option.description,

              // Selection handler
              onSelected: _onSelected,

              // Custom Text Field View
              fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
                return TextField(
                  controller: textController,
                  focusNode: focusNode,
                  onSubmitted: (value) => onFieldSubmitted(),
                  decoration: InputDecoration(
                    hintText: widget.hintText ?? 'Search for address',
                    hintStyle: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: AppColors.inputHintText,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(
                        width: 1,
                        color: AppColors.borderLightGray,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(
                        color: cs.primary,
                        width: 1,
                      ),
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Icon(Icons.location_on_outlined, color: AppColors.grey600, size: 20),
                    ),
                  ),
                );
              },

              // Custom Options (Dropdown) View
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4.0,
                    color: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: 250,
                        maxWidth: constraints.maxWidth,
                      ),
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1, 
                          thickness: 1, 
                          color: AppColors.borderLightGray
                        ),
                        itemBuilder: (context, index) {
                          final option = options.elementAt(index);
                          return InkWell(
                            onTap: () => onSelected(option),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: AppColors.brandGreen,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      option.description,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
