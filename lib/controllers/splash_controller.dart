import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:claude_code_learn/core/constants/app_constants.dart';

part 'splash_controller.g.dart';

@riverpod
Future<void> splashInit(Ref ref) async {
  await Future.delayed(AppConstants.splashDuration);
}
