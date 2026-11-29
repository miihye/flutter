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
}
