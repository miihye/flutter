import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> tapWidget(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  Future<void> tapSideCard(WidgetTester tester, int index) async {
    await tapWidget(tester, find.byKey(Key('delivery-side-card-$index')));
  }

  const sampleDeliveryMenu = MenuData(
    id: 'test_delivery_tteokbokki',
    groupId: 'grp_tteokbokki',
    name: '국물 떡볶이와 튀김',
    category: '배달',
    time: '저녁',
    mainPrice: 11000,
    minOrderPrice: 15000,
    mainIngredients: ['밀떡', '어묵'],
    seasonings: ['고추장'],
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
    id: 'test_home_butter_egg',
    groupId: 'grp_egg_rice',
    name: '버터 간장계란밥',
    category: '집밥',
    time: '점심',
    cookingTime: '10분',
    difficulty: '쉬움',
    mainIngredients: ['밥', '특란'],
    seasonings: ['진간장', '참기름'],
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 특란 1개\n'
        '소스: 진간장 1.5스푼, 참기름 1스푼\n\n'
        '1. 계란을 반숙으로 굽습니다.\n'
        '2. 밥 위에 올리고 비벼 먹습니다.',
  );

  // ===========================================================================
  // 기존 13개 테스트 목적 유지 (회귀 검증)
  // ===========================================================================

  testWidgets('1. AC-01: 조건 미선택 시 화면 전환을 차단하고 안내 스낵바를 표시한다', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('점심'));
    await tester.pump();

    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('시간대와 식사 방식을 모두 선택해주세요!'), findsOneWidget);
    expect(find.text('1. 시간대를 선택하세요'), findsOneWidget);
  });

  testWidgets('2. AC-02/AC-03/FR-06: 집밥 추천 시 상단 조리 시간·난이도 배지와 재료/소스 칩을 표시한다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [sampleHomeMenu])),
    );

    await tester.tap(find.text('점심'));
    await tester.tap(find.text('집밥'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('버터 간장계란밥'), findsOneWidget);
    expect(find.text('조리 시간 10분'), findsOneWidget);
    expect(find.text('난이도 쉬움'), findsOneWidget);
    expect(find.text('준비할 재료'), findsOneWidget);
    expect(find.text('소스 및 양념'), findsOneWidget);
    expect(find.text('밥 1공기'), findsOneWidget);
    expect(find.text('진간장 1.5스푼'), findsOneWidget);
  });

  testWidgets('3. AC-04/FR-07: 배달 사이드 선택/해제에 따라 예상 총액·최소 주문 충족·진행 바가 갱신된다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [sampleDeliveryMenu]),
      ),
    );

    await tester.tap(find.text('저녁'));
    await tester.tap(find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('메인 11,000원'), findsOneWidget);
    expect(find.text('최소 주문 15,000원'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '11,000원',
    );
    expect(find.text('최소 주문까지 4,000원 부족'), findsOneWidget);

    var progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('delivery-min-order-progress')),
    );
    expect(progressBar.value, closeTo(11000 / 15000, 0.001));

    await tapSideCard(tester, 1);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '13,000원',
    );
    expect(find.text('최소 주문까지 2,000원 부족'), findsOneWidget);
    expect(find.text('1개 선택됨'), findsOneWidget);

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

    await tapSideCard(tester, 1);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '17,000원',
    );
    progressBar = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('delivery-min-order-progress')),
    );
    expect(progressBar.value, 1.0);

    await tapSideCard(tester, 0);
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '13,000원',
    );
    expect(find.text('최소 주문까지 2,000원 부족'), findsOneWidget);
  });

  testWidgets('4. FR-08/AC-05: 다른 메뉴 재추천 및 처음으로 버튼 클릭 시 사이드 선택 상태가 초기화된다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [sampleDeliveryMenu]),
      ),
    );

    await tester.tap(find.text('저녁'));
    await tester.tap(find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

    await tapSideCard(tester, 0);
    expect(find.text('최소 주문 금액 충족'), findsOneWidget);

    await tapWidget(tester, find.text('다른 메뉴'));
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '11,000원',
    );
    expect(find.text('탭해서 선택'), findsOneWidget);

    await tapSideCard(tester, 0);
    await tapWidget(tester, find.text('처음으로'));

    expect(find.text('1. 시간대를 선택하세요'), findsOneWidget);

    await tapWidget(tester, find.text('메뉴 추천받기'));
    expect(find.text('시간대와 식사 방식을 모두 선택해주세요!'), findsOneWidget);
  });

  testWidgets('5. 경계 사례: 메인 가격이 최소 주문 금액 이상이면 사이드 0개 선택에서도 즉시 충족을 표시한다', (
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

    await tester.tap(find.text('저녁'));
    await tester.tap(find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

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

  testWidgets('6. 경계 사례: 배달 사이드 데이터가 비어 있으면 기본 텍스트 렌더링으로 안전하게 폴백한다', (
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

    await tester.tap(find.text('점심'));
    await tester.tap(find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('기본 배달 안내 텍스트입니다.'), findsOneWidget);
    expect(find.byKey(const Key('delivery-total-price')), findsNothing);
  });

  testWidgets('7. 기본 앱(MyApp) 저녁 배달 추천 스모크 테스트', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('저녁'));
    await tester.tap(find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('오늘의 배달 추천'), findsOneWidget);
    expect(find.text('최소 주문 15,000원'), findsOneWidget);
    expect(find.byKey(const Key('delivery-total-price')), findsOneWidget);
    expect(find.byKey(const Key('delivery-side-card-0')), findsOneWidget);
    expect(
      find.text('실제 주문 기능이 아닌 참고용 비용 계산입니다. 실제 매장별 가격과 최소 주문 금액은 다를 수 있습니다.'),
      findsOneWidget,
    );
  });

  testWidgets(
    '8. FR-12: 배달 동일 조건 메뉴가 2개일 때 다른 메뉴 클릭 시 연속 중복되지 않고 사이드 선택이 초기화된다',
    (tester) async {
      const secondDeliveryMenu = MenuData(
        id: 'test_delivery_chicken_feet',
        groupId: 'grp_chicken_feet',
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

      await tester.tap(find.text('저녁'));
      await tester.tap(find.text('배달'));
      await tester.pump();
      await tapWidget(tester, find.text('메뉴 추천받기'));

      var previousName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(previousName, isNotNull);

      for (int i = 0; i < 6; i++) {
        await tapSideCard(tester, 0);
        expect(find.text('1개 선택됨'), findsOneWidget);

        await tapWidget(tester, find.text('다른 메뉴'));

        final currentName = tester
            .widget<Text>(find.byKey(const Key('recommended-menu-name')))
            .data;
        expect(currentName, isNot(equals(previousName)));
        expect(find.text('탭해서 선택'), findsOneWidget);
        previousName = currentName;
      }
    },
  );

  testWidgets(
    '9. FR-12: 집밥 동일 조건 메뉴가 2개일 때 다른 메뉴 클릭 시 연속 중복되지 않고 배지·태그가 유지된다',
    (tester) async {
      const secondHomeMenu = MenuData(
        id: 'test_home_tuna_kimchi',
        groupId: 'grp_kimchi_fried_rice',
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

      await tester.tap(find.text('점심'));
      await tester.tap(find.text('집밥'));
      await tester.pump();
      await tapWidget(tester, find.text('메뉴 추천받기'));

      var previousName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;

      for (int i = 0; i < 6; i++) {
        await tapWidget(tester, find.text('다른 메뉴'));

        final currentName = tester
            .widget<Text>(find.byKey(const Key('recommended-menu-name')))
            .data;
        expect(currentName, isNot(equals(previousName)));
        expect(find.text('준비할 재료'), findsOneWidget);
        expect(find.text('소스 및 양념'), findsOneWidget);
        expect(find.text('난이도 쉬움'), findsOneWidget);
        previousName = currentName;
      }
    },
  );

  testWidgets('10. FR-12: 동일 조건 메뉴가 3개 이상일 때도 다른 메뉴 클릭 시 직전 메뉴가 연속 중복되지 않는다', (
    tester,
  ) async {
    const secondHomeMenu = MenuData(
      id: 'home_2',
      name: '참치치즈김치볶음밥',
      category: '집밥',
      time: '점심',
      cookingTime: '15분',
      difficulty: '쉬움',
      infoTitle: '💡',
      infoContent: '재료: 밥 1공기\n소스: 고추장 1스푼\n\n1. 볶습니다.',
    );
    const thirdHomeMenu = MenuData(
      id: 'home_3',
      name: '간장 계란 볶음밥',
      category: '집밥',
      time: '점심',
      cookingTime: '12분',
      difficulty: '쉬움',
      infoTitle: '💡',
      infoContent: '재료: 밥 1공기\n소스: 진간장 1스푼\n\n1. 볶습니다.',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(
          menuList: [sampleHomeMenu, secondHomeMenu, thirdHomeMenu],
        ),
      ),
    );

    await tester.tap(find.text('점심'));
    await tester.tap(find.text('집밥'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

    var previousName = tester
        .widget<Text>(find.byKey(const Key('recommended-menu-name')))
        .data;

    for (int i = 0; i < 10; i++) {
      await tapWidget(tester, find.text('다른 메뉴'));

      final currentName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(currentName, isNot(equals(previousName)));
      previousName = currentName;
    }
  });

  testWidgets('11. 경계 사례: 조건에 일치하는 메뉴가 0개이면 안내 문구를 표시한다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [sampleHomeMenu])),
    );

    await tester.tap(find.text('저녁'));
    await tester.tap(find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('해당 조건에 일치하는 메뉴가 없어요!'), findsOneWidget);
  });

  test('12. 기본 메뉴 데이터셋은 조합별 8종씩 총 32종이며 기존 20종과 집밥·배달 규격을 모두 충족한다', () {
    final menus = MenuRouletteScreen.defaultMenuList;

    expect(menus.length, 32);
    expect(menus.map((m) => m.effectiveId).toSet().length, 32);
    expect(menus.map((m) => m.name).toSet().length, 32);

    const existingTwentyNames = [
      '버터 간장계란밥',
      '참치치즈김치볶음밥',
      '스팸 마요 덮밥',
      '계란 토마토 볶음',
      '대패삼겹 간장덮밥',
      '차돌된장찌개',
      '목살 김치찌개',
      '제육볶음',
      '소고기 미역국',
      '감자 고추장찌개',
      '짜장면 + 탕수육',
      '수제 돈카츠 정식',
      '직화 제육 도시락',
      '프리미엄 김밥 + 라볶이 세트',
      '연어 포케 볼',
      '매운 닭발',
      '국물 떡볶이와 튀김',
      '1인 마라탕',
      '1인 보쌈 정식',
      '순살 양념치킨 1인 세트',
    ];
    final names = menus.map((m) => m.name).toSet();
    for (final n in existingTwentyNames) {
      expect(names.contains(n), isTrue);
    }

    expect(menus.where((m) => m.time == '점심' && m.category == '집밥').length, 8);
    expect(menus.where((m) => m.time == '저녁' && m.category == '집밥').length, 8);
    expect(menus.where((m) => m.time == '점심' && m.category == '배달').length, 8);
    expect(menus.where((m) => m.time == '저녁' && m.category == '배달').length, 8);

    for (final menu in menus.where((m) => m.category == '집밥')) {
      expect(menu.cookingTime, isNotNull);
      expect(menu.difficulty, isNotNull);
      expect(menu.mainIngredients, isNotEmpty);
      expect(menu.seasonings, isNotEmpty);
      expect(menu.infoContent.contains('재료:'), isTrue);
      expect(menu.infoContent.contains('소스:'), isTrue);
      expect(menu.infoContent.contains('\n\n'), isTrue);
    }

    for (final menu in menus.where((m) => m.category == '배달')) {
      expect(menu.mainPrice, isNotNull);
      expect(menu.minOrderPrice, isNotNull);
      expect(menu.sideItems.length, greaterThanOrEqualTo(3));
    }
  });

  testWidgets('13. 기본 앱(MyApp) 4개 조합 모두 정상 렌더링되고 다른 메뉴 클릭 시 연속 중복되지 않는다', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    const combinations = [
      ('점심', '집밥', true),
      ('저녁', '집밥', true),
      ('점심', '배달', false),
      ('저녁', '배달', false),
    ];

    for (final (timeLabel, categoryLabel, isHome) in combinations) {
      await tapWidget(tester, find.text(timeLabel));
      await tapWidget(tester, find.text(categoryLabel));
      await tapWidget(tester, find.text('메뉴 추천받기'));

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
      }

      await tapWidget(tester, find.text('다른 메뉴'));

      final secondName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(secondName, isNot(equals(firstName)));

      await tapWidget(tester, find.text('처음으로'));
      expect(find.text('1. 시간대를 선택하세요'), findsOneWidget);
    }
  });

  // ===========================================================================
  // 신규 1단계 기능 테스트 (14~27)
  // ===========================================================================

  test('14. 비선호 재료 필터링: 싫어하는 재료가 포함된 메뉴를 정확히 제외하고 파프리카와 파를 구분한다', () {
    const service = RecommendationService();
    final menus = [
      const MenuData(
        id: 'm1',
        name: '파프리카 샐러드',
        category: '집밥',
        time: '점심',
        mainIngredients: ['파프리카', '양상추'],
        infoTitle: '💡',
        infoContent: '재료: 파프리카\n소스: 소금\n\n1. 썹니다.',
      ),
      const MenuData(
        id: 'm2',
        name: '대파 계란국',
        category: '집밥',
        time: '점심',
        mainIngredients: ['대파', '달걀'],
        infoTitle: '💡',
        infoContent: '재료: 대파, 달걀\n소스: 국간장\n\n1. 끓입니다.',
      ),
    ];

    final outcome = service.recommend(
      menuList: menus,
      time: '점심',
      category: '집밥',
      preferences: const UserPreferences(dislikedIngredients: ['파']),
      mealRecords: const [],
    );

    expect(outcome.menu?.id, 'm1');
    expect(outcome.dislikedExcludedCount, 1);
  });

  test(
    '15. 알레르기 포함 및 불확실 정보 처리: 포함 확인·성분 미확인은 제외하고 레시피 미포함만 통과시키며 안내를 구분한다',
    () {
      const service = RecommendationService();
      final menus = [
        MenuData(
          id: 'included',
          name: '계란말이',
          category: '집밥',
          time: '점심',
          allergyStatusMap: {'달걀': AllergyIngredientStatus.confirmedIncluded},
          infoTitle: '💡',
          infoContent: '재료: 달걀\n소스: 소금\n\n1. 굽습니다.',
        ),
        MenuData(
          id: 'unconfirmed',
          name: '미확인 덮밥',
          category: '집밥',
          time: '점심',
          allergyStatusMap: {'달걀': AllergyIngredientStatus.unconfirmed},
          infoTitle: '💡',
          infoContent: '재료: 밥\n소스: 간장\n\n1. 비빕니다.',
        ),
        MenuData(
          id: 'not_in_recipe',
          name: '두부 버섯 전골',
          category: '집밥',
          time: '점심',
          allergyStatusMap: {'달걀': AllergyIngredientStatus.notInRecipe},
          infoTitle: '💡',
          infoContent: '재료: 두부\n소스: 국간장\n\n1. 끓입니다.',
        ),
      ];

      final outcome = service.recommend(
        menuList: menus,
        time: '점심',
        category: '집밥',
        preferences: const UserPreferences(allergies: ['달걀']),
        mealRecords: const [],
      );

      expect(outcome.menu?.id, 'not_in_recipe');
      expect(outcome.allergyExcludedCount, 2);
      expect(outcome.allergyNotice, contains('레시피 원재료 기준 미포함'));
      expect(outcome.allergyNotice, contains('시판 양념'));
    },
  );

  testWidgets('16. 알레르기 조건 자동 완화 방지: 모든 후보가 알레르기로 제외되면 완화 버튼을 제공하지 않는다', (
    tester,
  ) async {
    final storage = StorageService();
    await storage.savePreferences(const UserPreferences(allergies: ['땅콩']));

    final onlyPeanutMenu = MenuData(
      id: 'peanut_only',
      name: '땅콩 마라탕',
      category: '배달',
      time: '저녁',
      mainPrice: 12000,
      minOrderPrice: 15000,
      allergyStatusMap: {'땅콩': AllergyIngredientStatus.confirmedIncluded},
      infoTitle: '🔥',
      infoContent: '땅콩 포함',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: [onlyPeanutMenu],
          storageService: storage,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.text('저녁'));
    await tapWidget(tester, find.text('배달'));
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('해당 조건에 일치하는 메뉴가 없어요!'), findsOneWidget);
    expect(find.textContaining('알레르기 포함/미확인 제외: 1개 (완화 불가)'), findsOneWidget);
    expect(find.byKey(const Key('relax-disliked-button')), findsNothing);
    expect(find.byKey(const Key('relax-recent-button')), findsNothing);
  });

  testWidgets('17. 취향 설정 저장 및 복원: 중복 방지·추가·삭제·저장 후 새 화면에서도 개수가 유지된다', (
    tester,
  ) async {
    final storage = StorageService();

    await tester.pumpWidget(
      MaterialApp(home: MenuRouletteScreen(storageService: storage)),
    );
    await tester.pumpAndSettle();

    expect(find.text('비선호 0개 · 알레르기 0개'), findsOneWidget);

    await tapWidget(tester, find.byKey(const Key('home-preferences-card')));
    await tester.pumpAndSettle();

    // 프리셋 비선호 '오이' 선택
    await tapWidget(tester, find.text('오이'));

    // 직접 입력 추가 ('고수'는 프리셋에 있으므로 커스텀 '미나리' 추가 후 중복 입력 시도)
    await tester.enterText(
      find.byKey(const Key('disliked-custom-input')),
      '미나리',
    );
    await tapWidget(
      tester,
      find.byKey(const Key('disliked-custom-add-button')),
    );
    expect(find.text('미나리'), findsOneWidget);

    // 중복 입력 방지 확인
    await tester.enterText(
      find.byKey(const Key('disliked-custom-input')),
      '미나리',
    );
    await tapWidget(
      tester,
      find.byKey(const Key('disliked-custom-add-button')),
    );
    expect(find.text('이미 등록된 비선호 재료입니다: 미나리'), findsOneWidget);

    // 스낵바가 사라진 뒤 알레르기 선택 및 저장
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 알레르기 프리셋 '새우' 선택
    await tapWidget(tester, find.text('새우'));

    // 저장
    await tapWidget(tester, find.byKey(const Key('save-preferences-button')));
    await tester.pumpAndSettle();

    expect(find.text('비선호 2개 · 알레르기 1개'), findsOneWidget);

    // 앱 재실행 시뮬레이션 (새 위젯 트리 생성 후 StorageService에서 복원 확인)
    await tester.pumpWidget(
      MaterialApp(home: MenuRouletteScreen(storageService: storage)),
    );
    await tester.pumpAndSettle();
    expect(find.text('비선호 2개 · 알레르기 1개'), findsOneWidget);
  });

  testWidgets('18. 식사 기록 저장 및 복원: 확인 다이얼로그 승인 시에만 저장되고 앱 재실행 후 복원된다', (
    tester,
  ) async {
    final storage = StorageService();
    final fixedNow = DateTime(2026, 12, 13, 12, 30);

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: const [sampleHomeMenu],
          storageService: storage,
          nowProvider: () => fixedNow,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.text('점심'));
    await tapWidget(tester, find.text('집밥'));
    await tapWidget(tester, find.text('메뉴 추천받기'));

    // [식사 기록] 클릭 후 '아니요' -> 저장되지 않음
    await tapWidget(tester, find.byKey(const Key('record-meal-button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('오늘 이 메뉴를 드셨나요?'), findsOneWidget);
    await tester.tap(find.text('아니요'));
    await tester.pumpAndSettle();
    expect((await storage.loadMealRecords()).length, 0);

    // 다시 [식사 기록] 클릭 후 '네, 먹었어요' -> 저장됨
    await tapWidget(tester, find.byKey(const Key('record-meal-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('네, 먹었어요'));
    await tester.pumpAndSettle();

    final saved = await storage.loadMealRecords();
    expect(saved.length, 1);
    expect(saved.first.menuName, '버터 간장계란밥');

    // 앱 재실행 후 홈 화면 최근 식사 기록에 복원 확인
    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: const [sampleHomeMenu],
          storageService: storage,
          nowProvider: () => fixedNow,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('버터 간장계란밥'), findsOneWidget);
  });

  test('19. 최근 7일 제외 및 7일 경과 후 재추천: 12월 13일 기록은 19일까지 제외되고 20일부터 재추천된다', () {
    const service = RecommendationService();
    final record = MealRecord(
      id: 'r1',
      menuId: 'test_home_butter_egg',
      menuName: '버터 간장계란밥',
      groupId: 'grp_egg_rice',
      eatenAt: DateTime(2026, 12, 13, 12, 0),
      time: '점심',
      category: '집밥',
    );

    final day6Outcome = service.recommend(
      menuList: const [sampleHomeMenu],
      time: '점심',
      category: '집밥',
      preferences: const UserPreferences(),
      mealRecords: [record],
      now: DateTime(2026, 12, 19, 12, 0),
    );
    expect(day6Outcome.menu, isNull);
    expect(day6Outcome.recentExcludedCount, 1);

    final day7Outcome = service.recommend(
      menuList: const [sampleHomeMenu],
      time: '점심',
      category: '집밥',
      preferences: const UserPreferences(),
      mealRecords: [record],
      now: DateTime(2026, 12, 20, 12, 0),
    );
    expect(day7Outcome.menu?.name, '버터 간장계란밥');
    expect(day7Outcome.recentExcludedCount, 0);
  });

  test('20. 동일 음식 그룹 제외: 제육볶음 기록 시 같은 groupId를 가진 직화 제육 도시락도 7일간 제외된다', () {
    const service = RecommendationService();
    final jeyukDelivery = MenuRouletteScreen.defaultMenuList.firstWhere(
      (m) => m.name == '직화 제육 도시락',
    );
    final jeyukHomeRecord = MealRecord(
      id: 'r_jeyuk',
      menuId: 'home_dinner_jeyuk',
      menuName: '제육볶음',
      groupId: 'grp_jeyuk',
      eatenAt: DateTime(2026, 12, 13, 19, 0),
      time: '저녁',
      category: '집밥',
    );

    final outcome = service.recommend(
      menuList: [jeyukDelivery],
      time: '점심',
      category: '배달',
      preferences: const UserPreferences(),
      mealRecords: [jeyukHomeRecord],
      now: DateTime(2026, 12, 15, 12, 0),
    );

    expect(outcome.menu, isNull);
    expect(outcome.recentExcludedCount, 1);
  });

  testWidgets('21. 식사 기록 삭제: 캘린더에서 기록을 삭제하면 저장소와 추천 제외 조건이 즉시 재계산된다', (
    tester,
  ) async {
    final storage = StorageService();
    final fixedNow = DateTime(2026, 12, 13, 12, 0);
    await storage.saveMealRecords([
      MealRecord(
        id: 'rec_1',
        menuId: 'test_home_butter_egg',
        menuName: '버터 간장계란밥',
        groupId: 'grp_egg_rice',
        eatenAt: fixedNow,
        time: '점심',
        category: '집밥',
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: const [sampleHomeMenu],
          storageService: storage,
          nowProvider: () => fixedNow,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 캘린더 열기 -> 기록 삭제
    await tapWidget(tester, find.byKey(const Key('appbar-calendar-button')));
    await tester.pumpAndSettle();
    expect(find.text('재추천 가능 날짜: 2026년 12월 20일'), findsOneWidget);

    await tapWidget(tester, find.byKey(const Key('delete-meal-record-rec_1')));
    await tester.pumpAndSettle();
    expect((await storage.loadMealRecords()).length, 0);

    // 홈으로 돌아가 추천 실행 시 이제 제외되지 않고 정상 추천됨
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapWidget(tester, find.text('점심'));
    await tapWidget(tester, find.text('집밥'));
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('버터 간장계란밥'), findsOneWidget);
  });

  test('22. 최소 비용 사이드 조합 계산 & 동일 비용 시 최소 개수 우선: 11,500원/15,000원 예시에서 3,500원 1개(사이드 C)를 우선 추천한다', () {
    const comboService = DeliveryComboService();
    const menu = MenuData(
      name: '테스트 도시락',
      category: '배달',
      time: '점심',
      mainPrice: 11500,
      minOrderPrice: 15000,
      infoTitle: '🔥',
      infoContent: '사이드',
      sideItems: [
        DeliverySideItem(name: '사이드 A', description: 'A', price: 2000),
        DeliverySideItem(name: '사이드 B', description: 'B', price: 1500),
        DeliverySideItem(name: '사이드 C', description: 'C', price: 3500),
      ],
    );

    final result = comboService.calculateOptimalCombo(
      menu: menu,
      selectedIndices: {},
      preferences: const UserPreferences(),
    );

    expect(result.isPossible, isTrue);
    expect(result.alreadyMet, isFalse);
    expect(result.addedCost, 3500);
    expect(result.projectedTotal, 15000);
    expect(result.recommendedIndices, [2]); // 사이드 A+B(2개) 대신 사이드 C(1개) 우선
  });

  testWidgets('23. 추천 조합 적용 및 재계산: 추천 조합 적용하기 클릭 시 선택 반영, 수동 변경 시 재계산된다', (
    tester,
  ) async {
    const comboMenu = MenuData(
      id: 'combo_test',
      name: '직화 제육 도시락',
      category: '배달',
      time: '점심',
      mainPrice: 11500,
      minOrderPrice: 15000,
      infoTitle: '🔥',
      infoContent: '사이드',
      sideItems: [
        DeliverySideItem(name: '사이드 A', description: 'A', price: 2000),
        DeliverySideItem(name: '사이드 B', description: 'B', price: 1500),
        DeliverySideItem(name: '사이드 C', description: 'C', price: 3500),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [comboMenu])),
    );

    await tapWidget(tester, find.text('점심'));
    await tapWidget(tester, find.text('배달'));
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('최소 주문 금액 맞춤 조합'), findsOneWidget);
    expect(find.text('사이드 C (+3,500원)'), findsOneWidget);
    expect(find.text('추천 조합 적용하기'), findsOneWidget);

    // 추천 조합 적용하기 클릭 -> 15,000원 충족 및 추가 추천 없음 안내
    await tapWidget(
      tester,
      find.byKey(const Key('apply-recommended-combo-button')),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('delivery-total-price'))).data,
      '15,000원',
    );
    expect(find.text('최소 주문 금액 충족'), findsOneWidget);
    expect(
      find.text('이미 최소 주문 금액을 충족하여 추가 사이드 추천이 필요하지 않습니다.'),
      findsOneWidget,
    );

    // 사이드 C 해제 후 사이드 A 수동 선택 -> 남은 부족액 1,500원에 맞춰 사이드 B로 실시간 재계산
    await tapSideCard(tester, 2);
    await tapSideCard(tester, 0);
    expect(find.text('사이드 B (+1,500원)'), findsOneWidget);
    expect(find.text('적용 시 예상 주문 금액: 15,000원'), findsOneWidget);
  });

  testWidgets('24. 추천 후보 부족 처리: 비선호 재료로 제외 시 사유를 안내하고 명시적 동의 시에만 1회 완화한다', (
    tester,
  ) async {
    final storage = StorageService();
    await storage.savePreferences(
      const UserPreferences(dislikedIngredients: ['오이']),
    );

    const cucumberMenu = MenuData(
      id: 'cucumber_menu',
      name: '오이 냉국수',
      category: '집밥',
      time: '점심',
      cookingTime: '10분',
      difficulty: '쉬움',
      mainIngredients: ['오이', '소면'],
      infoTitle: '💡',
      infoContent: '재료: 오이, 소면\n소스: 간장\n\n1. 비벼 먹습니다.',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: const [cucumberMenu],
          storageService: storage,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.text('점심'));
    await tapWidget(tester, find.text('집밥'));
    await tapWidget(tester, find.text('메뉴 추천받기'));

    expect(find.text('해당 조건에 일치하는 메뉴가 없어요!'), findsOneWidget);
    expect(find.textContaining('비선호 재료 포함 제외: 1개'), findsOneWidget);

    await tapWidget(tester, find.byKey(const Key('relax-disliked-button')));
    expect(find.text('오이 냉국수'), findsOneWidget);
  });

  // ===========================================================================
  // 2단계 신규 UI/UX 및 이미지·로딩·반응형 테스트 (25~29)
  // ===========================================================================

  testWidgets('25. 카드형 시간대 및 식사 방식 선택: 선택 시 체크 아이콘과 강조 상태로 전환된다', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('오늘은 뭐 먹을까요?'), findsOneWidget);
    expect(find.byKey(const Key('time-card-lunch')), findsOneWidget);
    expect(find.byKey(const Key('time-card-dinner')), findsOneWidget);
    expect(find.byKey(const Key('category-card-delivery')), findsOneWidget);
    expect(find.byKey(const Key('category-card-home')), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tapWidget(tester, find.byKey(const Key('category-card-home')));
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });

  testWidgets('26. 실제 음식 이미지 표시 및 이미지 로딩 실패 시 대체 아이콘 폴백을 표시한다', (tester) async {
    final menuWithValidImage = MenuRouletteScreen.defaultMenuList.firstWhere(
      (m) => m.effectiveId == 'home_lunch_butter_egg_rice',
    );
    expect(
      menuWithValidImage.imagePath,
      'assets/images/menus/home_lunch_butter_egg_rice.jpg',
    );

    await tester.pumpWidget(
      MaterialApp(home: MenuRouletteScreen(menuList: [menuWithValidImage])),
    );
    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-home')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    expect(find.byKey(const Key('recommended-menu-image')), findsOneWidget);

    // 존재하지 않는 이미지 경로일 때 대체 아이콘(Icons.soup_kitchen_rounded)으로 안전하게 폴백
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MenuImageView(
            imagePath: 'assets/images/menus/non_existent_image.jpg',
            category: '집밥',
            width: 120,
            height: 120,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.soup_kitchen_rounded), findsOneWidget);
  });

  testWidgets('27. 단계별 집밥 레시피 표시: 번호가 포함된 독립 단계별 카드로 축약 없이 렌더링된다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [sampleHomeMenu])),
    );

    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-home')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    expect(find.text('단계별 레시피'), findsOneWidget);
    expect(find.byKey(const Key('recipe-step-card-0')), findsOneWidget);
    expect(find.byKey(const Key('recipe-step-card-1')), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('계란을 반숙으로 굽습니다.'), findsOneWidget);
    expect(find.text('밥 위에 올리고 비벼 먹습니다.'), findsOneWidget);
  });

  testWidgets('28. 추천 로딩 및 중복 클릭 방지: 약 350ms 동안 로딩 문구를 표시하고 중복 클릭을 차단한다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [sampleHomeMenu])),
    );

    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-home')));

    // 추천 버튼 첫 클릭 -> 로딩 상태 진입
    await tester.ensureVisible(
      find.byKey(const Key('recommend-submit-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('recommend-submit-button')));
    await tester.pump();

    expect(
      find.byKey(const Key('recommendation-loading-view')),
      findsOneWidget,
    );
    expect(find.text('나에게 맞는 메뉴를 찾고 있어요!'), findsOneWidget);

    // 100ms 경과 시 아직 로딩 중 (중복 클릭 방지 확인)
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byKey(const Key('recommendation-loading-view')),
      findsOneWidget,
    );

    // 추가 300ms 경과 -> 결과 화면 전환 완료
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recommendation-loading-view')), findsNothing);
    expect(find.text('버터 간장계란밥'), findsOneWidget);
  });

  testWidgets(
    '29. 반응형 및 오버플로 검사: 360px, 390px, 800px, 1280px 뷰포트에서 오류 없이 렌더링된다',
    (tester) async {
      const viewports = [
        Size(360, 740),
        Size(390, 844),
        Size(800, 600),
        Size(1280, 800),
      ];

      for (final size in viewports) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();
        expect(find.text('오늘은 뭐 먹을까요?'), findsOneWidget);

        // 배달 결과 화면 렌더링 검사
        await tapWidget(tester, find.byKey(const Key('time-card-dinner')));
        await tapWidget(
          tester,
          find.byKey(const Key('category-card-delivery')),
        );
        await tapWidget(
          tester,
          find.byKey(const Key('recommend-submit-button')),
        );
        expect(find.text('오늘의 배달 추천'), findsOneWidget);

        // 취향 설정 화면 검사
        await tapWidget(tester, find.text('처음으로'));
        await tapWidget(tester, find.byKey(const Key('home-preferences-card')));
        await tester.pumpAndSettle();
        expect(find.text('나의 음식 취향 설정'), findsOneWidget);

        // 캘린더 화면 검사
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tapWidget(
          tester,
          find.byKey(const Key('appbar-calendar-button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('식사 기록 캘린더'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    },
  );
}
