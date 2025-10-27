/// Request model for updating customer profile information.
class UpdateProfileRequestModel {
  final String firstName;
  final String lastName;
  final String phone;
  final String? avatarBase64; // Should include data URI prefix if present
  final String? gender; // "male" or "female"

  const UpdateProfileRequestModel({
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.avatarBase64,
    this.gender,
  });

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      if (avatarBase64 != null && avatarBase64!.isNotEmpty)
        'avatar_base64': avatarBase64,
      if (gender != null && gender!.isNotEmpty) 'gender': gender,
    };
  }
}