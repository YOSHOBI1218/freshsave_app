// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:freshsave_app/auth/splash_screen.dart';

// import '../../auth/splash_screen.dart';
// import '../listings/listings_screen.dart';
// import '../reservations/reservations_screen.dart';
// import '../donations/donations_screen.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _index = 0;

//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   Future<void> _logout() async {
//     // Show confirmation dialog
//     final shouldLogout = await showDialog<bool>(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text('Logout'),
//           content: const Text('Are you sure you want to logout?'),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context, false);
//               },
//               child: const Text('Cancel'),
//             ),
//             FilledButton(
//               onPressed: () {
//                 Navigator.pop(context, true);
//               },
//               child: const Text('Logout'),
//             ),
//           ],
//         );
//       },
//     );

//     if (shouldLogout != true) return;

//     try {
//       await _auth.signOut();

//       if (!mounted) return;

//       // Go back to SplashScreen/Login flow
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(
//           builder: (_) => const SplashScreen(),
//         ),
//         (route) => false,
//       );
//     } catch (e) {
//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Logout failed: $e'),
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final User? user = _auth.currentUser;

//     // User is not logged in
//     if (user == null) {
//       return const Scaffold(
//         body: Center(
//           child: Text('Please login first'),
//         ),
//       );
//     }

//     final String userId = user.uid;

//     return FutureBuilder<DocumentSnapshot>(
//       future: _firestore.collection('users').doc(userId).get(),
//       builder: (context, snapshot) {
//         // Loading
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Scaffold(
//             body: Center(
//               child: CircularProgressIndicator(),
//             ),
//           );
//         }

//         // Error
//         if (snapshot.hasError) {
//           return Scaffold(
//             body: Center(
//               child: Text(
//                 'Error loading user profile:\n${snapshot.error}',
//                 textAlign: TextAlign.center,
//               ),
//             ),
//           );
//         }

//         // User document doesn't exist
//         if (!snapshot.hasData || !snapshot.data!.exists) {
//           return Scaffold(
//             appBar: AppBar(
//               title: const Text('FreshSave'),
//               actions: [
//                 IconButton(
//                   onPressed: _logout,
//                   icon: const Icon(Icons.logout),
//                   tooltip: 'Logout',
//                 ),
//               ],
//             ),
//             body: const Center(
//               child: Text(
//                 'User profile not found.',
//                 textAlign: TextAlign.center,
//               ),
//             ),
//           );
//         }

//         final data = snapshot.data!.data() as Map<String, dynamic>;

//         // Get role
//         final String role = (data['role'] ?? 'donor').toString().toLowerCase();

//         return _buildHome(
//           context,
//           userId,
//           role,
//         );
//       },
//     );
//   }

//   Widget _buildHome(
//     BuildContext context,
//     String userId,
//     String role,
//   ) {
//     final bool isDonor = role == 'donor';
//     final bool isNgo = role == 'ngo';

//     // Safety: if role is something unexpected
//     if (!isDonor && !isNgo) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('FreshSave'),
//           actions: [
//             IconButton(
//               onPressed: _logout,
//               icon: const Icon(Icons.logout),
//               tooltip: 'Logout',
//             ),
//           ],
//         ),
//         body: Center(
//           child: Text(
//             'Unknown user role: $role',
//           ),
//         ),
//       );
//     }

//     final List<Widget> pages = [
//       ListingsScreen(
//         userId: userId,
//         role: role,
//       ),
//       ReservationsScreen(
//         consumerId: userId,
//       ),
//       DonationsScreen(
//         vendorId: userId,
//         role: role,
//       ),
//     ];

//     return Scaffold(
//       // --------------------------------------------------
//       // APP BAR
//       // --------------------------------------------------
//       appBar: AppBar(
//         title: Text(
//           isDonor ? 'FreshSave - Donor' : 'FreshSave - NGO',
//         ),
//         actions: [
//           // User information
//           Padding(
//             padding: const EdgeInsets.only(right: 4),
//             child: Center(
//               child: Text(
//                 isDonor ? 'Donor' : 'NGO',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),

//           // Logout button
//           IconButton(
//             onPressed: _logout,
//             icon: const Icon(Icons.logout),
//             tooltip: 'Logout',
//           ),
//         ],
//       ),

//       // --------------------------------------------------
//       // CURRENT PAGE
//       // --------------------------------------------------
//       body: pages[_index],

//       // --------------------------------------------------
//       // BOTTOM NAVIGATION
//       // --------------------------------------------------
//       bottomNavigationBar: NavigationBar(
//         selectedIndex: _index,
//         onDestinationSelected: (index) {
//           setState(() {
//             _index = index;
//           });
//         },
//         destinations: [
//           NavigationDestination(
//             icon: const Icon(Icons.storefront_outlined),
//             selectedIcon: const Icon(Icons.storefront),
//             label: isDonor ? 'My Listings' : 'Browse Food',
//           ),
//           const NavigationDestination(
//             icon: Icon(Icons.shopping_bag_outlined),
//             selectedIcon: Icon(Icons.shopping_bag),
//             label: 'Reservations',
//           ),
//           const NavigationDestination(
//             icon: Icon(Icons.volunteer_activism_outlined),
//             selectedIcon: Icon(Icons.volunteer_activism),
//             label: 'Donations',
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:freshsave_app/auth/splash_screen.dart';

import '../listings/listings_screen.dart';
import '../reservations/reservations_screen.dart';
import '../donations/donations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Brand palette
  static const Color _primaryGreen = Color(0xFF2E7D32);
  static const Color _lightGreen = Color(0xFF66BB6A);
  static const Color _bgColor = Color(0xFFF6F8F6);

  Future<void> _logout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.logout_rounded,
              color: Colors.redAccent,
              size: 28,
            ),
          ),
          title: const Text(
            'Logout',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: const Text(
            'Are you sure you want to logout of your account?',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.black54,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await _auth.signOut();

      if (!mounted) return;

      // Go back to SplashScreen/Login flow
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.redAccent,
          content: Text('Logout failed: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = _auth.currentUser;

    // User is not logged in
    if (user == null) {
      return Scaffold(
        backgroundColor: _bgColor,
        body: Center(
          child: Text(
            'Please login first',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final String userId = user.uid;

    return FutureBuilder<DocumentSnapshot>(
      future: _firestore.collection('users').doc(userId).get(),
      builder: (context, snapshot) {
        // Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: _bgColor,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(
                    color: _primaryGreen,
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading your profile...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Error
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: _bgColor,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        color: Colors.red[300], size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Error loading user profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${snapshot.error}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // User document doesn't exist
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Scaffold(
            backgroundColor: _bgColor,
            appBar: _buildAppBar(title: 'Food Rescute'),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person_off_outlined,
                      color: Colors.grey[400], size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'User profile not found.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;

        // Get role
        final String role = (data['role'] ?? 'donor').toString().toLowerCase();

        return _buildHome(
          context,
          userId,
          role,
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
      {required String title, List<Widget>? actions}) {
    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryGreen, _lightGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      foregroundColor: Colors.white,
      actions: actions,
    );
  }

  Widget _buildHome(
    BuildContext context,
    String userId,
    String role,
  ) {
    final bool isDonor = role == 'donor';
    final bool isNgo = role == 'ngo';

    // Safety: if role is something unexpected
    if (!isDonor && !isNgo) {
      return Scaffold(
        backgroundColor: _bgColor,
        appBar: _buildAppBar(
          title: 'Food Rescute',
          actions: [
            IconButton(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
            ),
          ],
        ),
        body: Center(
          child: Text(
            'Unknown user role: $role',
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
      );
    }

    final List<Widget> pages = [
      ListingsScreen(
        userId: userId,
        role: role,
      ),
      ReservationsScreen(
        consumerId: userId,
      ),
      DonationsScreen(
        vendorId: userId,
        role: role,
      ),
    ];

    return Scaffold(
      backgroundColor: _bgColor,

      // --------------------------------------------------
      // APP BAR
      // --------------------------------------------------
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryGreen, _lightGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  const Icon(Icons.eco_rounded, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Text(
              isDonor ? 'Food Rescute · Donor' : 'Food Rescute · NGO',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        actions: [
          // User information badge
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isDonor ? Icons.storefront : Icons.volunteer_activism,
                  size: 15,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
                Text(
                  isDonor ? 'Donor' : 'NGO',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Logout button
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            splashRadius: 22,
          ),
          const SizedBox(width: 4),
        ],
      ),

      // --------------------------------------------------
      // CURRENT PAGE
      // --------------------------------------------------
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: Container(
          key: ValueKey<int>(_index),
          child: pages[_index],
        ),
      ),

      // --------------------------------------------------
      // BOTTOM NAVIGATION
      // --------------------------------------------------
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              height: 68,
              backgroundColor: Colors.white,
              indicatorColor: _primaryGreen.withOpacity(0.12),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? _primaryGreen : Colors.grey[600],
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return IconThemeData(
                  color: selected ? _primaryGreen : Colors.grey[500],
                  size: 24,
                );
              }),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (index) {
                setState(() {
                  _index = index;
                });
              },
              elevation: 0,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.storefront_outlined),
                  selectedIcon: const Icon(Icons.storefront),
                  label: isDonor ? 'My Listings' : 'Browse Food',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.shopping_bag_outlined),
                  selectedIcon: Icon(Icons.shopping_bag),
                  label: 'Reservations',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.volunteer_activism_outlined),
                  selectedIcon: Icon(Icons.volunteer_activism),
                  label: 'Donations',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
