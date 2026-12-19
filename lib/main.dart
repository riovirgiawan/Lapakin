import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/services/local_cart_service.dart';
import 'core/theme/app_theme.dart';

import 'features/auth/data/auth_repository.dart';
import 'features/auth/providers/auth_provider.dart';

import 'features/profile/data/profile_repository.dart';
import 'features/profile/providers/profile_provider.dart';

import 'features/store/data/store_repository.dart';
import 'features/store/providers/store_provider.dart';

import 'features/products/data/product_repository.dart';
import 'features/products/providers/product_provider.dart';

import 'features/inventory/data/inventory_repository.dart';
import 'features/inventory/providers/inventory_provider.dart';

import 'features/marketplace/data/marketplace_repository.dart';
import 'features/marketplace/providers/marketplace_provider.dart';

import 'features/cart/data/cart_repository.dart';
import 'features/cart/providers/cart_provider.dart';

import 'features/orders/data/order_repository.dart';
import 'features/orders/providers/order_provider.dart';

import 'features/seller_orders/data/seller_order_repository.dart';
import 'features/seller_orders/providers/seller_order_provider.dart';

import 'features/reports/data/report_repository.dart';
import 'features/reports/providers/report_provider.dart';

import 'features/notifications/data/notification_repository.dart';
import 'features/notifications/providers/notification_provider.dart';

import 'features/guest/presentation/screens/guest_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(ProfileRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => StoreProvider(StoreRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ProductRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => InventoryProvider(InventoryRepository()),
        ),
        if (SupabaseConfig.isConfigured)
          ChangeNotifierProvider(
            create: (_) =>
                MarketplaceProvider(MarketplaceRepository())..loadStores(),
          ),
        if (SupabaseConfig.isConfigured)
          ChangeNotifierProvider(
            create: (_) => CartProvider(
              localCartService: LocalCartService(),
              cartRepository: CartRepository(),
              marketplaceRepository: MarketplaceRepository(),
            )..loadGuestCart(),
          ),
        if (SupabaseConfig.isConfigured)
          ChangeNotifierProvider(
            create: (_) => OrderProvider(
              OrderRepository(
                Supabase.instance.client,
              ),
            ),
          ),
        if (SupabaseConfig.isConfigured)
          ChangeNotifierProvider(
            create: (_) => SellerOrderProvider(
              SellerOrderRepository(
                Supabase.instance.client,
              ),
            ),
          ),
        if (SupabaseConfig.isConfigured)
          ChangeNotifierProvider(
            create: (_) => ReportProvider(
              ReportRepository(
                Supabase.instance.client,
              ),
            ),
          ),
        if (SupabaseConfig.isConfigured)
          ChangeNotifierProvider(
            create: (_) => NotificationProvider(
              NotificationRepository(
                Supabase.instance.client,
              ),
            ),
          ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Lapakin',
        theme: AppTheme.light,
        home: SupabaseConfig.isConfigured
            ? const GuestHomeScreen()
            : const Scaffold(
                body: Center(
                  child: Text('Konfigurasi Supabase belum tersedia.'),
                ),
              ),
      ),
    );
  }
}