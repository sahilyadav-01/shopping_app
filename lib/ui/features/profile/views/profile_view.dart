import 'package:flutter/material.dart';

import '../../cart/view_models/cart_view_model.dart';
import '../../home/view_models/home_view_model.dart';
import '../view_models/profile_view_model.dart';

/// Flipkart-inspired Account & Profile screen with saved locations and settings.
class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.profileViewModel,
    required this.homeViewModel,
    required this.cartViewModel,
    required this.onOpenOrders,
    required this.onOpenWishlist,
  });

  final ProfileViewModel profileViewModel;
  final HomeViewModel homeViewModel;
  final CartViewModel cartViewModel;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenWishlist;

  Future<void> _showAddAddressSheet(BuildContext context) async {
    if (!profileViewModel.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please sign in to add delivery addresses'),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddAddressSheet(profileViewModel: profileViewModel),
    );
  }

  Future<void> _showEditProfileSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProfileSheet(profileViewModel: profileViewModel),
    );
  }

  Future<void> _showCouponsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Available Coupons',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                ListTile(
                  leading: Icon(Icons.local_offer_rounded, color: Color(0xFF16A34A)),
                  title: Text('SAVE10', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Get 10% off on any order in Cart'),
                ),
                ListTile(
                  leading: Icon(Icons.local_offer_rounded, color: Color(0xFFE65100)),
                  title: Text('WELCOME20', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Flat \$20 off on orders \$100 and above'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPolicyDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Terms & Privacy Policy'),
          content: const Text(
            'ShopSwift is a demo marketplace app by Sahil Yadav. '
            'All product listings, promo codes, and checkout flows run locally '
            'in-memory with no external data collection or real payments.',
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Account',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          profileViewModel,
          homeViewModel,
          cartViewModel,
        ]),
        builder: (context, _) {
          final user = profileViewModel.user;
          final isLoggedIn = profileViewModel.isLoggedIn;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              // User Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          isLoggedIn && user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : 'G',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    isLoggedIn
                                        ? 'Hey! ${user.name}'
                                        : 'Guest Shopper',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (user.isPlusMember && isLoggedIn) ...<Widget>[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFC107),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'PLUS',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isLoggedIn
                                  ? '${user.phone} • ${user.email}'
                                  : 'Sign in for personalized orders & addresses',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (isLoggedIn) ...<Widget>[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.monetization_on_rounded,
                                      size: 14,
                                      color: Color(0xFFD97706),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${user.superCoins} SuperCoins',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (isLoggedIn)
                        IconButton(
                          tooltip: 'Edit profile',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _showEditProfileSheet(context),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Flipkart 2x2 Quick Action Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.5,
                children: <Widget>[
                  _QuickActionTile(
                    icon: Icons.inventory_2_outlined,
                    label: 'Orders (${cartViewModel.orders.length})',
                    onTap: onOpenOrders,
                  ),
                  _QuickActionTile(
                    icon: Icons.favorite_border_rounded,
                    label: 'Wishlist (${homeViewModel.favoriteIds.length})',
                    onTap: onOpenWishlist,
                  ),
                  _QuickActionTile(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Coupons',
                    onTap: () => _showCouponsSheet(context),
                  ),
                  _QuickActionTile(
                    icon: Icons.headset_mic_outlined,
                    label: 'Help Center',
                    onTap: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('24/7 Support: support@shopswift.in'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Saved Addresses & Locations
              Row(
                children: <Widget>[
                  Text(
                    'Saved Addresses & Location',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    key: const Key('add_address_btn'),
                    onPressed: () => _showAddAddressSheet(context),
                    icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                    label: const Text('Add New'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...profileViewModel.addresses.map((address) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(
                      address.isDefault
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: address.isDefault
                          ? theme.colorScheme.primary
                          : null,
                    ),
                    title: Row(
                      children: <Widget>[
                        Text(
                          address.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (address.isDefault) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'DEFAULT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      '${address.recipientName} • ${address.street}, ${address.city} ${address.pincode}',
                    ),
                    trailing: isLoggedIn && profileViewModel.addresses.length > 1
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () =>
                                profileViewModel.deleteAddress(address.id),
                          )
                        : null,
                    onTap: () =>
                        profileViewModel.selectDefaultAddress(address.id),
                  ),
                );
              }),
              const SizedBox(height: 12),

              // Account Settings
              Text(
                'Account Settings',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Order & Deal Notifications'),
                      value: profileViewModel.notificationsEnabled,
                      onChanged: profileViewModel.toggleNotifications,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.policy_outlined),
                      title: const Text('Terms & Privacy Policy'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showPolicyDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('logout_btn'),
                  onPressed: profileViewModel.logout,
                  icon: Icon(
                    isLoggedIn ? Icons.logout_rounded : Icons.login_rounded,
                  ),
                  label: Text(isLoggedIn ? 'Log Out' : 'Sign In / Switch Account'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet({required this.profileViewModel});

  final ProfileViewModel profileViewModel;

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final TextEditingController _labelController =
      TextEditingController(text: 'Home');
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.profileViewModel.user.name);
    _phoneController =
        TextEditingController(text: widget.profileViewModel.user.phone);
  }

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _save() {
    final ok = widget.profileViewModel.addAddress(
      label: _labelController.text.trim().isEmpty
          ? 'Home'
          : _labelController.text,
      recipientName: _nameController.text,
      phone: _phoneController.text,
      street: _streetController.text,
      city: _cityController.text,
      pincode: _pincodeController.text,
    );
    if (!ok) {
      setState(() {
        _errorText =
            'Enter valid name, 10-digit phone, street, city, and 6-digit pincode';
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Add Delivery Address',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('addr_label_field'),
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Label (Home, Work, Other)',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Recipient Name',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('addr_street_field'),
              controller: _streetController,
              decoration: const InputDecoration(
                labelText: 'House / Street / Area',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    key: const Key('addr_city_field'),
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('addr_pincode_field'),
                    controller: _pincodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Pincode',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('save_address_btn'),
                onPressed: _save,
                child: const Text('Save & Set as Default'),
              ),
            ),
            if (_errorText != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profileViewModel});

  final ProfileViewModel profileViewModel;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.profileViewModel.user.name);
    _phoneController =
        TextEditingController(text: widget.profileViewModel.user.phone);
    _emailController =
        TextEditingController(text: widget.profileViewModel.user.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    final ok = widget.profileViewModel.updateProfile(
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
    );
    if (!ok) {
      setState(() {
        _errorText = 'Enter valid name, 10-digit phone, and email address';
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Edit Profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Save Profile'),
              ),
            ),
            if (_errorText != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
