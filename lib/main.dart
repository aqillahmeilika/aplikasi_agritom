import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// THEME & MODELS
import 'theme.dart';
import 'model/cart.dart';
import 'model/product_notifier.dart';

// DATABASE
import 'db/db_helper.dart';
import 'db/db_initializer.dart';

// SERVICES
import 'services/auth_service.dart';

// CORE PAGES
import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/category_page.dart';
import 'pages/fresh_list_page.dart';
import 'pages/processed_list_page.dart';
import 'pages/product_detail_page.dart';
import 'pages/cart_page.dart';
import 'pages/order_confirm_page.dart';
import 'pages/payment_success_page.dart';
import 'pages/order_status_detail_page.dart';

// USER PAGES
import 'pages/register_page.dart' as reg;
import 'pages/profile_page.dart' as prof;
import 'pages/register_succes_page.dart';
import 'pages/notification_page.dart';
import 'pages/user_info_page.dart';
import 'pages/user_orders_page.dart';
import 'pages/user_orders_detailed_page.dart';

// ADMIN PAGES
import 'pages/admin_dashboard_page.dart';
import 'pages/admin_users_page.dart';
import 'pages/admin_products_page.dart';
import 'pages/admin_orders_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init database
  final db = DbHelper();
  await db.database;

  // Init seeder & auth
  final initializer = DbInitializer();
  final auth = AuthService();

  try {
    await initializer.seedData();

    // === ADMIN DEFAULT ACCOUNT ===
    const adminEmail = 'admin@agritom.com';
    const adminPassword = 'admin123';
    const adminName = 'Admin';

    final adminExists = await auth.isEmailExists(adminEmail);

    if (!adminExists) {
      final id = await auth.registerUser(
        adminName,
        adminEmail,
        adminPassword,
        isAdmin: true,
      );
      debugPrint("Admin created with ID: $id");
    } else {
      debugPrint("Admin already exists");
    }

    // Ensure at least one active admin
    final allUsers = await db.getAllUsers();
    final hasAdmin = allUsers.any(
      (u) => (u['isAdmin'] ?? 0) == 1 && (u['active'] ?? 1) == 1,
    );

    if (!hasAdmin && allUsers.isNotEmpty) {
      await auth.setUserAdmin(allUsers.first['id'], true);
      debugPrint("First user promoted to admin");
    }
  } catch (e) {
    debugPrint("Error during initialization: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartModel()),
        ChangeNotifierProvider(create: (_) => ProductNotifier()),
      ],
      child: const AgritomApp(),
    ),
  );
}

class AgritomApp extends StatelessWidget {
  const AgritomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AGRITOM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/',

      // ==========================
      //         ROUTES
      // ==========================
      routes: {
        '/': (context) => const SplashPage(),

        // 🔥 ROUTE BARU → START PAGE (kalau belum login)
        '/start': (context) => LoginPage(),

        '/login': (context) => LoginPage(),
        '/register': (context) => reg.RegisterPage(),
        '/register-success': (context) => RegisterSuccessPage(),
        '/profile': (context) => prof.ProfilePage(),
        '/category': (context) => CategoryPage(),
        '/processed': (context) => ProcessedListPage(),
        '/detail': (context) => ProductDetailPage(),
        '/cart': (context) => CartPage(),
        '/confirm': (context) => OrderConfirmPage(),
        '/notifications': (context) => NotificationPage(),
        '/user-orders': (context) => UserOrdersPage(),
        '/user-orders-detailed': (context) => UserOrdersDetailedPage(),

        // ADMIN
        '/admin-dashboard': (context) => AdminDashboardPage(),
        '/admin-users': (context) => AdminUsersPage(),
        '/admin-products': (context) => AdminProductsPage(),
        '/admin-orders': (context) => AdminOrdersPage(),
      },

      // ==========================
      //     DYNAMIC ROUTES
      // ==========================
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/fresh-category':
            final category = settings.arguments as String?;
            if (category != null) {
              return MaterialPageRoute(
                builder: (_) => FreshListPage(category: category),
              );
            }
            return null;

          case '/payment-success':
            return MaterialPageRoute(
              builder: (_) => const PaymentSuccessPage(),
            );

          case '/order-status':
            final args = settings.arguments;
            int? orderId;

            if (args is int) orderId = args;
            if (args is String) orderId = int.tryParse(args);
            if (args is Map) {
              final v = args['orderId'];
              if (v is int) orderId = v;
              if (v is String) orderId = int.tryParse(v);
              if (v is num) orderId = v.toInt();
            }

            return MaterialPageRoute(
              builder: (_) => OrderStatusDetailPage(orderId: orderId),
            );

          case '/user-info':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => UserInfoPage(
                userId: args['userId'],
                userName: args['userName'],
                userEmail: args['userEmail'],
                userAddress: args['userAddress'],
              ),
            );
        }

        return null;
      },
    );
  }
}
