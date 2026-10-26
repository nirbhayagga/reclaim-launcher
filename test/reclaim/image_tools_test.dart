import 'package:flauncher/reclaim/image_tools.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fitWithin scales down keeping the aspect ratio', () {
    expect(fitWithin(4000, 3000, 640, 360), (width: 480, height: 360));
    expect(fitWithin(1920, 1080, 640, 360), (width: 640, height: 360));
    expect(fitWithin(3000, 1000, 640, 360), (width: 640, height: 213));
  });

  test('fitWithin never scales up', () {
    expect(fitWithin(320, 180, 640, 360), (width: 320, height: 180));
  });
}
