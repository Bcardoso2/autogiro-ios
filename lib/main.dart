import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'widgets/main_scaffold.dart';

// Handler global para notificações em background
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('📱 Notificação recebida em background: ${message.notification?.title}');
}

// Instância global para notificações locais
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Firebase
  await Firebase.initializeApp();
  
  // Configurar handler de background
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // Configurar notificações locais (Android)
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );
  
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );
  
  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      // Quando usuário clica na notificação
      print('📱 Usuário clicou na notificação: ${response.payload}');
      // Aqui você pode navegar para uma tela específica
    },
  );
  
  // Canal de notificação para Android 8.0+
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel', // ID
    'Notificações Importantes', // Nome
    description: 'Canal para notificações importantes do sistema',
    importance: Importance.high,
  );
  
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
  
  // Configurar notificações no foreground (Android)
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
      ],
      child: MaterialApp(
        title: 'Autogiro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.white,
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _setupPushNotifications();
    _checkAuth();
  }

  // Configurar Firebase Messaging
  Future<void> _setupPushNotifications() async {
    // Pedir permissão (necessário para iOS, Android permite automático)
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Permissão de notificação concedida');
      
      // Obter token do dispositivo
      String? token = await FirebaseMessaging.instance.getToken();
      print('🔑 Token FCM: $token');
      
      // TODO: Enviar esse token para seu backend
      // await authService.saveDeviceToken(token);
      
      // Escutar quando o token é atualizado
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        print('🔄 Token atualizado: $newToken');
        // TODO: Atualizar no backend
      });
      
      // Escutar notificações quando app está ABERTO (foreground)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📬 Notificação recebida (app aberto): ${message.notification?.title}');
        
        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;
        
        // Mostrar notificação local quando app está aberto
        if (notification != null && android != null) {
          flutterLocalNotificationsPlugin.show(
            notification.hashCode,
            notification.title,
            notification.body,
            NotificationDetails(
              android: AndroidNotificationDetails(
                'high_importance_channel',
                'Notificações Importantes',
                channelDescription: 'Canal para notificações importantes do sistema',
                icon: '@mipmap/ic_launcher',
                importance: Importance.high,
                priority: Priority.high,
              ),
            ),
            payload: message.data.toString(),
          );
        }
      });
      
      // Quando usuário CLICA na notificação (app estava em background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('🔔 Usuário abriu o app pela notificação');
        // TODO: Navegar para tela específica baseado no message.data
        // Navigator.push(context, MaterialPageRoute(builder: (_) => TargetScreen()));
      });
      
      // Verificar se app foi aberto por uma notificação (estava fechado)
      RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        print('🚀 App aberto por notificação');
        // TODO: Navegar para tela específica
      }
      
    } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
      print('❌ Usuário negou permissão de notificação');
    }
  }

  Future<void> _checkAuth() async {
    // Aguarda um tempo para o GIF tocar
    await Future.delayed(const Duration(seconds: 3));
    
    final authService = context.read<AuthService>();
    
    // Tenta carregar usuário salvo
    final savedUser = await authService.loadSavedUser();
    
    if (savedUser != null) {
      // Verifica se a sessão ainda é válida
      final isValid = await authService.checkAuth();
      
      if (isValid && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScaffold()),
        );
        return;
      }
    }
    
    // Se não tem usuário salvo ou sessão inválida, vai para login
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AspectRatio(
          aspectRatio: 9 / 16, // Proporção de stories
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
            ),
            child: Image.asset(
              'assets/img/splash.gif', // Coloque seu GIF aqui
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback caso o GIF não carregue
                return Container(
                  color: const Color(0xFF001C49),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/img/logobrancaautogiro.png',
                          height: 100,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 24),
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}