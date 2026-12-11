import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../domain/models/user_profile.dart';

/// ViewModel managing authentication, user profile, notifications, and saved addresses.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required AuthRepository authRepository,
    this.onLocationChanged,
    this.onSessionReset,
  }) : _authRepository = authRepository;

  final AuthRepository _authRepository;
  final ValueChanged<String>? onLocationChanged;
  final VoidCallback? onSessionReset;

  bool _notificationsEnabled = true;

  bool get isLoggedIn => _authRepository.isLoggedIn;
  bool get hasSkippedLogin => _authRepository.hasSkippedLogin;
  bool get shouldShowLoginGate => _authRepository.shouldShowLoginGate;
  UserProfile get user => _authRepository.user;
  List<SavedAddress> get addresses => _authRepository.addresses;
  SavedAddress get defaultAddress => _authRepository.defaultAddress;
  bool get notificationsEnabled => _notificationsEnabled;

  void login({String? name, String? phone, String? email}) {
    _authRepository.login(name: name, phone: phone, email: email);
    onLocationChanged?.call(_authRepository.defaultAddress.shortLocation);
    notifyListeners();
  }

  void skipLogin() {
    _authRepository.skipLogin();
    notifyListeners();
  }

  void logout() {
    _authRepository.logout();
    _notificationsEnabled = true;
    onSessionReset?.call();
    notifyListeners();
  }

  bool updateProfile({
    required String name,
    required String phone,
    required String email,
  }) {
    final ok = _authRepository.updateProfile(
      name: name,
      phone: phone,
      email: email,
    );
    if (ok) notifyListeners();
    return ok;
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
    final ok = _authRepository.addAddress(
      label: label,
      recipientName: recipientName,
      phone: phone,
      street: street,
      city: city,
      pincode: pincode,
      makeDefault: makeDefault,
    );
    if (ok) {
      onLocationChanged?.call(_authRepository.defaultAddress.shortLocation);
      notifyListeners();
    }
    return ok;
  }

  bool selectDefaultAddress(String addressId) {
    final ok = _authRepository.selectDefaultAddress(addressId);
    if (ok) {
      onLocationChanged?.call(_authRepository.defaultAddress.shortLocation);
      notifyListeners();
    }
    return ok;
  }

  void deleteAddress(String addressId) {
    _authRepository.deleteAddress(addressId);
    onLocationChanged?.call(_authRepository.defaultAddress.shortLocation);
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }
}
