import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'components/layout/aviso_ubicacion.dart';
import 'context/auth_context.dart';
import 'modules/about/pages/about_page.dart';
import 'modules/auth/pages/forgot_password_page.dart';
import 'modules/auth/pages/invite_page.dart';
import 'modules/auth/pages/login_page.dart';
import 'modules/auth/pages/register_page.dart';
import 'modules/auth/pages/reset_password_page.dart';
import 'modules/auth/pages/verify_email_code_page.dart';
import 'modules/auth/pages/verify_email_sent_page.dart';
import 'modules/cocina/pages/cocina_page.dart';
import 'modules/dashboard/pages/menu_hub_page.dart';
import 'modules/dashboard/pages/mis_menus_page.dart';
import 'modules/explore/pages/explore_page.dart';
import 'modules/growth/achievements/pages/logros_page.dart';
import 'modules/growth/invitations/pages/invitaciones_page.dart';
import 'modules/menu/create/create_menu_page.dart';
import 'modules/menu/editor/atencion/atencion_page.dart';
import 'modules/menu/editor/atencion/seccion_atencion.dart';
import 'modules/menu/editor/club/club_page.dart';
import 'modules/club/pages/puntos_cuenta_page.dart';
import 'modules/menu/editor/live/menu_editor_live_page.dart';
import 'modules/menu/editor/info/menu_info_page.dart';
import 'modules/menu/editor/stats/pages/estadisticas_page.dart';
import 'modules/menu/public/pages/demo_preview_page.dart';
import 'modules/menu/public/pages/public_menu_page.dart';
import 'modules/mesa/pages/mesa_cliente_page.dart';
import 'modules/mesero/pages/mesero_page.dart';
import 'modules/repartidor/pages/repartidor_page.dart';
import 'modules/mesero/utils/tomar_orden.dart';
import 'modules/notifications/pages/notifications_page.dart';
import 'modules/orders/pages/pedidos_page.dart';
import 'modules/profile/pages/mis_reportes_page.dart';
import 'modules/profile/pages/profile_page.dart';
import 'modules/profile/pages/settings_page.dart';
import 'modules/subscription/pages/checkout_page.dart';
import 'modules/subscription/pages/planes_page.dart';
import 'modules/subscription/pages/suscripcion_detail_page.dart';
import 'modules/subscription/pages/suscripcion_overview_page.dart';
import 'modules/subscription/pages/suscripcion_page.dart';
import 'services/auth_redirect.dart';
import 'shared/app_colors.dart';
import 'shared/enlaces.dart';

// Solo PageRoute: así el "silentRefresh" al volver a Explorar se dispara con navegaciones de
// página reales, NO al cerrar un popup/menú (⋯) o un diálogo (que también son ModalRoute).
final routeObserver = RouteObserver<PageRoute<void>>();

bool _isPublicPath(String path) {
  if (path == '/' || path == '/explore' || path == '/about') return true;
  if (path == '/preview/demo') return true;
  if (path.startsWith('/menu/') || path.startsWith('/mesa/') || path.startsWith('/puntos/')) return true;
  if (path.startsWith('/invite/')) return true;
  if (path == '/login' || path == '/register') return true;
  if (path == '/auth/verify-sent' ||
      path == '/auth/verify-code' ||
      path == '/auth/forgot-password' ||
      path == '/auth/reset-password') {
    return true;
  }
  if (esSlugDeMenu(path)) return true; // el menú público /<slug> no requiere sesión
  return false;
}

bool _isGuestPath(String path) {
  return path == '/login' || path == '/register' || path.startsWith('/invite/');
}

GoRouter _buildRouter(AuthContext auth) {
  return GoRouter(
    observers: [routeObserver],
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.matchedLocation;

      if (auth.loading) {
        if (_isPublicPath(path)) return null;
        AuthRedirect.remember(state.uri.toString());
        return '/login';
      }

      final loggedIn = auth.isLoggedIn;

      if (!loggedIn && !_isPublicPath(path)) {
        AuthRedirect.remember(state.uri.toString());
        return '/login';
      }

      if (loggedIn && _isGuestPath(path)) {
        return AuthRedirect.consume() ?? '/';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const ExplorePage()),
      GoRoute(
        path: '/explore',
        builder: (context, state) => const ExplorePage(),
      ),
      GoRoute(
        path: '/menu/:slug',
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          final query = state.uri.queryParameters;
          return PublicMenuPage(
            slug: slug,
            staffMode: query['staff'] == '1',
            initialProductId: query['producto'],
            editar: query['editar'],
            mesero: DestinoOrden.deQuery(query),
          );
        },
      ),
      // lo que abre el QR de puntos que muestra el mesero
      GoRoute(
        path: '/puntos/:cuenta',
        builder: (context, state) {
          final cuenta = state.pathParameters['cuenta'] ?? '';
          return PuntosCuentaPage(key: ValueKey(cuenta), cuenta: cuenta);
        },
      ),
      // el cliente en la mesa: lo que abre el QR impreso
      GoRoute(
        path: '/mesa/:qr',
        builder: (context, state) {
          final qr = state.pathParameters['qr'] ?? '';
          return MesaClientePage(key: ValueKey(qr), qr: qr);
        },
      ),
      GoRoute(
        path: '/preview/demo',
        builder: (context, state) => const DemoPreviewPage(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/menus',
        builder: (context, state) => const MisMenusPage(),
      ),
      GoRoute(
        path: '/menus/new',
        builder: (context, state) => const CreateMenuPage(),
      ),
      GoRoute(
        path: '/menus/:codigo',
        builder: (context, state) =>
            MenuHubPage(codigo: state.pathParameters['codigo'] ?? ''),
      ),
      GoRoute(
        path: '/menus/:codigo/estadisticas',
        builder: (context, state) =>
            EstadisticasPage(menuId: state.pathParameters['codigo'] ?? ''),
      ),
      GoRoute(
        path: '/menus/:codigo/edit',
        builder: (context, state) {
          final tab = state.uri.queryParameters['tab'];
          return LiveMenuEditorPage(
            codigo: state.pathParameters['codigo'] ?? '',
            initialTab: tab,
          );
        },
      ),
      // La información completa del menú (como MenuInfoPage de React); ?paso=horario abre en el horario.
      // Los productos ya no tienen pantalla propia: se crean y editan en el propio menú.
      GoRoute(
        path: '/menus/:codigo/info',
        builder: (context, state) => MenuInfoPage(
          codigo: state.pathParameters['codigo'] ?? '',
          enfocarHorario: state.uri.queryParameters['paso'] == 'horario',
        ),
      ),
      GoRoute(
        path: '/menus/:codigo/clientes-frecuentes',
        builder: (context, state) => ClubPage(codigo: state.pathParameters['codigo'] ?? ''),
      ),
      // cocina, historial, mesas y cuentas del negocio (dueño o editor), en una sola página
      GoRoute(
        path: '/menus/:codigo/cocina-y-mesas/:seccion',
        pageBuilder: (context, state) => MaterialPage(
          // la misma página al cambiar de sección: no se vuelve a cargar el menú
          key: ValueKey('atencion-${state.pathParameters['codigo']}'),
          child: AtencionPage(
            codigo: state.pathParameters['codigo'] ?? '',
            seccion: SeccionAtencion.deRuta(state.pathParameters['seccion']),
          ),
        ),
      ),
      GoRoute(
        path: '/cocina/:codigo',
        builder: (context, state) => CocinaPage(codigo: state.pathParameters['codigo'] ?? ''),
      ),
      GoRoute(
        path: '/mesero/:codigo',
        builder: (context, state) => MeseroPage(codigo: state.pathParameters['codigo'] ?? ''),
      ),
      GoRoute(
        path: '/repartidor/:codigo',
        builder: (context, state) => RepartidorPage(codigo: state.pathParameters['codigo'] ?? ''),
      ),
      // logros e invitaciones son de cada menú (antes eran de la cuenta); las rutas viejas van a "Mis menús"
      GoRoute(
        path: '/menus/:codigo/logros',
        builder: (context, state) => LogrosPage(codigo: state.pathParameters['codigo'] ?? ''),
      ),
      GoRoute(
        path: '/menus/:codigo/invitaciones',
        builder: (context, state) => InvitacionesPage(codigo: state.pathParameters['codigo'] ?? ''),
      ),
      GoRoute(path: '/logros', redirect: (context, state) => '/menus'),
      GoRoute(path: '/invitaciones', redirect: (context, state) => '/menus'),
      GoRoute(path: '/pedidos', builder: (context, state) => const PedidosPage()),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/settings/reportes',
        builder: (context, state) => const MisReportesPage(),
      ),
      GoRoute(
        path: '/suscripcion',
        builder: (context, state) => const SuscripcionOverviewPage(),
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) => const ProfilePage(),
      ),
      // Menús y suscripciones se identifican por su código público (texto).
      GoRoute(
        path: '/menus/:codigo/planes',
        builder: (context, state) =>
            PlanesPage(menuId: state.pathParameters['codigo'] ?? ''),
      ),
      GoRoute(
        path: '/billing/sus/:susId',
        builder: (context, state) =>
            SuscripcionDetailPage(susId: state.pathParameters['susId'] ?? ''),
      ),
      GoRoute(
        path: '/billing/:menuId',
        builder: (context, state) =>
            SuscripcionPage(menuId: state.pathParameters['menuId'] ?? ''),
        routes: [
          GoRoute(
            path: 'checkout',
            builder: (context, state) {
              final menuId = state.pathParameters['menuId'] ?? '';
              final q = state.uri.queryParameters;
              return CheckoutPage(
                menuId: menuId,
                tipo: q['tipo'],
                plan: q['plan'],
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return LoginPage(
            registered: q['registered'] == 'true',
            verified: q['verified'] == 'true',
            resetSuccess: q['resetSuccess'] == 'true',
            verifyError: q['verifyError'],
            oauthError: q['error'],
          );
        },
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/invite/:code',
        builder: (context, state) {
          return InvitePage(code: state.pathParameters['code'] ?? '');
        },
      ),
      GoRoute(
        path: '/auth/verify-code',
        builder: (context, state) {
          final extra = state.extra;
          final email = extra is Map
              ? (extra['email']?.toString() ?? '')
              : (extra as String? ?? '');
          final fresh = extra is Map
              ? extra['fresh'] == true
              : state.uri.queryParameters['fresh'] == 'true';
          return VerifyEmailCodePage(email: email, fresh: fresh);
        },
      ),
      GoRoute(
        path: '/auth/verify-sent',
        builder: (context, state) {
          final extra = state.extra;
          final email = extra is Map
              ? extra['email']?.toString()
              : extra as String?;
          return VerifyEmailSentPage(email: email);
        },
      ),
      GoRoute(
        path: '/auth/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/auth/reset-password',
        builder: (context, state) {
          final extra = state.extra;
          final email = extra is Map
              ? extra['email']?.toString()
              : extra as String?;
          return ResetPasswordPage(email: email);
        },
      ),
      GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
      // El menú público vive en /<slug> (sin "/menu"), como en React. Va al FINAL para que las rutas
      // fijas de arriba tengan prioridad; solo captura un segmento que no sea una ruta reservada.
      GoRoute(
        path: '/:slug',
        redirect: (context, state) =>
            esSlugDeMenu(state.matchedLocation) ? null : '/',
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          final query = state.uri.queryParameters;
          return PublicMenuPage(
            slug: slug,
            staffMode: query['staff'] == '1',
            initialProductId: query['producto'],
            editar: query['editar'],
            mesero: DestinoOrden.deQuery(query),
          );
        },
      ),
    ],
  );
}

class ZammpyApp extends StatefulWidget {
  const ZammpyApp({super.key, required this.auth});

  final AuthContext auth;

  @override
  State<ZammpyApp> createState() => _ZammpyAppState();
}

class _ZammpyAppState extends State<ZammpyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = _buildRouter(widget.auth);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Zammpy',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      builder: (context, child) => AvisoUbicacion(
        auth: widget.auth,
        router: _router,
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        // Se fuerza primary = índigo oficial de Zammpy (#4F46E5): el tono que Material 3 genera
        // a partir del seed es un morado desaturado y hacía que botones como "Despublicar"/"Aplicar"
        // no parecieran de Zammpy. Con esto todos los FilledButton/ElevatedButton usan el índigo real.
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.kBlue).copyWith(
          primary: AppColors.kBlue,
          onPrimary: Colors.white,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
    );
  }
}
