import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../shared/widgets/editorial_top_utility_bar.dart';
import 'home_tokens.dart';

/// Shared Stitch utility action strip (Wallet INR pill, Shopping Bag + count
/// badge, Profile avatar Account menu, and interactive Notification Bell).
class HomeHeaderUtilityActions extends StatelessWidget {
  const HomeHeaderUtilityActions({
    super.key,
    required this.tokens,
    required this.cashBalance,
    required this.cartCount,
    required this.userInitials,
    this.avatarBytes,
    this.unreadNotifications,
    this.userName,
    this.userSign,
    this.showNotifications = false,
    this.trailingActions = const [],
  });

  final HomeTokens tokens;
  final double cashBalance;
  final int cartCount;
  final String userInitials;
  final Uint8List? avatarBytes;
  final int? unreadNotifications;
  final String? userName;
  final String? userSign;
  final bool showNotifications;
  final List<Widget> trailingActions;

  @override
  Widget build(BuildContext context) {
    return EditorialTopUtilityStrip(
      tokens: tokens,
      showTokens: false,
      showNotifications: showNotifications,
      cashBalanceOverride: cashBalance,
      cartCountOverride: cartCount,
      unreadNotificationsOverride: unreadNotifications,
      userInitialsOverride: userInitials,
      avatarBytesOverride: avatarBytes,
      userNameOverride: userName,
      userSignOverride: userSign,
      trailingActions: trailingActions,
    );
  }
}

/// Sticky Stitch Top App Bar for mobile viewports (`< 600px`).
class HomeMobileTopBar extends StatelessWidget {
  const HomeMobileTopBar({
    super.key,
    required this.tokens,
    required this.cashBalance,
    required this.cartCount,
    required this.userInitials,
    this.avatarBytes,
    this.onBrandTap,
  });

  final HomeTokens tokens;
  final double cashBalance;
  final int cartCount;
  final String userInitials;
  final Uint8List? avatarBytes;
  final VoidCallback? onBrandTap;

  @override
  Widget build(BuildContext context) {
    return EditorialBrandTopBar(
      tokens: tokens,
      cashBalance: cashBalance,
      cartCount: cartCount,
      userInitials: userInitials,
      avatarBytes: avatarBytes,
      showNotifications: true,
      onBrandTap: onBrandTap,
    );
  }
}
