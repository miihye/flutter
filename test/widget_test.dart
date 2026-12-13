import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    mainIngredients: ['밀떡', '어묵'],
    seasonings: ['고추장'],
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent: '추천 사이드 메뉴:\n• 바삭한 모둠 튀김\n• 쿨피스',
    sideItems: [
      DeliverySideItem(name: '바삭한 모둠 튀김', description: '국물에 푹 찍어 먹을 모둠 튀김'),
      DeliverySideItem(name: '쿨피스 (930ml)', description: '매운맛을 달래줄 쿨피스'),
      DeliverySideItem(name: '참치마요 컵밥', description: '국물에 비벼 먹는 컵밥'),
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

    await tapWidget(tester, find.text('점심'));
    await tester.pump();

    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

    expect(find.text('시간대와 식사 방식을 모두 선택해주세요!'), findsOneWidget);
    expect(find.text('언제 먹을까요?'), findsOneWidget);
  });

  testWidgets('2. AC-02/AC-03/FR-06: 집밥 추천 시 상단 조리 시간·난이도 배지와 재료/소스 칩을 표시한다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MenuRouletteScreen(menuList: [sampleHomeMenu])),
    );

    await tapWidget(tester, find.text('점심'));
    await tapWidget(tester, find.text('집밥'));
    await tester.pump();
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

    expect(find.text('버터 간장계란밥'), findsOneWidget);
    expect(find.text('조리 시간 10분'), findsOneWidget);
    expect(find.text('난이도 쉬움'), findsOneWidget);
    expect(find.text('준비할 재료'), findsOneWidget);
    expect(find.text('소스 및 양념'), findsOneWidget);
    expect(find.text('밥 1공기'), findsOneWidget);
    expect(find.text('진간장 1.5스푼'), findsOneWidget);
  });

  // 삭제 사유(3번): 배달 파트 가격·최소 주문 금액 기능 완전 제거에 따라
  // 가격 계산 테스트를 사이드 선택/해제 및 가격 정보 미노출 검증으로 대체
  testWidgets('3. FR-07: 배달 사이드 선택/해제 상태가 갱신되고 가격·최소 주문 정보는 노출되지 않는다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [sampleDeliveryMenu]),
      ),
    );

    await tapWidget(tester, find.text('저녁'));
    await tapWidget(tester, find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

    expect(find.text('메인만 먹기'), findsOneWidget);
    expect(find.textContaining('원'), findsNothing);
    expect(find.textContaining('최소 주문'), findsNothing);
    expect(find.textContaining('예상 주문 금액'), findsNothing);
    expect(find.byKey(const Key('cost-calculator-card')), findsNothing);

    await tapSideCard(tester, 1);
    expect(find.text('1개 선택됨'), findsOneWidget);

    await tapSideCard(tester, 0);
    expect(find.text('2개 선택됨'), findsOneWidget);

    await tapSideCard(tester, 0);
    await tapSideCard(tester, 1);
    expect(find.text('메인만 먹기'), findsOneWidget);
  });

  testWidgets('4. FR-08/AC-05: 다른 메뉴 재추천 및 처음으로 버튼 클릭 시 사이드 선택 상태가 초기화된다', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MenuRouletteScreen(menuList: [sampleDeliveryMenu]),
      ),
    );

    await tapWidget(tester, find.text('저녁'));
    await tapWidget(tester, find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

    await tapSideCard(tester, 0);
    expect(find.text('1개 선택됨'), findsOneWidget);

    await tapWidget(tester, find.text('다른 메뉴'));
    expect(find.text('메인만 먹기'), findsOneWidget);

    await tapSideCard(tester, 0);
    await tapWidget(tester, find.text('처음으로'));

    expect(find.text('언제 먹을까요?'), findsOneWidget);

    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));
    expect(find.text('시간대와 식사 방식을 모두 선택해주세요!'), findsOneWidget);
  });

  // 삭제 사유(5번): 최소 주문 금액 기능 제거에 따라, 모든 사이드가 취향·알레르기 조건으로 제외될 때
  // 메인 단독 구성을 안내하는 경계 사례 테스트로 대체
  testWidgets('5. 경계 사례: 취향·알레르기 조건을 통과한 사이드가 없으면 메인 단독 구성을 안내한다', (
    tester,
  ) async {
    final storage = StorageService();
    await storage.savePreferences(
      const UserPreferences(dislikedIngredients: ['오이']),
    );

    const singleSideMenu = MenuData(
      id: 'bossam_cucumber_side',
      name: '1인 보쌈 정식',
      category: '배달',
      time: '저녁',
      soloMealInfo: '1인 보쌈 정식 기준',
      infoTitle: '🔥 최고의 사이드 꿀조합',
      infoContent: '사이드',
      sideItems: [
        DeliverySideItem(
          name: '오이 무침',
          description: '아삭한 오이 무침',
          ingredients: ['오이'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: const [singleSideMenu],
          storageService: storage,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.byKey(const Key('time-card-dinner')));
    await tapWidget(tester, find.byKey(const Key('category-card-delivery')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    expect(
      find.text('현재 비선호·알레르기 조건을 통과한 추가 사이드가 없어 메인 메뉴 단독 구성을 추천해요.'),
      findsOneWidget,
    );
    expect(find.text('메인만 먹기'), findsOneWidget);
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

    await tapWidget(tester, find.text('점심'));
    await tapWidget(tester, find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

    expect(find.text('기본 배달 안내 텍스트입니다.'), findsOneWidget);
    expect(find.byKey(const Key('delivery-total-price')), findsNothing);
  });

  testWidgets('7. 기본 앱(MyApp) 저녁 배달 추천 스모크 테스트', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tapWidget(tester, find.text('저녁'));
    await tapWidget(tester, find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

    expect(find.text('오늘의 배달 한 끼 추천'), findsOneWidget);
    expect(find.byKey(const Key('delivery-reason-card')), findsOneWidget);
    expect(
      find.byKey(const Key('personalized-meal-plan-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('delivery-search-keywords-card')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('delivery-side-card-0')), findsOneWidget);
    expect(find.byKey(const Key('cost-calculator-card')), findsNothing);
    expect(find.textContaining('최소 주문'), findsNothing);
    expect(find.textContaining('예상 주문 금액'), findsNothing);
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
        infoTitle: '🔥 최고의 사이드 꿀조합',
        infoContent: '추천 사이드 메뉴:\n• 날치알 주먹밥',
        sideItems: [
          DeliverySideItem(name: '날치알 주먹밥', description: '매운맛을 잡아주는 주먹밥'),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: MenuRouletteScreen(
            menuList: [sampleDeliveryMenu, secondDeliveryMenu],
          ),
        ),
      );

      await tapWidget(tester, find.text('저녁'));
      await tapWidget(tester, find.text('배달'));
      await tester.pump();
      await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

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
        expect(find.text('메인만 먹기'), findsOneWidget);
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

      await tapWidget(tester, find.text('점심'));
      await tapWidget(tester, find.text('집밥'));
      await tester.pump();
      await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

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

    await tapWidget(tester, find.text('점심'));
    await tapWidget(tester, find.text('집밥'));
    await tester.pump();
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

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

    await tapWidget(tester, find.text('저녁'));
    await tapWidget(tester, find.text('배달'));
    await tester.pump();
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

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
      expect(menu.featureTags, isNotEmpty);
      expect(menu.soloMealInfo, isNotNull);
      expect(menu.mainDescription, isNotNull);
      expect(menu.standaloneAdvice, isNotNull);
      expect(menu.searchKeywords, isNotEmpty);
      expect(menu.sideItems.length, greaterThanOrEqualTo(3));
      for (final side in menu.sideItems) {
        expect(side.pairingReason, isNotNull);
      }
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
      await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

      final firstName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(firstName, isNotNull);

      if (isHome) {
        expect(find.text('준비할 재료'), findsOneWidget);
        expect(find.text('소스 및 양념'), findsOneWidget);
      } else {
        expect(find.byKey(const Key('delivery-reason-card')), findsOneWidget);
        expect(
          find.byKey(const Key('personalized-meal-plan-card')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('delivery-side-card-0')), findsOneWidget);
      }

      await tapWidget(tester, find.text('다른 메뉴'));

      final secondName = tester
          .widget<Text>(find.byKey(const Key('recommended-menu-name')))
          .data;
      expect(secondName, isNot(equals(firstName)));

      await tapWidget(tester, find.text('처음으로'));
      expect(find.text('언제 먹을까요?'), findsOneWidget);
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
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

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
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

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
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

    expect(find.text('버터 간장계란밥'), findsOneWidget);
  });

  // 삭제 사유(22번): 최소 비용·최소 주문 금액 기준 조합 계산 기능 완전 제거에 따라
  // 가격과 무관하게 음식 궁합 우선순위 및 1인 식사량 기준 추천을 검증하는 테스트로 대체
  test('22. 궁합 기반 한 끼 사이드 추천: 가격과 무관하게 comboPriority 순으로 최대 2개까지 추천한다', () {
    const comboService = DeliveryComboService();
    const menu = MenuData(
      name: '테스트 도시락',
      category: '배달',
      time: '점심',
      soloMealInfo: '1인 도시락 기준',
      infoTitle: '🔥',
      infoContent: '사이드',
      sideItems: [
        DeliverySideItem(name: '사이드 A', description: 'A', comboPriority: 3),
        DeliverySideItem(name: '사이드 B', description: 'B', comboPriority: 1),
        DeliverySideItem(name: '사이드 C', description: 'C', comboPriority: 2),
      ],
    );

    final plan = comboService.buildPersonalizedMealPlan(
      menu: menu,
      preferences: const UserPreferences(),
    );

    expect(plan.recommendedSideIndices, [1, 2]);
  });

  // 삭제 사유(23번): 참고용 비용 계산 및 추천 조합 적용 버튼 제거에 따라
  // 배달 추천 결과 화면에 가격·최소 주문 문구가 전혀 노출되지 않고,
  // 기존 estimatedTotalPrice가 포함된 저장 기록도 호환 로드됨을 검증하는 테스트로 대체
  testWidgets('23. 가격 정보 미노출 및 기존 저장 식사 기록(estimatedTotalPrice 포함) 호환성 검증', (
    tester,
  ) async {
    final storage = StorageService();
    // 기존 버전에서 저장된 estimatedTotalPrice 포함 JSON 호환 확인
    final legacyRecord = MealRecord.fromJson({
      'id': 'legacy_1',
      'menuId': 'delivery_lunch_tonkatsu',
      'menuName': '수제 돈카츠 정식',
      'groupId': 'grp_tonkatsu',
      'eatenAt': '2026-12-13T12:00:00.000',
      'time': '점심',
      'category': '배달',
      'selectedSides': ['미니 우동'],
      'estimatedTotalPrice': 15000,
    });
    await storage.saveMealRecords([legacyRecord]);

    final deliveryMenu = MenuRouletteScreen.defaultMenuList.firstWhere(
      (m) => m.effectiveId == 'delivery_lunch_jeyuk_bento',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: [deliveryMenu],
          storageService: storage,
          nowProvider: () => DateTime(2026, 12, 13, 12, 30),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 캘린더에서 기존 레거시 기록 조회 시 가격은 숨기고 선택한 사이드만 표시됨
    await tapWidget(tester, find.byKey(const Key('appbar-calendar-button')));
    await tester.pumpAndSettle();
    expect(find.text('수제 돈카츠 정식'), findsOneWidget);
    expect(find.text('선택한 사이드: 미니 우동'), findsOneWidget);
    expect(find.textContaining('예상 금액'), findsNothing);
    expect(find.textContaining('15,000원'), findsNothing);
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
    await tapWidget(tester, find.text('나만의 한 끼 추천받기'));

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

    expect(find.text('오늘, 어떤 한 끼를 먹을까요?'), findsOneWidget);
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

      await StorageService().savePreferences(
        const UserPreferences(
          dislikedIngredients: ['오이', '당근', '양파', '가지'],
          allergies: ['게'],
        ),
      );

      for (final size in viewports) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();
        expect(find.text('오늘, 어떤 한 끼를 먹을까요?'), findsOneWidget);
        expect(find.text('비선호 4개 · 알레르기 1개'), findsOneWidget);

        final homeCardSize = tester.getSize(
          find.byKey(const Key('category-card-home')),
        );
        final deliveryCardSize = tester.getSize(
          find.byKey(const Key('category-card-delivery')),
        );
        expect(homeCardSize.height, deliveryCardSize.height);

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
        expect(find.text('오늘의 배달 한 끼 추천'), findsOneWidget);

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

  // ===========================================================================
  // 최종 배달 핵심 가치 전환 신규 테스트 (30~34)
  // ===========================================================================

  testWidgets('30. 추가 필수 선택 없이 추천 가능 & 홈 배달 카드 문구 변경 확인', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('나에게 맞는 한 끼 조합'), findsOneWidget);
    expect(find.text('최소 비용 사이드 조합 추천'), findsNothing);

    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-delivery')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    expect(find.text('오늘의 배달 한 끼 추천'), findsOneWidget);
  });

  test('31. 배달 음식 조합 자동 추천: 가격과 무관하게 궁합·우선순위와 취향·알레르기 조건으로 사이드를 추천한다', () {
    const comboService = DeliveryComboService();
    final testMenu = MenuData(
      id: 'combo_pref_test',
      name: '테스트 세트',
      category: '배달',
      time: '저녁',
      soloMealInfo: '1인 세트 기준',
      infoTitle: '🔥',
      infoContent: '사이드',
      sideItems: [
        DeliverySideItem(
          name: '고소한 계란찜',
          description: '계란찜',
          ingredients: const ['달걀'],
          allergyStatusMap: buildAllergyMap(included: {'달걀'}),
          pairingReason: '부드러운 식감',
          comboPriority: 1,
        ),
        DeliverySideItem(
          name: '양파 샐러드',
          description: '양파',
          ingredients: const ['양파'],
          allergyStatusMap: buildAllergyMap(),
          pairingReason: '상큼함',
          comboPriority: 2,
        ),
        DeliverySideItem(
          name: '담백한 두부국',
          description: '두부국',
          ingredients: const ['두부'],
          allergyStatusMap: buildAllergyMap(included: {'대두'}),
          pairingReason: '따뜻한 국물',
          comboPriority: 3,
        ),
      ],
    );

    // 달걀 알레르기 + 양파 비선호 등록 시 1·2순위 사이드 제외, 3순위 '담백한 두부국'만 자동 추천
    final plan = comboService.buildPersonalizedMealPlan(
      menu: testMenu,
      preferences: const UserPreferences(
        dislikedIngredients: ['양파'],
        allergies: ['달걀'],
      ),
    );

    expect(plan.recommendedSideIndices, [2]);
    expect(plan.blockedSideIndices, containsAll([0, 1]));
  });

  testWidgets('32. 실제 조건에 근거한 추천 이유 표시: 비선호·식사 기록이 실제 반영 여부대로 표시된다', (
    tester,
  ) async {
    final storage = StorageService();
    await storage.savePreferences(
      const UserPreferences(dislikedIngredients: ['고수']),
    );

    final deliveryMenu = MenuRouletteScreen.defaultMenuList.firstWhere(
      (m) => m.effectiveId == 'delivery_lunch_tonkatsu',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: [deliveryMenu],
          storageService: storage,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-delivery')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    expect(find.byKey(const Key('delivery-reason-card')), findsOneWidget);
    expect(find.text('선택 조건: 점심 · 배달 추천'), findsOneWidget);
    expect(find.text('비선호 재료 1개 제외 조건을 반영했어요.'), findsOneWidget);
    expect(find.text('최근 7일 내 식사 기록이 없어 이력 제한 없이 추천했어요.'), findsOneWidget);
  });

  testWidgets('33. 사이드 변경 및 해제 & 배달 검색 키워드 복사 버튼 동작 확인', (tester) async {
    final deliveryMenu = MenuRouletteScreen.defaultMenuList.firstWhere(
      (m) => m.effectiveId == 'delivery_lunch_tonkatsu',
    );

    await tester.pumpWidget(
      MaterialApp(home: MenuRouletteScreen(menuList: [deliveryMenu])),
    );

    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-delivery')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    // 초기 자동 추천 사이드(미니 우동 + 양배추 샐러드 = 2개) 선택됨
    expect(find.text('2개 선택됨'), findsOneWidget);

    // 1개 해제 -> 1개 선택됨
    await tapSideCard(tester, 0);
    expect(find.text('1개 선택됨'), findsOneWidget);

    // 나머지 1개도 해제 -> '메인만 먹기'
    await tapSideCard(tester, 1);
    expect(find.text('메인만 먹기'), findsOneWidget);

    // 배달 검색 키워드 복사 버튼 클릭 (플랫폼 클립보드 모킹으로 실제 복사 문자열까지 검증)
    String? copiedClipboardText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (methodCall) async {
        if (methodCall.method == 'Clipboard.setData') {
          copiedClipboardText =
              (methodCall.arguments as Map<dynamic, dynamic>)['text']
                  as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    final copyFinder = find.byKey(const Key('copy-search-keywords-button'));
    await tester.ensureVisible(copyFinder);
    await tester.pumpAndSettle();
    await tester.tap(copyFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(copiedClipboardText, contains('수제 돈카츠 정식'));
    expect(find.textContaining('검색어를 복사했어요:'), findsOneWidget);
  });

  // 삭제 사유(34번): 참고용 비용 계산 영역 완전 삭제에 따라
  // 배달 추천 화면과 식사 기록 저장 시 가격 관련 문구·금액이 전혀 노출되지 않음을 검증하는 테스트로 대체
  testWidgets('34. 배달 추천 및 식사 기록 저장 후에도 가격 관련 문구와 금액이 노출되지 않는다', (
    tester,
  ) async {
    final storage = StorageService();
    final fixedNow = DateTime(2026, 12, 13, 18, 30);
    final deliveryMenu = MenuRouletteScreen.defaultMenuList.firstWhere(
      (m) => m.effectiveId == 'delivery_lunch_tonkatsu',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: [deliveryMenu],
          storageService: storage,
          nowProvider: () => fixedNow,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-delivery')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    expect(find.byKey(const Key('cost-calculator-card')), findsNothing);
    expect(find.byKey(const Key('delivery-total-price')), findsNothing);
    expect(find.textContaining('원'), findsNothing);
    expect(find.textContaining('최소 주문'), findsNothing);

    // 식사 기록 저장 -> 캘린더에서 사이드는 표시되고 가격은 미노출됨
    await tapWidget(tester, find.byKey(const Key('record-meal-button')));
    await tester.tap(find.text('네, 먹었어요'));
    await tester.pumpAndSettle();

    await tapWidget(tester, find.byKey(const Key('appbar-calendar-button')));
    await tester.pumpAndSettle();
    expect(find.text('수제 돈카츠 정식'), findsOneWidget);
    expect(find.textContaining('선택한 사이드:'), findsOneWidget);
    expect(find.textContaining('예상 금액'), findsNothing);
  });

  testWidgets('35. 올리브 그린 디자인 시스템, 홈 음식 이미지 및 선택 카드 상태가 정상 표시된다', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // 올리브 그린 & 웜 베이지 테마 확인
    final theme = Theme.of(tester.element(find.byType(Scaffold).first));
    expect(theme.scaffoldBackgroundColor, AppTheme.background);
    expect(AppTheme.primaryOlive, const Color(0xFF627A4D));

    // 홈 배너 및 일러스트 기반 집밥/배달 선택 카드 확인
    expect(find.byKey(const Key('home-hero-banner')), findsOneWidget);
    expect(find.byKey(const Key('home-banner-illustration')), findsOneWidget);
    expect(
      find.byKey(const Key('category-card-home-illustration')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('category-card-delivery-illustration')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('home-banner-food-image')), findsNothing);
    expect(find.byKey(const Key('category-card-home-image')), findsNothing);
    expect(find.byKey(const Key('category-card-delivery-image')), findsNothing);

    // 선택 전 체크 아이콘 없음 -> 점심/집밥 선택 시 체크 아이콘 표시
    expect(find.byIcon(Icons.check_circle), findsNothing);
    await tapWidget(tester, find.byKey(const Key('time-card-lunch')));
    await tapWidget(tester, find.byKey(const Key('category-card-home')));
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });

  testWidgets('36. 나의 음식 취향 카드에 실제 선택한 비선호·알레르기 재료가 표시되고 수정 및 재실행 후에도 유지된다', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-preferences-empty')), findsOneWidget);
    expect(find.text('설정된 재료가 없어요'), findsOneWidget);

    // 설정 화면에서 비선호 4개(오이, 당근, 양파, 버섯) + 알레르기 1개(돼지고기) 선택
    await tapWidget(tester, find.byKey(const Key('home-preferences-card')));
    await tester.pumpAndSettle();

    await tapWidget(tester, find.text('오이'));
    await tapWidget(tester, find.text('당근'));
    await tapWidget(tester, find.text('양파'));
    await tapWidget(tester, find.text('버섯'));
    await tapWidget(tester, find.text('돼지고기'));
    await tapWidget(tester, find.byKey(const Key('save-preferences-button')));
    await tester.pumpAndSettle();

    // 홈 카드 즉시 반영 + 개수 + 최대 3개 및 +1 축약 + 알레르기 표시 확인
    expect(find.text('비선호 4개 · 알레르기 1개'), findsOneWidget);
    expect(find.text('비선호: 오이'), findsOneWidget);
    expect(find.text('당근'), findsOneWidget);
    expect(find.text('양파'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('버섯'), findsNothing);
    expect(find.text('알레르기: 돼지고기'), findsOneWidget);

    // 앱 재실행 시에도 동일하게 복원 표시되는지 확인
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('비선호 4개 · 알레르기 1개'), findsOneWidget);
    expect(find.text('비선호: 오이'), findsOneWidget);
    expect(find.text('알레르기: 돼지고기'), findsOneWidget);
  });

  testWidgets('36. 나의 음식 취향 카드에 실제 선택한 비선호·알레르기 재료가 표시되고 수정 및 재실행 후에도 유지된다', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-preferences-empty')), findsOneWidget);
    expect(find.text('설정된 재료가 없어요'), findsOneWidget);

    // 설정 화면에서 비선호 4개(오이, 당근, 양파, 버섯) + 알레르기 1개(돼지고기) 선택
    await tapWidget(tester, find.byKey(const Key('home-preferences-card')));
    await tester.pumpAndSettle();

    await tapWidget(tester, find.text('오이'));
    await tapWidget(tester, find.text('당근'));
    await tapWidget(tester, find.text('양파'));
    await tapWidget(tester, find.text('버섯'));
    await tapWidget(tester, find.text('돼지고기'));
    await tapWidget(tester, find.byKey(const Key('save-preferences-button')));
    await tester.pumpAndSettle();

    // 홈 카드 즉시 반영 + 개수 + 최대 3개 및 +1 축약 + 알레르기 표시 확인
    expect(find.text('비선호 4개 · 알레르기 1개'), findsOneWidget);
    expect(find.text('비선호: 오이'), findsOneWidget);
    expect(find.text('당근'), findsOneWidget);
    expect(find.text('양파'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('버섯'), findsNothing);
    expect(find.text('알레르기: 돼지고기'), findsOneWidget);

    // 앱 재실행 시에도 동일하게 복원 표시되는지 확인
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('비선호 4개 · 알레르기 1개'), findsOneWidget);
    expect(find.text('비선호: 오이'), findsOneWidget);
    expect(find.text('알레르기: 돼지고기'), findsOneWidget);
  });

  testWidgets('37. 계란 알레르기 등록 시 계란볶음밥(소) 사이드가 붉은색 경고·금지 아이콘과 함께 선택 차단된다', (
    tester,
  ) async {
    final storage = StorageService();
    await storage.savePreferences(const UserPreferences(allergies: ['계란']));

    final malatang = MenuRouletteScreen.defaultMenuList.firstWhere(
      (m) => m.effectiveId == 'delivery_dinner_malatang',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(menuList: [malatang], storageService: storage),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.byKey(const Key('time-card-dinner')));
    await tapWidget(tester, find.byKey(const Key('category-card-delivery')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    expect(
      tester.widget<Text>(find.byKey(const Key('recommended-menu-name'))).data,
      '1인 마라탕',
    );
    expect(find.text('계란볶음밥 (소)'), findsOneWidget);

    // 알레르기 포함 확인 문구, 등록 알레르기 재료명, 매장 확인 안내 유지
    expect(find.text('알레르기 재료 포함 · 선택 불가'), findsOneWidget);
    expect(find.text('등록한 알레르기 재료: 계란'), findsOneWidget);
    expect(find.textContaining('실제 매장별 사용 재료 및 교차접촉'), findsOneWidget);

    // 계란볶음밥(소) 카드(index 2)의 배경색(#FFF0EF), 붉은색 제목, 붉은색 Icons.block 확인
    final eggRiceCardFinder = find.byKey(const Key('delivery-side-card-2'));
    final material = tester.widget<Material>(
      find
          .ancestor(of: eggRiceCardFinder, matching: find.byType(Material))
          .first,
    );
    expect(material.color, const Color(0xFFFFF0EF));

    final titleText = tester.widget<Text>(find.text('계란볶음밥 (소)'));
    expect(titleText.style?.color, const Color(0xFFC62828));

    final blockIcon = tester.widget<Icon>(
      find.descendant(
        of: eggRiceCardFinder,
        matching: find.byIcon(Icons.block),
      ),
    );
    expect(blockIcon.color, const Color(0xFFC62828));

    // 자동 추천에서 계란볶음밥(소) 제외 확인 & 탭해도 선택되지 않음 ('메인만 먹기' 유지)
    expect(
      tester
          .widget<Text>(find.byKey(const Key('recommended-pairing-summary')))
          .data,
      '자동 추천 곁들임: 미니 꿔바로우, 분모자·중국당면 추가',
    );
    expect(find.text('2개 선택됨'), findsOneWidget);
    await tester.ensureVisible(eggRiceCardFinder);
    await tester.pumpAndSettle();
    await tester.tap(eggRiceCardFinder);
    await tester.pumpAndSettle();
    expect(find.text('2개 선택됨'), findsOneWidget);
  });

  testWidgets('38. 배달 사이드의 성분 미확인 알레르기·비선호 제외 구분 및 중복 시 알레르기 우선 표시를 검증한다', (
    tester,
  ) async {
    final storage = StorageService();
    await storage.savePreferences(
      const UserPreferences(
        dislikedIngredients: ['대파', '달걀'],
        allergies: ['메밀'],
      ),
    );

    final customMenu = MenuData(
      id: 'custom_side_eval_menu',
      groupId: 'grp_custom',
      name: '테스트 세트 메뉴',
      category: '배달',
      time: '저녁',
      mainIngredients: const ['닭고기'],
      seasonings: const ['간장'],
      allergyStatusMap: {
        ...buildAllergyMap(),
        '메밀': AllergyIngredientStatus.notInRecipe,
      },
      infoTitle: '구성',
      infoContent: '설명',
      sideItems: [
        DeliverySideItem(
          name: '파채 샐러드',
          description: '상큼한 대파 무침',
          ingredients: const ['대파'],
          allergyStatusMap: {
            ...buildAllergyMap(),
            '메밀': AllergyIngredientStatus.notInRecipe,
          },
          comboPriority: 1,
        ),
        DeliverySideItem(
          name: '계란찜',
          description: '부드러운 달걀찜',
          ingredients: const ['달걀'],
          // 메밀 성분 정보 미등록 -> unconfirmed
          allergyStatusMap: buildAllergyMap(included: const {'달걀'}),
          comboPriority: 2,
        ),
        DeliverySideItem(
          name: '치킨무',
          description: '아삭한 무',
          ingredients: const ['무'],
          allergyStatusMap: {
            ...buildAllergyMap(),
            '메밀': AllergyIngredientStatus.notInRecipe,
          },
          comboPriority: 3,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MenuRouletteScreen(
          menuList: [customMenu],
          storageService: storage,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapWidget(tester, find.byKey(const Key('time-card-dinner')));
    await tapWidget(tester, find.byKey(const Key('category-card-delivery')));
    await tapWidget(tester, find.byKey(const Key('recommend-submit-button')));

    // 1) 비선호만 해당(파채 샐러드): 회색 금지 아이콘 및 회색 배경 + 비선호 재료 표시
    final dislikedCard = find.byKey(const Key('delivery-side-card-0'));
    final dislikedMaterial = tester.widget<Material>(
      find.ancestor(of: dislikedCard, matching: find.byType(Material)).first,
    );
    expect(dislikedMaterial.color, const Color(0xFFEDEDEA));
    expect(find.text('비선호 재료 포함 · 선택 불가'), findsOneWidget);
    expect(find.text('등록한 비선호 재료: 대파'), findsOneWidget);

    // 2) 비선호(달걀)와 알레르기 미확인(메밀) 동시 해당(계란찜): 알레르기 경고 우선 표시
    final unconfirmedCard = find.byKey(const Key('delivery-side-card-1'));
    final unconfirmedMaterial = tester.widget<Material>(
      find.ancestor(of: unconfirmedCard, matching: find.byType(Material)).first,
    );
    expect(unconfirmedMaterial.color, const Color(0xFFFFF0EF));
    expect(find.text('알레르기 성분 미확인 · 선택 불가'), findsOneWidget);
    expect(find.text('등록한 알레르기 재료: 메밀'), findsOneWidget);

    // 3) 통과한 치킨무(index 2)만 자동 추천되고, 비선호·알레르기 카드는 탭해도 선택되지 않음
    expect(
      tester
          .widget<Text>(find.byKey(const Key('recommended-pairing-summary')))
          .data,
      '자동 추천 곁들임: 치킨무',
    );
    expect(find.text('메인만 먹기'), findsOneWidget);
    await tester.ensureVisible(dislikedCard);
    await tester.pumpAndSettle();
    await tester.tap(dislikedCard);
    await tester.tap(unconfirmedCard);
    await tester.pumpAndSettle();
    expect(find.text('메인만 먹기'), findsOneWidget);

    // 통과한 치킨무는 정상 선택 가능
    await tapWidget(tester, find.byKey(const Key('delivery-side-card-2')));
    expect(find.text('1개 선택됨'), findsOneWidget);
  });
}
