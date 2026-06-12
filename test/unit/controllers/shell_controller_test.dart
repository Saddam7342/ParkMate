import 'package:flutter_test/flutter_test.dart';
import 'package:parkmate/app/modules/shell/controllers/shell_controller.dart';

void main() {
  late ShellController controller;

  setUp(() => controller = ShellController());

  test('starts on the Home tab, only Home visited', () {
    expect(controller.currentIndex.value, ShellController.home);
    expect(controller.isVisited(ShellController.home), isTrue);
    expect(controller.isVisited(ShellController.find), isFalse);
    expect(controller.isVisited(ShellController.profile), isFalse);
  });

  test('changeTab switches index and marks the tab visited (lazy)', () {
    controller.changeTab(ShellController.vehicles);
    expect(controller.currentIndex.value, ShellController.vehicles);
    expect(controller.isVisited(ShellController.vehicles), isTrue);

    controller.changeTab(ShellController.find);
    expect(controller.currentIndex.value, ShellController.find);
    // Previously visited tabs stay visited (state preserved).
    expect(controller.isVisited(ShellController.vehicles), isTrue);
  });

  test('out-of-range indices are ignored', () {
    controller.changeTab(-1);
    expect(controller.currentIndex.value, ShellController.home);
    controller.changeTab(ShellController.tabCount);
    expect(controller.currentIndex.value, ShellController.home);
  });
}
