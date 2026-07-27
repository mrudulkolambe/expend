import 'dart:developer' as developer;
import 'package:expend/model/config.model.dart';
import 'package:expend/repositories/config.respository.dart';

class AppConfigService {
  AppConfigService._privateConstructor();
  static final AppConfigService _instance =
      AppConfigService._privateConstructor();

  factory AppConfigService() => _instance;

  final AppConfigRepository _repository = AppConfigRepository.instance;

  Future<AppConfig> getConfig() async {
    developer.log(
      'AppConfigService: Fetching config from repository',
      name: 'config.service',
    );
    final config = await _repository.loadConfig();
    developer.log(
      'AppConfigService: Config loaded. user: ${config.user}, isOnboarded: ${config.isOnboarded}',
      name: 'config.service',
    );
    return config;
  }

  Future<void> saveConfig(AppConfig config) async {
    developer.log(
      'AppConfigService: Saving config. user: ${config.user}, isOnboarded: ${config.isOnboarded}',
      name: 'config.service',
    );
    await _repository.saveConfig(config);
  }

  Future<void> updateOnboarding(bool isOnboarded) async {
    developer.log(
      'AppConfigService: Updating onboarding status to $isOnboarded',
      name: 'config.service',
    );
    final current = await _repository.loadConfig();
    final updated = current.copyWith(isOnboarded: isOnboarded);
    await _repository.saveConfig(updated);
  }

  Future<void> setUser(String name) async {
    developer.log(
      'AppConfigService: Updating user to $name',
      name: 'config.service',
    );
    final current = await _repository.loadConfig();
    final updated = current.copyWith(user: name);
    await _repository.saveConfig(updated);
  }

  Future<void> updateDeviceInfo({
    String? deviceModel,
    String? osVersion,
    String? appVersion,
  }) async {
    developer.log(
      'AppConfigService: Updating device info. model: $deviceModel, os: $osVersion, app: $appVersion',
      name: 'config.service',
    );
    final current = await _repository.loadConfig();
    final updated = current.copyWith(
      deviceModel: deviceModel,
      osVersion: osVersion,
      appVersion: appVersion,
    );
    await _repository.saveConfig(updated);
  }

  Future<void> clearConfig() async {
    developer.log(
      'AppConfigService: Clearing configuration',
      name: 'config.service',
    );
    await _repository.clearConfig();
  }
}
