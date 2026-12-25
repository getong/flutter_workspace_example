import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/semantics.dart';

import 'package:flash/flash.dart';
import 'package:flash/flash_helper.dart';
import 'package:fluent_ui/fluent_ui.dart' as fluent;
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rive/rive.dart' as rive;
import 'package:widget_layout_example2/core/rust/frb_generated.dart';
import 'package:widget_layout_example2/core/config/router/app_router.dart';
import 'package:widget_layout_example2/core/support/auto_route_demo_support.dart';
import 'package:widget_layout_example2/core/support/legacy_ui_compatibility.dart'
    show LegacyUiCompatibility;
import 'package:widget_layout_example2/features/auth/auth.dart';
import 'package:widget_layout_example2/features/flutter_background_service/flutter_background_service.dart';
import 'package:widget_layout_example2/features/home_widget/home_widget.dart';
import 'package:widget_layout_example2/features/hydrated_bloc_demo/hydrated_bloc_demo.dart';
import 'package:widget_layout_example2/features/text_field_persist/text_field_persist.dart';

Future<void> bootstrapWidgetLayoutApp() async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
    SemanticsBinding.instance.ensureSemantics();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }

  await _ensureExtendedImageCacheDirectory();
  await RustLib.init();
  await _initializeRiveNative();
  await _initializeHydratedStorage();
  await backgroundServiceDemoRepository.initialize();
  await homeWidgetDemoRepository.initialize();
}

Widget createWidgetLayoutApp() {
  // ProviderScope 是 Riverpod 的状态容器，负责保存 Provider 状态、管理生命周期，
  // 并为测试提供 override 入口；它与现有 Bloc providers 可以并存。
  return ProviderScope(
    child: MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AppAuthBloc>.value(value: appAuthBloc),
        BlocProvider<TextPersistenceBloc>.value(value: textPersistenceBloc),
        BlocProvider<HydratedTodoBloc>.value(value: hydratedTodoBloc),
        BlocProvider<BackgroundServiceDemoBloc>.value(
          value: backgroundServiceDemoBloc,
        ),
        BlocProvider<HomeWidgetDemoBloc>.value(value: homeWidgetDemoBloc),
      ],
      child: MyApp(),
    ),
  );
}

Future<void> _ensureExtendedImageCacheDirectory() async {
  if (kIsWeb) {
    return;
  }

  try {
    final Directory temporaryDirectory = await getTemporaryDirectory();

    // `extended_image_library` writes network cache files into
    // `<temporaryDirectory>/cacheimage`, but on macOS the parent cache path may
    // not exist yet. Creating it recursively avoids PathNotFoundException.
    await temporaryDirectory.create(recursive: true);
    await Directory(
      '${temporaryDirectory.path}${Platform.pathSeparator}cacheimage',
    ).create(recursive: true);
  } catch (error) {
    debugPrint('Failed to prepare extended_image cache directory: $error');
  }
}

Future<void> _initializeHydratedStorage() async {
  final HydratedStorageDirectory directory = kIsWeb
      ? HydratedStorageDirectory.web
      : HydratedStorageDirectory((await getTemporaryDirectory()).path);
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: directory,
  );
}

Future<void> _initializeRiveNative() async {
  try {
    final rive.RiveNativeInit initialization = await rive.RiveNative.init();
    switch (initialization) {
      case rive.RiveNativeReady():
        break;
      case rive.RiveRendererUnavailable(:final reason):
        debugPrint(
          'Rive renderer unavailable ($reason); using the Flutter renderer.',
        );
      case rive.RiveNativeInitFailed(:final message, :final error):
        debugPrint('Failed to initialize RiveNative: $message ($error)');
    }
  } catch (error) {
    debugPrint('Failed to initialize RiveNative: $error');
  }
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final AppRouter _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return Toast(
      navigatorKey: _appRouter.navigatorKey,
      child: MaterialApp.router(
        title: 'Widget Layout Example',
        localizationsDelegates:
            fluent.FluentLocalizations.localizationsDelegates,
        supportedLocales: fluent.FluentLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) {
          return LegacyUiCompatibility(
            extensions: const [FlashToastTheme(), FlashBarTheme()],
            child: child ?? const SizedBox.shrink(),
          );
        },
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        routerConfig: _appRouter.config(
          includePrefixMatches: true,
          deepLinkTransformer: DeepLink.prefixStripper('demo'),
          deepLinkBuilder: (PlatformDeepLink deepLink) {
            if (deepLink.path.startsWith('/blocked')) {
              demoNavigationLog.add(
                'deepLinkBuilder rerouted ${deepLink.path} -> /auto-route-page',
              );
              return DeepLink.path('/auto-route-page');
            }
            return deepLink;
          },
          reevaluateListenable: demoAuthController,
          navigatorObservers: () => <NavigatorObserver>[
            DemoAutoRouterObserver(demoNavigationLog),
            AutoRouteObserver(),
          ],
        ),
      ),
    );
  }
}
