import '../../domain/models/user_profile.dart';

/// Repository managing authentication state, user profile, and saved addresses.
class AuthRepository {
  bool _isLoggedIn = false;
  bool _hasSkippedLogin = false;
  int _addressSequence = 3;

  UserProfile _user = const UserProfile(
    name: 'Sahil Yadav',
    phone: '+91 98765 43210',
    email: 'sahil@shopswift.in',
    isPlusMember: true,
    superCoins: 250,
  );

  final List<SavedAddress> _addresses = <SavedAddress>[
    const SavedAddress(
      id: 'addr_1',
      label: 'Home',
      recipientName: 'Sahil Yadav',
      phone: '+91 98765 43210',
      street: '42 MG Road, Indiranagar',
      city: 'Bengaluru',
      pincode: '560001',
      isDefault: true,
    ),
    const SavedAddress(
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

  void logout() {
    _isLoggedIn = false;
    _hasSkippedLogin = false;
  }

  void updateProfile({
    required String name,
    required String phone,
    required String email,
  }) {
    _user = _user.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
    );
  }

  void addAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String street,
    required String city,
    required String pincode,
    bool makeDefault = true,
  }) {
    if (makeDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
    _addresses.add(
      SavedAddress(
        id: 'addr_${_addressSequence++}',
        label: label.trim(),
        recipientName: recipientName.trim(),
        phone: phone.trim(),
        street: street.trim(),
        city: city.trim(),
        pincode: pincode.trim(),
        isDefault: makeDefault || _addresses.isEmpty,
      ),
    );
  }

  void selectDefaultAddress(String addressId) {
    for (var i = 0; i < _addresses.length; i++) {
      _addresses[i] = _addresses[i].copyWith(
        isDefault: _addresses[i].id == addressId,
      );
    }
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
