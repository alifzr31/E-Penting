import 'package:e_penting/app/cores/configs/biom_storage/biom_storage.dart';
import 'package:e_penting/app/cores/configs/dio/dio_client.dart';
import 'package:e_penting/app/cores/configs/firebase/firebase_notification.dart';
import 'package:e_penting/app/cores/configs/firebase/firebase_remote.dart';
import 'package:e_penting/app/cores/configs/local_notification/local_notification.dart';
import 'package:e_penting/app/cores/configs/router/app_router.dart';
import 'package:e_penting/app/cores/configs/secure_storage/secure_storage.dart';
import 'package:e_penting/app/cubits/activation/activation_cubit.dart';
import 'package:e_penting/app/cubits/auth/auth_cubit.dart';
import 'package:e_penting/app/cubits/biometric/biometric_cubit.dart';
import 'package:e_penting/app/cubits/dashboard/dashboard_cubit.dart';
import 'package:e_penting/app/cubits/immunization/immunization_cubit.dart';
import 'package:e_penting/app/cubits/login/login_cubit.dart';
import 'package:e_penting/app/cubits/measurement/measurement_cubit.dart';
import 'package:e_penting/app/cubits/nutrition/nutrition_cubit.dart';
import 'package:e_penting/app/cubits/onboard/onboard_cubit.dart';
import 'package:e_penting/app/cubits/package_info/package_info_cubit.dart';
import 'package:e_penting/app/cubits/selected_child/selected_child_cubit.dart';
import 'package:e_penting/app/cubits/splash/splash_cubit.dart';
import 'package:e_penting/app/cubits/stat/stat_cubit.dart';
import 'package:e_penting/app/cubits/survey/survey_cubit.dart';
import 'package:e_penting/app/cubits/toddler/toddler_cubit.dart';
import 'package:e_penting/app/repositories/activation_repository.dart';
import 'package:e_penting/app/repositories/auth_repository.dart';
import 'package:e_penting/app/repositories/immunization_repository.dart';
import 'package:e_penting/app/repositories/login_repository.dart';
import 'package:e_penting/app/repositories/measurement_repository.dart';
import 'package:e_penting/app/repositories/nutrition_repository.dart';
import 'package:e_penting/app/repositories/stat_repository.dart';
import 'package:e_penting/app/repositories/storage_repository.dart';
import 'package:e_penting/app/repositories/toddler_repository.dart';
import 'package:e_penting/app/services/activation_service.dart';
import 'package:e_penting/app/services/auth_service.dart';
import 'package:e_penting/app/services/immunization_service.dart';
import 'package:e_penting/app/services/login_service.dart';
import 'package:e_penting/app/services/measurement_service.dart';
import 'package:e_penting/app/services/nutrition_service.dart';
import 'package:e_penting/app/services/stat_service.dart';
import 'package:e_penting/app/services/storage_service.dart';
import 'package:e_penting/app/services/toddler_service.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator({
  SharedPreferences? mockSharedPreferences,
}) async {
  sl.registerLazySingleton<AppRouter>(() => AppRouter());

  final sharedPreferences =
      mockSharedPreferences ?? await SharedPreferences.getInstance();

  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  sl.registerLazySingleton<SecureStorage>(
    () => const SecureStorage(FlutterSecureStorage()),
  );
  sl.registerLazySingleton<BiomStorage>(
    () => BiomStorage(LocalAuthentication()),
  );

  sl.registerLazySingleton<StorageService>(
    () => StorageService(sl(), sl(), sl()),
  );
  sl.registerLazySingleton<StorageRepository>(
    () => StorageRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<FirebaseRemote>(
    () => FirebaseRemote(FirebaseRemoteConfig.instance),
  );

  sl.registerLazySingleton<DioClient>(() => DioClient(sl()));

  sl.registerLazySingleton<LocalNotification>(() => LocalNotification());
  sl.registerLazySingleton<FirebaseNotification>(
    () => FirebaseNotification(sl()),
    dispose: (firebaseNotification) => firebaseNotification.dispose(),
  );

  sl.registerLazySingleton<PackageInfoCubit>(
    () => PackageInfoCubit()..fetchAppInfo(),
  );

  sl.registerFactory<BiometricCubit>(() => BiometricCubit(sl()));

  sl.registerLazySingleton<AuthService>(() => AuthService(sl(), sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl(), sl()));

  sl.registerFactory<SplashCubit>(() => SplashCubit(sl(), sl(), sl(), sl()));

  sl.registerFactory<OnboardCubit>(() => OnboardCubit());

  sl.registerLazySingleton<LoginService>(() => LoginService(sl()));
  sl.registerLazySingleton<LoginRepository>(() => LoginRepositoryImpl(sl()));
  sl.registerFactory<LoginCubit>(() => LoginCubit(sl(), sl()));

  sl.registerLazySingleton<ActivationService>(() => ActivationService(sl()));
  sl.registerLazySingleton<ActivationRepository>(
    () => ActivationRepositoryImpl(sl()),
  );
  sl.registerFactory<ActivationCubit>(() => ActivationCubit(sl()));

  sl.registerLazySingleton<NutritionService>(() => NutritionService(sl()));
  sl.registerLazySingleton<NutritionRepository>(
    () => NutritionRepositoryImpl(sl()),
  );
  sl.registerFactory<NutritionCubit>(() => NutritionCubit(sl()));

  sl.registerFactory<DashboardCubit>(() => DashboardCubit());

  sl.registerFactory<SelectedChildCubit>(() => SelectedChildCubit());

  sl.registerLazySingleton<ToddlerService>(() => ToddlerService(sl()));
  sl.registerLazySingleton<ToddlerRepository>(
    () => ToddlerRepositoryImpl(sl()),
  );
  sl.registerFactory<ToddlerCubit>(() => ToddlerCubit(sl()));

  sl.registerLazySingleton<ImmunizationService>(
    () => ImmunizationService(sl()),
  );
  sl.registerLazySingleton<ImmunizationRepository>(
    () => ImmunizationRepositoryImpl(sl()),
  );
  sl.registerFactory<ImmunizationCubit>(() => ImmunizationCubit(sl()));

  sl.registerLazySingleton<MeasurementService>(() => MeasurementService(sl()));
  sl.registerLazySingleton<MeasurementRepository>(
    () => MeasurementRepositoryImpl(sl()),
  );
  sl.registerFactory<MeasurementCubit>(() => MeasurementCubit(sl()));

  sl.registerLazySingleton<StatService>(() => StatService(sl()));
  sl.registerLazySingleton<StatRepository>(() => StatRepositoryImpl(sl()));
  sl.registerFactory<StatCubit>(() => StatCubit(sl()));

  sl.registerFactory<SurveyCubit>(() => SurveyCubit(sharedPreferences));
}
