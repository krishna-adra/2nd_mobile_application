import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/learn/remote_image.dart';
import 'package:second_careers/public/app_images.dart';

Widget _host(Widget child, double width) => MaterialApp(
      home: Align(alignment: Alignment.topLeft, child: SizedBox(width: width, child: child)),
    );

void main() {
  testWidgets('aspect ratio box keeps 16:9 at any width and crops with cover', (tester) async {
    for (final width in [320.0, 768.0]) {
      await tester.pumpWidget(_host(const RemoteImage(path: '', fallback: AppImages.serviceOnDemand, aspectRatio: 16 / 9), width));
      final size = tester.getSize(find.byType(RemoteImage));
      expect(size.width, width);
      expect(size.height, closeTo(width * 9 / 16, 0.01));
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.cover);
    }
  });

  testWidgets('fixed thumbnail stays 104x128 inside a stretching row', (tester) async {
    await tester.pumpWidget(
      _host(
        const IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: SizedBox(height: 200)),
              Align(alignment: Alignment.topCenter, child: RemoteImage(path: '', fallback: AppImages.serviceLiveEvents, width: 104, height: 128)),
            ],
          ),
        ),
        360,
      ),
    );
    expect(tester.getSize(find.byType(RemoteImage)), const Size(104, 128));
  });
}
