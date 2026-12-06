import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/main.dart';

void main() {
  Future<void> tapSideCard(WidgetTester tester, int index) async {
    final finder = find.byKey(Key('delivery-side-card-$index'));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  const sampleDeliveryMenu = MenuData(
    name: '국물 떡볶이와 튀김',
    category: '배달',
    time: '저녁',
    mainPrice: 11000,
    minOrderPrice: 15000,
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent: '추천 사이드 메뉴:\n• 바삭한 모둠 튀김\n• 쿨피스',
    sideItems: [
      DeliverySideItem(
        name: '바삭한 모둠 튀김',
        description: '국물에 푹 찍어 먹을 모둠 튀김',
        price: 4000,
      ),
      DeliverySideItem(
        name: '쿨피스 (930ml)',
        description: '매운맛을 달래줄 쿨피스',
        price: 2000,
      ),
      DeliverySideItem(
        name: '참치마요 컵밥',
        description: '국물에 비벼 먹는 컵밥',
        price: 4500,
      ),
    ],
  );

  const sampleHomeMenu = MenuData(
    name: '버터 간장계란밥',
    category: '집밥',
    time: '점심',
    cookingTime: '10분',
    difficulty: '쉬움',
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 특란 1개\n'
        '소스: 진간장 1.5스푼, 참기름 1스푼\n\n'
        '1. 계란을 반숙으로 굽습니다.\n'
        '2. 밥 위에 올리고 비벼 먹습니다.',
  );

  testWidgets('AC-01: 조건 미선택 시 화면 전환을 차단하고 안내 스낵바를 표시한다', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('점심 ☀️'));
    await tester.pump();

    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pump();

    expect(find.text('시간대와 식사 방식을 모두 선택해주세요!'), findsOneWidget);
    expect(find.text('1. 시간대를 선택하세요'), findsOneWidget);
  });

  testWidgets('AC-02/AC-03/FR-06: 집밥 추천 시 상단 조리 시간·난이도 배지와 재료/소스 칩을 표시한다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [sampleHomeMenu])),
    );

    await tester.tap(find.text('점심 ☀️'));
    await tester.tap(find.text('집밥 🍳'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    expect(find.text('버터 간장계란밥'), findsOneWidget);
    expect(find.text('조리 시간 10분'), findsOneWidget);
    expect(find.text('난이도 쉬움'), findsOneWidget);
    expect(find.text('준비할 재료'), findsOneWidget);
    expect(find.text('소스 및 양념'), findsOneWidget);
    expect(find.text('밥 1공기'), findsOneWidget);
    expect(find.text('진간장 1.5스푼'), findsOneWidget);
  });

  testWidgets('AC-04/FR-07: 배달 사이드 선택/해제에 따라 예상 총액·최소 주문 충족·진행 바가 갱신된다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [sampleDeliveryMenu]),
      ),
    );

    await tester.tap(find.text('저녁 🌙'));
    await tester.tap(find.text('배달 🛵'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    // 상단 메타 배지 및 초기 상태(사이드 0개 선택)
    expect(find.text('메인 11,000원'), findsOneWidget);
    expect(find.text('최소 주문 15,000원'), findsOneWidget);
    expect(find.byKey(const Key('delivery-total-price')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '11,000원',
    );
    expect(find.text('최소 주문까지 4,000원 부족'), findsOneWidget);

    var progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('delivery-min-order-progress')),
    );
    expect(progressBar.value, closeTo(11000 / 15000, 0.001));

    // 사이드 1개 선택 (+2,000원 -> 13,000원, 여전히 미충족)
    await tapSideCard(tester, 1);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '13,000원',
    );
    expect(find.text('최소 주문까지 2,000원 부족'), findsOneWidget);
    expect(find.text('1개 선택됨'), findsOneWidget);

    // 쿨피스 해제 후 모둠 튀김 선택 (+4,000원 -> 정확히 15,000원 경계값 충족)
    await tapSideCard(tester, 1);
    await tapSideCard(tester, 0);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '15,000원',
    );
    expect(find.text('최소 주문 금액 충족'), findsOneWidget);

    progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('delivery-min-order-progress')),
    );
    expect(progressBar.value, 1.0);

    // 추가 선택으로 최소 주문 금액 초과 (15,000 + 2,000 = 17,000원, 진행 바 1.0 클램핑)
    await tapSideCard(tester, 1);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '17,000원',
    );
    expect(find.text('최소 주문 금액 충족'), findsOneWidget);
    progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('delivery-min-order-progress')),
    );
    expect(progressBar.value, 1.0);

    // 모둠 튀김 해제 -> 13,000원 미충족 상태로 복귀
    await tapSideCard(tester, 0);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '13,000원',
    );
    expect(find.text('최소 주문까지 2,000원 부족'), findsOneWidget);
  });

  testWidgets('FR-08/AC-05: 다른 메뉴 재추천 및 처음으로 버튼 클릭 시 사이드 선택 상태가 초기화된다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [sampleDeliveryMenu]),
      ),
    );

    await tester.tap(find.text('저녁 🌙'));
    await tester.tap(find.text('배달 🛵'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    // 사이드 선택 후 [다른 메뉴] 클릭 -> 동일 메뉴가 다시 나와도 선택 상태 초기화
    await tapSideCard(tester, 0);
    expect(find.text('최소 주문 금액 충족'), findsOneWidget);

    await tester.tap(find.text('다른 메뉴'));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '11,000원',
    );
    expect(find.text('탭해서 선택'), findsOneWidget);

    // 다시 사이드 선택 후 [처음으로] 클릭 -> 첫 화면 복귀 및 선택 초기화
    await tapSideCard(tester, 0);
    await tester.tap(find.text('처음으로'));
    await tester.pump();

    expect(find.text('1. 시간대를 선택하세요'), findsOneWidget);

    // 미선택 상태 초기화 확인 (바로 추천 버튼 클릭 시 스낵바 출력)
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pump();
    expect(find.text('시간대와 식사 방식을 모두 선택해주세요!'), findsOneWidget);
  });

  testWidgets('경계 사례: 메인 가격이 최소 주문 금액 이상이면 사이드 0개 선택에서도 즉시 충족을 표시한다', (
    tester,
  ) async {
    const highMainPriceMenu = MenuData(
      name: '프리미엄 족발 세트',
      category: '배달',
      time: '저녁',
      mainPrice: 18000,
      minOrderPrice: 15000,
      infoTitle: '🔥 최고의 사이드 꿀조합',
      infoContent: '추천 사이드 메뉴:\n• 막국수',
      sideItems: [
        DeliverySideItem(name: '막국수', description: '새콤달콤 막국수', price: 5000),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [highMainPriceMenu]),
      ),
    );

    await tester.tap(find.text('저녁 🌙'));
    await tester.tap(find.text('배달 🛵'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '18,000원',
    );
    expect(find.text('최소 주문 금액 충족'), findsOneWidget);
    final progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('delivery-min-order-progress')),
    );
    expect(progressBar.value, 1.0);
  });

  testWidgets('경계 사례: 배달 사이드 데이터가 비어 있으면 기본 텍스트 렌더링으로 안전하게 폴백한다', (
    tester,
  ) async {
    const fallbackDeliveryMenu = MenuData(
      name: '테스트 배달 메뉴',
      category: '배달',
      time: '점심',
      infoTitle: '기본 안내',
      infoContent: '기본 배달 안내 텍스트입니다.',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [fallbackDeliveryMenu]),
      ),
    );

    await tester.tap(find.text('점심 ☀️'));
    await tester.tap(find.text('배달 🛵'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    expect(find.text('기본 배달 안내 텍스트입니다.'), findsOneWidget);
    expect(find.byKey(const Key('delivery-total-price')), findsNothing);
  });

  testWidgets('기본 앱(MyApp) 저녁 배달 추천 스모크 테스트', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('저녁 🌙'));
    await tester.tap(find.text('배달 🛵'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    expect(find.text('🛵 오늘의 배달 추천'), findsOneWidget);
    expect(find.text('최소 주문 15,000원'), findsOneWidget);
    expect(find.byKey(const Key('delivery-total-price')), findsOneWidget);
    expect(find.byKey(const Key('delivery-side-card-0')), findsOneWidget);
  });

  testWidgets('FR-12: 배달 동일 조건 메뉴가 2개일 때 다른 메뉴 클릭 시 연속 중복되지 않고 사이드 선택이 초기화된다', (
    tester,
  ) async {
    const secondDeliveryMenu = MenuData(
      name: '매운 닭발',
      category: '배달',
      time: '저녁',
      mainPrice: 14000,
      minOrderPrice: 15000,
      infoTitle: '🔥 최고의 사이드 꿀조합',
      infoContent: '추천 사이드 메뉴:\n• 날치알 주먹밥',
      sideItems: [
        DeliverySideItem(
          name: '날치알 주먹밥',
          description: '매운맛을 잡아주는 주먹밥',
          price: 4000,
        ),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(
          menuList: [sampleDeliveryMenu, secondDeliveryMenu],
        ),
      ),
    );

    await tester.tap(find.text('저녁 🌙'));
    await tester.tap(find.text('배달 🛵'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    var previousName = tester
        .widget<Text>(find.byKey(const Key('recommended-menu-name')))
        .data;
    expect(previousName, isNotNull);

    for (int i = 0; i < 10; i++) {
      await tapSideCard(tester, 0);
      expect(find.text('1개 선택됨'), findsOneWidget);

      await tester.tap(find.text('다른 메뉴'));
      await tester.pump();

      final currentName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(currentName, isNot(equals(previousName)));
      expect(find.text('탭해서 선택'), findsOneWidget);
      previousName = currentName;
    }
  });

  testWidgets('FR-12: 집밥 동일 조건 메뉴가 2개일 때 다른 메뉴 클릭 시 연속 중복되지 않고 배지·태그가 유지된다', (
    tester,
  ) async {
    const secondHomeMenu = MenuData(
      name: '참치치즈김치볶음밥',
      category: '집밥',
      time: '점심',
      cookingTime: '15분',
      difficulty: '쉬움',
      infoTitle: '💡 재료 및 상세 조리법',
      infoContent:
          '재료: 밥 1공기, 참치 1캔\n'
          '소스: 고추장 0.5스푼, 참기름 1스푼\n\n'
          '1. 김치와 참치를 볶습니다.\n'
          '2. 밥과 치즈를 올려 완성합니다.',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [sampleHomeMenu, secondHomeMenu]),
      ),
    );

    await tester.tap(find.text('점심 ☀️'));
    await tester.tap(find.text('집밥 🍳'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    var previousName = tester
        .widget<Text>(find.byKey(const Key('recommended-menu-name')))
        .data;
    expect(previousName, isNotNull);

    for (int i = 0; i < 10; i++) {
      await tester.tap(find.text('다른 메뉴'));
      await tester.pump();

      final currentName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(currentName, isNot(equals(previousName)));
      expect(find.text('준비할 재료'), findsOneWidget);
      expect(find.text('소스 및 양념'), findsOneWidget);
      expect(find.text('난이도 쉬움'), findsOneWidget);
      previousName = currentName;
    }
  });

  testWidgets('FR-12: 동일 조건 메뉴가 3개 이상일 때도 다른 메뉴 클릭 시 직전 메뉴가 연속 중복되지 않는다', (
    tester,
  ) async {
    const thirdHomeMenu = MenuData(
      name: '간장 계란 볶음밥',
      category: '집밥',
      time: '점심',
      cookingTime: '12분',
      difficulty: '쉬움',
      infoTitle: '💡 재료 및 상세 조리법',
      infoContent:
          '재료: 밥 1공기, 달걀 2개\n'
          '소스: 진간장 1스푼\n\n'
          '1. 달걀을 스크램블합니다.\n'
          '2. 밥과 간장을 넣고 볶습니다.',
    );
    const secondHomeMenu = MenuData(
      name: '참치치즈김치볶음밥',
      category: '집밥',
      time: '점심',
      cookingTime: '15분',
      difficulty: '쉬움',
      infoTitle: '💡 재료 및 상세 조리법',
      infoContent:
          '재료: 밥 1공기, 참치 1캔\n'
          '소스: 고추장 0.5스푼\n\n'
          '1. 김치와 참치를 볶습니다.',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(
          menuList: [sampleHomeMenu, secondHomeMenu, thirdHomeMenu],
        ),
      ),
    );

    await tester.tap(find.text('점심 ☀️'));
    await tester.tap(find.text('집밥 🍳'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    var previousName = tester
        .widget<Text>(find.byKey(const Key('recommended-menu-name')))
        .data;

    for (int i = 0; i < 15; i++) {
      await tester.tap(find.text('다른 메뉴'));
      await tester.pump();

      final currentName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(currentName, isNot(equals(previousName)));
      previousName = currentName;
    }
  });

  testWidgets('경계 사례: 조건에 일치하는 메뉴가 0개이면 안내 문구를 표시한다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [sampleHomeMenu])),
    );

    await tester.tap(find.text('저녁 🌙'));
    await tester.tap(find.text('배달 🛵'));
    await tester.pump();
    await tester.tap(find.text('메뉴 추천받기'));
    await tester.pumpAndSettle();

    expect(find.text('해당 조건에 일치하는 메뉴가 없어요!'), findsOneWidget);
  });

  test('기본 메뉴 데이터셋은 조합별 5종씩 총 20종이며 기존 8종과 집밥·배달 규격을 모두 충족한다', () {
    const menus = MenuRouletteScreen.defaultMenuList;

    expect(menus.length, 20);

    final names = menus.map((menu) => menu.name).toSet();
    expect(names.length, 20);

    const originalEightNames = [
      '버터 간장계란밥',
      '참치치즈김치볶음밥',
      '차돌된장찌개',
      '목살 김치찌개',
      '짜장면 + 탕수육',
      '수제 돈카츠 정식',
      '매운 닭발',
      '국물 떡볶이와 튀김',
    ];
    for (final originalName in originalEightNames) {
      expect(names.contains(originalName), isTrue);
    }

    expect(menus.where((m) => m.time == '점심' && m.category == '집밥').length, 5);
    expect(menus.where((m) => m.time == '저녁' && m.category == '집밥').length, 5);
    expect(menus.where((m) => m.time == '점심' && m.category == '배달').length, 5);
    expect(menus.where((m) => m.time == '저녁' && m.category == '배달').length, 5);

    for (final menu in menus.where((m) => m.category == '집밥')) {
      expect(menu.cookingTime, isNotNull);
      expect(menu.cookingTime!.trim().isNotEmpty, isTrue);
      expect(menu.difficulty, isNotNull);
      expect(menu.difficulty!.trim().isNotEmpty, isTrue);
      expect(menu.infoContent.contains('재료:'), isTrue);
      expect(menu.infoContent.contains('소스:'), isTrue);
      expect(menu.infoContent.contains('\n\n'), isTrue);

      final parts = menu.infoContent.split('\n\n');
      expect(parts.length, greaterThanOrEqualTo(2));
      expect(parts[1].trim().isNotEmpty, isTrue);

      final topLines = parts[0].split('\n');
      expect(topLines.length, greaterThanOrEqualTo(2));
      final ingredients = topLines[0]
          .replaceAll('재료:', '')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final sauces = topLines[1]
          .replaceAll('소스:', '')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      expect(ingredients, isNotEmpty);
      expect(sauces, isNotEmpty);
    }

    for (final menu in menus.where((m) => m.category == '배달')) {
      expect(menu.mainPrice, isNotNull);
      expect(menu.mainPrice!, greaterThan(0));
      expect(menu.minOrderPrice, isNotNull);
      expect(menu.minOrderPrice!, greaterThan(0));
      expect(menu.sideItems.length, greaterThanOrEqualTo(3));
      for (final side in menu.sideItems) {
        expect(side.name.trim().isNotEmpty, isTrue);
        expect(side.description.trim().isNotEmpty, isTrue);
        expect(side.price, greaterThan(0));
      }
    }
  });

  testWidgets('기본 앱(MyApp) 4개 조합 모두 정상 렌더링되고 다른 메뉴 클릭 시 연속 중복되지 않는다', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    const combinations = [
      ('점심 ☀️', '집밥 🍳', true),
      ('저녁 🌙', '집밥 🍳', true),
      ('점심 ☀️', '배달 🛵', false),
      ('저녁 🌙', '배달 🛵', false),
    ];

    for (final (timeLabel, categoryLabel, isHome) in combinations) {
      await tester.tap(find.text(timeLabel));
      await tester.tap(find.text(categoryLabel));
      await tester.pump();
      await tester.tap(find.text('메뉴 추천받기'));
      await tester.pumpAndSettle();

      final firstName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(firstName, isNotNull);

      if (isHome) {
        expect(find.text('준비할 재료'), findsOneWidget);
        expect(find.text('소스 및 양념'), findsOneWidget);
      } else {
        expect(find.byKey(const Key('delivery-total-price')), findsOneWidget);
        expect(find.byKey(const Key('delivery-side-card-0')), findsOneWidget);
        expect(find.byKey(const Key('delivery-side-card-2')), findsOneWidget);
      }

      await tester.tap(find.text('다른 메뉴'));
      await tester.pump();

      final secondName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(secondName, isNot(equals(firstName)));

      await tester.tap(find.text('처음으로'));
      await tester.pump();
      expect(find.text('1. 시간대를 선택하세요'), findsOneWidget);
    }
  });
}
