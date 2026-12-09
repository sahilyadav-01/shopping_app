/// Immutable domain model representing a saved delivery address.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.street,
    required this.city,
    required this.pincode,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String street;
  final String city;
  final String pincode;
  final bool isDefault;

  String get shortLocation => '$city $pincode';

  String get fullAddress => '$label • $street, $city $pincode';

  SavedAddress copyWith({
    String? id,
    String? label,
    String? recipientName,
    String? phone,
    String? street,
    String? city,
    String? pincode,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      recipientName: recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

/// Immutable domain model representing the signed-in user profile.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    this.isPlusMember = true,
    this.superCoins = 250,
  });

  final String name;
  final String phone;
  final String email;
  final bool isPlusMember;
  final int superCoins;

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    bool? isPlusMember,
    int? superCoins,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isPlusMember: isPlusMember ?? this.isPlusMember,
      superCoins: superCoins ?? this.superCoins,
    );
  }
}
