import 'package:shared_preferences/shared_preferences.dart';
import 'package:expend/constants/preferences_keys.dart';
import 'package:expend/model/config.model.dart';

class AppConfigRepository {
  AppConfigRepository._privateConstructor();
  static final AppConfigRepository instance =
      AppConfigRepository._privateConstructor();

  Future<void> saveConfig(AppConfig config) async {
    final prefs = await SharedPreferences.getInstance();

    if (config.user != null) {
      await prefs.setString(PrefKeys.user, config.user!);
    } else {
      await prefs.remove(PrefKeys.user);
    }

    if (config.deviceModel != null) {
      await prefs.setString(PrefKeys.deviceModel, config.deviceModel!);
    } else {
      await prefs.remove(PrefKeys.deviceModel);
    }

    if (config.osVersion != null) {
      await prefs.setString(PrefKeys.osVersion, config.osVersion!);
    } else {
      await prefs.remove(PrefKeys.osVersion);
    }

    if (config.appVersion != null) {
      await prefs.setString(PrefKeys.appVersion, config.appVersion!);
    } else {
      await prefs.remove(PrefKeys.appVersion);
    }

    await prefs.setBool(PrefKeys.isOnboarded, config.isOnboarded);
    await prefs.setBool(PrefKeys.isFirstTimeCategoriesVisitor, config.isFirstTimeCategoriesVisitor);
  }

  Future<AppConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return AppConfig(
      user: prefs.getString(PrefKeys.user),
      deviceModel: prefs.getString(PrefKeys.deviceModel),
      osVersion: prefs.getString(PrefKeys.osVersion),
      appVersion: prefs.getString(PrefKeys.appVersion),
      isOnboarded: prefs.getBool(PrefKeys.isOnboarded) ?? false,
      isFirstTimeCategoriesVisitor: prefs.getBool(PrefKeys.isFirstTimeCategoriesVisitor) ?? true,
    );
  }

  Future<void> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(PrefKeys.user);
    await prefs.remove(PrefKeys.deviceModel);
    await prefs.remove(PrefKeys.osVersion);
    await prefs.remove(PrefKeys.appVersion);
    await prefs.remove(PrefKeys.isOnboarded);
    await prefs.remove(PrefKeys.isFirstTimeCategoriesVisitor);
  }
}
