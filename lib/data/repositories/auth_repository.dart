import '../../domain/models/user_profile.dart';

/// Repository managing authentication state, user profile, and saved addresses.
class AuthRepository {
  static const String demoOtp = '1234';

  bool _isLoggedIn = false;
  bool _hasSkippedLogin = false;
  int _addressSequence = 3;

  UserProfile _user = _defaultUser;
  List<SavedAddress> _addresses = List<SavedAddress>.from(_defaultAddresses);

  static const UserProfile _defaultUser = UserProfile(
    name: 'Sahil Yadav',
    phone: '+91 98765 43210',
    email: 'sahil@shopswift.in',
    isPlusMember: true,
    superCoins: 250,
  );

  static const List<SavedAddress> _defaultAddresses = <SavedAddress>[
    SavedAddress(
      id: 'addr_1',
      label: 'Home',
      recipientName: 'Sahil Yadav',
      phone: '+91 98765 43210',
      street: '42 MG Road, Indiranagar',
      city: 'Bengaluru',
      pincode: '560001',
      isDefault: true,
    ),
    SavedAddress(
      id: 'addr_2',
      label: 'Work',
      recipientName: 'Sahil Yadav',
      phone: '+91 98765 43210',
      street: 'Tech Park, Outer Ring Rd',
      city: 'Bengaluru',
      pincode: '560103',
      isDefault: false,
    ),
  ];

  bool get isLoggedIn => _isLoggedIn;
  bool get hasSkippedLogin => _hasSkippedLogin;
  bool get shouldShowLoginGate => !_isLoggedIn && !_hasSkippedLogin;
  UserProfile get user => _user;
  List<SavedAddress> get addresses => List<SavedAddress>.unmodifiable(_addresses);

  SavedAddress get defaultAddress => _addresses.firstWhere(
        (a) => a.isDefault,
        orElse: () => _addresses.first,
      );

  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  static bool isValidPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 || (digits.length == 12 && digits.startsWith('91'));
  }

  static bool isValidPincode(String pincode) {
    return RegExp(r'^\d{6}$').hasMatch(pincode.trim());
  }

  void login({String? name, String? phone, String? email}) {
    _isLoggedIn = true;
    _hasSkippedLogin = false;
    _user = _user.copyWith(
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : null,
      phone: (phone != null && phone.trim().isNotEmpty) ? phone.trim() : null,
      email: (email != null && email.trim().isNotEmpty) ? email.trim() : null,
    );
  }

  void skipLogin() {
    _hasSkippedLogin = true;
  }

  /// Logs out and resets session-scoped profile and addresses.
  void logout() {
    _isLoggedIn = false;
    _hasSkippedLogin = false;
    _user = _defaultUser;
    _addresses = List<SavedAddress>.from(_defaultAddresses);
    _addressSequence = 3;
  }

  bool updateProfile({
    required String name,
    required String phone,
    required String email,
  }) {
    if (name.trim().isEmpty || !isValidPhone(phone) || !isValidEmail(email)) {
      return false;
    }
    _user = _user.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
    );
    return true;
  }

  bool addAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String street,
    required String city,
    required String pincode,
    bool makeDefault = true,
  }) {
    if (recipientName.trim().isEmpty ||
        !isValidPhone(phone) ||
        street.trim().isEmpty ||
        city.trim().isEmpty ||
        !isValidPincode(pincode)) {
      return false;
    }
    if (makeDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
    _addresses.add(
      SavedAddress(
        id: 'addr_${_addressSequence++}',
        label: label.trim().isEmpty ? 'Home' : label.trim(),
        recipientName: recipientName.trim(),
        phone: phone.trim(),
        street: street.trim(),
        city: city.trim(),
        pincode: pincode.trim(),
        isDefault: makeDefault || _addresses.isEmpty,
      ),
    );
    return true;
  }

  bool selectDefaultAddress(String addressId) {
    final exists = _addresses.any((a) => a.id == addressId);
    if (!exists) return false;
    for (var i = 0; i < _addresses.length; i++) {
      _addresses[i] = _addresses[i].copyWith(
        isDefault: _addresses[i].id == addressId,
      );
    }
    return true;
  }

  void deleteAddress(String addressId) {
    if (_addresses.length <= 1) return;
    final wasDefault =
        _addresses.any((a) => a.id == addressId && a.isDefault);
    _addresses.removeWhere((a) => a.id == addressId);
    if (wasDefault && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
  }
}
