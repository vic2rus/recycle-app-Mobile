import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../dashboard/data/models/agent_submission_model.dart';
import '../../domain/repositories/review_repository.dart';
import '../../../../../core/network/network_exceptions.dart';

/// Enum representing different review states for UI management.
enum ReviewState {
  initial,
  searching,
  searchSuccess,
  searchError,
  accepting,
  hijacking,
  rejecting,
  approving,
  updating,
  generatingOtp,
  verifyingOtp,
  success,
  error,
}

/// Provider for managing agent review workflow state and operations.
class ReviewProvider extends ChangeNotifier {
  final ReviewRepository _repository;
  bool _disposed = false;

  ReviewProvider({required ReviewRepository repository})
      : _repository = repository;

  // Private state variables
  ReviewState _state = ReviewState.initial;
  AgentSubmissionModel? _submission;
  String? _errorMessage;
  Timer? _debounceTimer;
  String _searchQuery = '';
  final Map<int, int> _quantityChanges = {}; // itemId -> new quantity

  // Public getters
  ReviewState get state => _state;
  AgentSubmissionModel? get submission => _submission;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isSearching => _state == ReviewState.searching;
  bool get isAccepting => _state == ReviewState.accepting;
  bool get isHijacking => _state == ReviewState.hijacking;
  bool get isRejecting => _state == ReviewState.rejecting;
  bool get isApproving => _state == ReviewState.approving;
  bool get isUpdating => _state == ReviewState.updating;
  bool get isGeneratingOtp => _state == ReviewState.generatingOtp;
  bool get isVerifyingOtp => _state == ReviewState.verifyingOtp;
  bool get hasSubmission => _submission != null;
  bool get hasChanges => _quantityChanges.isNotEmpty;

  /// Get quantity for specific item (returns changed quantity if available, otherwise original).
  int getQuantity(int itemId) {
    if (_quantityChanges.containsKey(itemId)) {
      return _quantityChanges[itemId]!;
    }
    // Find original quantity from submission
    final item = _submission?.items?.firstWhere((i) => i.id == itemId);
    return item?.quantity ?? 0;
  }

  /// Update quantity for specific item.
  void updateQuantity(int itemId, int newQuantity) {
    if (_disposed) return;
    
    // Find original quantity
    final item = _submission?.items?.firstWhere((i) => i.id == itemId);
    final originalQuantity = item?.quantity ?? 0;
    
    if (newQuantity == originalQuantity) {
      // Remove from changes if reverting to original
      _quantityChanges.remove(itemId);
    } else {
      // Track the change
      _quantityChanges[itemId] = newQuantity;
    }
    
    notifyListeners();
  }

  /// Search for submission with debounce.
  /// Only performs search if query has at least 5 characters.
  void searchSubmission(String query) {
    if (_disposed) return;

    _searchQuery = query.trim();
    
    // Cancel previous timer
    _debounceTimer?.cancel();

    if (_searchQuery.isEmpty) {
      _clearSubmission();
      return;
    }

    // Require at least 5 characters before searching
    if (_searchQuery.length < 5) {
      _clearSubmission();
      _clearError();
      _setState(ReviewState.initial);
      return;
    }

    // Set up new timer for 1 second debounce
    _debounceTimer = Timer(const Duration(seconds: 1), () {
      _performSearch();
    });
  }

  /// Perform actual search after debounce.
  Future<void> _performSearch() async {
    if (_disposed) return;

    _setState(ReviewState.searching);
    _clearError();

    try {
      final submission = await _repository.lookupSubmission(_searchQuery);

      if (_disposed) return;

      _submission = submission;
      _quantityChanges.clear(); // Reset changes for new submission
      _setState(ReviewState.searchSuccess);
    } catch (e) {
      if (_disposed) return;

      if (kDebugMode) {
        print('Review search error: ${e.toString()}');
      }
      
      // Extract user-friendly error message
      String errorMessage = 'Submission not found';
      
      if (e is NetworkException) {
        if (e.statusCode == 404) {
          errorMessage = 'No submission found with ID: $_searchQuery';
        } else {
          errorMessage = e.message.isNotEmpty 
              ? e.message 
              : 'Failed to search submission. Please try again.';
        }
      }
      
      _setError(errorMessage);
      _setState(ReviewState.searchError);
    }
  }

  /// Accept submission and assign to agent.
  Future<bool> acceptSubmission() async {
    if (_disposed || _submission == null) return false;

    _setState(ReviewState.accepting);
    _clearError();

    try {
      // Before accepting, preserve current quantities in _quantityChanges
      // This ensures quantities are not lost when API returns updated submission
      if (_submission!.items != null) {
        for (final item in _submission!.items!) {
          // Only save to _quantityChanges if not already there
          if (!_quantityChanges.containsKey(item.id)) {
            _quantityChanges[item.id] = item.quantity;
          }
        }
      }
      
      final acceptedSubmission = await _repository.acceptSubmission(_submission!.id);

      if (_disposed) return false;

      if (kDebugMode) {
        print('Accept submission response - ID: ${acceptedSubmission.id}, Status: ${acceptedSubmission.status}, Items count: ${acceptedSubmission.items?.length ?? 0}');
      }

      // If the accept response doesn't include items (some APIs only return status updates),
      // preserve the items from the original submission
      if (acceptedSubmission.items == null || acceptedSubmission.items!.isEmpty) {
        if (kDebugMode) {
          print('Accept response has no items, preserving original items from cached submission');
        }
        
        // Keep the original submission but update it to show in_review status
        // This ensures all items and data are preserved
        _submission = AgentSubmissionModel(
          id: _submission!.id,
          dropoffId: _submission!.dropoffId,
          status: 'in_review', // Update status to in_review after accepting
          createdAt: _submission!.createdAt,
          itemsCount: _submission!.itemsCount,
          proposedTotalPoints: _submission!.proposedTotalPoints,
          cappedTotalPoints: _submission!.cappedTotalPoints,
          customer: _submission!.customer,
          imagePath: _submission!.imagePath,
          location: _submission!.location,
          items: _submission!.items, // Preserve all items
          type: _submission!.type,
          pickupLocation: _submission!.pickupLocation,
          pickupAddressLine: _submission!.pickupAddressLine,
          pickupLatitude: _submission!.pickupLatitude,
          pickupLongitude: _submission!.pickupLongitude,
          pickupNotes: _submission!.pickupNotes,
          assignedAgentId: acceptedSubmission.assignedAgentId ?? _submission!.assignedAgentId,
          assignedAgentName: acceptedSubmission.assignedAgentName ?? _submission!.assignedAgentName,
        );
      } else {
        _submission = acceptedSubmission;
      }
      
      // Don't clear _quantityChanges here - keep agent's edits for confirmation step
      _setState(ReviewState.searchSuccess);
      return true;
    } catch (e) {
      if (_disposed) return false;

      if (kDebugMode) {
        print('Accept submission error: ${e.toString()}');
      }
      
      // Extract user-friendly error message
      String errorMessage = 'Failed to accept submission';
      
      if (e is NetworkException) {
        errorMessage = e.message.isNotEmpty 
            ? e.message 
            : 'Failed to accept submission. Please try again.';
      }
      
      _setError(errorMessage);
      _setState(ReviewState.error);
      return false;
    }
  }

  /// Hijack submission from another agent (when status is pending).
  Future<bool> hijackSubmission() async {
    if (_disposed || _submission == null) return false;

    _setState(ReviewState.hijacking);
    _clearError();

    try {
      final hijackedSubmission = await _repository.hijackSubmission(_submission!.id);

      if (_disposed) return false;

      _submission = hijackedSubmission;
      _quantityChanges.clear();
      _setState(ReviewState.searchSuccess);
      return true;
    } catch (e) {
      if (_disposed) return false;

      if (kDebugMode) {
        print('Hijack submission error: ${e.toString()}');
      }
      
      String errorMessage = 'Failed to hijack submission';
      
      if (e is NetworkException) {
        errorMessage = e.message.isNotEmpty 
            ? e.message 
            : 'Failed to hijack submission. Please try again.';
      }
      
      _setError(errorMessage);
      _setState(ReviewState.error);
      return false;
    }
  }

  /// Reject submission (when status is in_review).
  Future<bool> rejectSubmission(String reason) async {
    if (_disposed || _submission == null) return false;

    _setState(ReviewState.rejecting);
    _clearError();

    try {
      final rejectedSubmission = await _repository.rejectSubmission(_submission!.id, reason);

      if (_disposed) return false;

      _submission = rejectedSubmission;
      _setState(ReviewState.searchSuccess);
      return true;
    } catch (e) {
      if (_disposed) return false;

      if (kDebugMode) {
        print('Reject submission error: ${e.toString()}');
      }
      
      String errorMessage = 'Failed to reject submission';
      
      if (e is NetworkException) {
        errorMessage = e.message.isNotEmpty 
            ? e.message 
            : 'Failed to reject submission. Please try again.';
      }
      
      _setError(errorMessage);
      _setState(ReviewState.error);
      return false;
    }
  }

  /// Approve submission (when status is in_review).
  Future<bool> approveSubmission() async {
    if (_disposed || _submission == null) return false;

    _setState(ReviewState.approving);
    _clearError();

    try {
      final approvedSubmission = await _repository.approveSubmission(_submission!.id);

      if (_disposed) return false;

      _submission = approvedSubmission;
      _setState(ReviewState.searchSuccess);
      return true;
    } catch (e) {
      if (_disposed) return false;

      if (kDebugMode) {
        print('Approve submission error: ${e.toString()}');
      }
      
      String errorMessage = 'Failed to approve submission';
      
      if (e is NetworkException) {
        errorMessage = e.message.isNotEmpty 
            ? e.message 
            : 'Failed to approve submission. Please try again.';
      }
      
      _setError(errorMessage);
      _setState(ReviewState.error);
      return false;
    }
  }

  /// Confirm submission - update items if needed, then generate OTP.
  Future<bool> confirmSubmission() async {
    if (_disposed || _submission == null) return false;

    try {
      // Only update items if there are changes
      if (_quantityChanges.isNotEmpty && _submission!.items != null && _submission!.items!.isNotEmpty) {
        _setState(ReviewState.updating);
        
        if (kDebugMode) {
          print('Updating items with changes: $_quantityChanges');
        }
        
        // Build update payload with current quantities
        final itemsToUpdate = _submission!.items!.map((item) {
          final quantity = getQuantity(item.id);
          return {
            'item_id': item.id,
            'quantity': quantity,
          };
        }).toList();

        await _repository.updateSubmissionItems(
          submissionId: _submission!.id,
          items: itemsToUpdate,
          forceTakeover: false,
        );
        
        if (kDebugMode) {
          print('Items updated successfully');
        }
      } else {
        if (kDebugMode) {
          print('No item changes to update, proceeding to OTP generation');
        }
      }

      // Generate OTP
      _setState(ReviewState.generatingOtp);
      await _repository.generateOtp(_submission!.id);

      if (_disposed) return false;

      return true;
    } catch (e) {
      if (_disposed) return false;

      if (kDebugMode) {
        print('Confirm submission error: ${e.toString()}');
      }
      
      // Extract user-friendly error message
      String errorMessage = 'Failed to confirm submission';
      
      if (e is NetworkException) {
        // Handle specific status codes with user-friendly messages
        if (e.statusCode == 409) {
          errorMessage = e.message.isNotEmpty 
              ? e.message 
              : 'This submission cannot be updated. It may have already been processed or is not in a valid state for changes.';
        } else {
          errorMessage = e.message.isNotEmpty 
              ? e.message 
              : 'Failed to confirm submission. Please try again.';
        }
      } else {
        errorMessage = 'Failed to confirm submission. Please try again.';
      }
      
      _setError(errorMessage);
      _setState(ReviewState.error);
      return false;
    }
  }

  /// Verify OTP and complete submission.
  Future<AgentSubmissionModel?> verifyOtpAndComplete(String otpCode) async {
    if (_disposed || _submission == null) return null;

    _setState(ReviewState.verifyingOtp);
    _clearError();

    try {
      final approvedSubmission = await _repository.verifyOtp(
        submissionId: _submission!.id,
        otpCode: otpCode,
      );

      if (_disposed) return null;

      // Calculate total points from items with updated quantities
      int calculatedPoints = 0;
      if (_submission!.items != null) {
        for (final item in _submission!.items!) {
          final quantity = getQuantity(item.id); // Get the actual quantity used
          calculatedPoints += (item.pointsPerUnit * quantity);
        }
      }

      if (kDebugMode) {
        print('OTP verified - Calculated points: $calculatedPoints, API points: ${approvedSubmission.displayPoints}');
      }

      // Create updated items list with quantities from _quantityChanges
      // This ensures the success page displays the correct quantities edited by the agent
      List<SubmissionItem>? updatedItems;
      if (_submission!.items != null) {
        updatedItems = _submission!.items!.map((item) {
          final updatedQuantity = getQuantity(item.id);
          return SubmissionItem(
            id: item.id,
            materialId: item.materialId,
            quantity: updatedQuantity, // Use updated quantity from agent edits
            bundleQuantity: item.bundleQuantity,
            pointsPerUnit: item.pointsPerUnit,
            computedPoints: item.pointsPerUnit * updatedQuantity, // Recalculate computed points
            imageUrl: item.imageUrl,
            notes: item.notes,
            material: item.material,
          );
        }).toList();
      }

      // Return a submission with the correct calculated points and updated item quantities
      final finalSubmission = AgentSubmissionModel(
        id: approvedSubmission.id,
        dropoffId: approvedSubmission.dropoffId,
        status: approvedSubmission.status,
        createdAt: approvedSubmission.createdAt,
        itemsCount: updatedItems?.length ?? approvedSubmission.itemsCount,
        proposedTotalPoints: calculatedPoints, // Use calculated points
        cappedTotalPoints: calculatedPoints, // Use calculated points
        customer: approvedSubmission.customer,
        imagePath: approvedSubmission.imagePath,
        location: approvedSubmission.location,
        items: updatedItems, // Include items with updated quantities for display
        type: approvedSubmission.type,
        pickupLocation: approvedSubmission.pickupLocation,
        pickupAddressLine: _submission!.pickupAddressLine,
        pickupLatitude: _submission!.pickupLatitude,
        pickupLongitude: _submission!.pickupLongitude,
        pickupNotes: _submission!.pickupNotes,
      );

      _submission = finalSubmission;
      _setState(ReviewState.success);
      return finalSubmission;
    } catch (e) {
      if (_disposed) return null;

      if (kDebugMode) {
        print('OTP verification error: ${e.toString()}');
      }
      
      // Extract user-friendly error message
      String errorMessage = 'Invalid OTP or verification failed';
      
      if (e is NetworkException) {
        errorMessage = e.message.isNotEmpty 
            ? e.message 
            : 'Invalid OTP or verification failed. Please try again.';
      }
      
      _setError(errorMessage);
      _setState(ReviewState.error);
      return null;
    }
  }

  /// Clear current submission and reset state.
  void _clearSubmission() {
    if (_disposed) return;
    _submission = null;
    _quantityChanges.clear();
    _setState(ReviewState.initial);
  }

  /// Clear submission and search (public method for resetting).
  void clearSearch() {
    if (_disposed) return;
    _searchQuery = '';
    _clearSubmission();
    _clearError();
  }

  /// Reset state after completing a workflow (to start fresh).
  void reset() {
    if (_disposed) return;
    _searchQuery = '';
    _submission = null;
    _quantityChanges.clear();
    _debounceTimer?.cancel();
    _clearError();
    _setState(ReviewState.initial);
  }

  // Private helper methods
  void _setState(ReviewState newState) {
    if (_disposed) return;
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
  }

  void _clearError() {
    _errorMessage = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}

