import '../models/menu_models.dart';
import '../models/user_preferences.dart';

Map<String, AllergyIngredientStatus> buildAllergyMap({
  Set<String> included = const {},
  Set<String> unconfirmed = const {},
}) {
  final map = <String, AllergyIngredientStatus>{};
  for (final allergen in UserPreferences.presetAllergies) {
    if (included.contains(allergen)) {
      map[allergen] = AllergyIngredientStatus.confirmedIncluded;
    } else if (unconfirmed.contains(allergen)) {
      map[allergen] = AllergyIngredientStatus.unconfirmed;
    } else {
      map[allergen] = AllergyIngredientStatus.notInRecipe;
    }
  }
  return map;
}

final List<MenuData> defaultMenuDataset = [
  // ===========================================================================
  // 1. 점심 집밥 (8종: 기존 5종 + 신규 3종)
  // ===========================================================================
  MenuData(
    id: 'home_lunch_butter_egg_rice',
    groupId: 'grp_egg_rice',
    name: '버터 간장계란밥',
    imagePath: 'assets/images/menus/home_lunch_butter_egg_rice.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '10분',
    difficulty: '쉬움',
    mainIngredients: const ['밥', '특란', '무염버터', '김가루'],
    seasonings: const ['진간장', '참기름', '통깨', '소금', '후추', '식용유'],
    allergyStatusMap: buildAllergyMap(
      included: {'달걀', '우유', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 특란 1개, 무염버터 1조각(10g), 식용유 1스푼, 부순 김가루 1줌\n'
        '소스: 진간장 1.5스푼, 참기름 1스푼, 통깨 0.5스푼, 소금 한 꼬집, 후추 약간\n\n'
        '1. 달궈진 팬에 식용유를 두르고 계란을 올려 소금 한 꼬집을 뿌린 뒤 반숙으로 굽습니다.\n'
        '2. 갓 지은 따뜻한 밥을 그릇에 담고 가운데에 버터 1조각을 숨겨 녹입니다.\n'
        '3. 진간장, 참기름, 통깨를 작은 볼에 섞어 양념장을 만듭니다.\n'
        '4. 밥 위에 반숙 계란을 올리고 양념장을 빙 둘러 뿌려줍니다.\n'
        '5. 후추를 톡톡 뿌리고 김가루를 올린 뒤, 노른자를 터뜨려 비벼 드세요.',
  ),
  MenuData(
    id: 'home_lunch_tuna_kimchi_fried_rice',
    groupId: 'grp_kimchi_fried_rice',
    name: '참치치즈김치볶음밥',
    imagePath: 'assets/images/menus/home_lunch_tuna_kimchi_fried_rice.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '15분',
    difficulty: '쉬움',
    mainIngredients: const ['밥', '참치', '신김치', '모짜렐라 치즈', '대파', '양파'],
    seasonings: const ['고추장', '설탕', '참기름', '통깨', '식용유'],
    allergyStatusMap: buildAllergyMap(
      included: {'우유', '대두'},
      unconfirmed: {'밀', '조개류'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 참치 1캔(100g), 익은 신김치 1종이컵, 모짜렐라 치즈 1줌, 대파 1/2대, 양파 1/4개, 식용유 2스푼\n'
        '소스: 고추장 0.5스푼, 설탕 0.5스푼, 참기름 1스푼, 통깨 약간\n\n'
        '1. 대파와 양파를 송송 썰어 식용유 2스푼에 볶아 파기름을 냅니다.\n'
        '2. 잘게 썬 신김치와 설탕 0.5스푼을 넣어 신맛을 잡으며 볶습니다.\n'
        '3. 기름을 뺀 참치와 고추장 0.5스푼을 넣고 타지 않게 볶아줍니다.\n'
        '4. 밥 1공기를 넣고 섞으며 볶다가 참기름 1스푼을 두릅니다.\n'
        '5. 밥을 가운데로 모아 모짜렐라 치즈를 듬뿍 올리고 뚜껑을 덮어 1~2분간 녹여냅니다.',
  ),
  MenuData(
    id: 'home_lunch_spam_mayo_bowl',
    groupId: 'grp_spam_mayo',
    name: '스팸 마요 덮밥',
    imagePath: 'assets/images/menus/home_lunch_spam_mayo_bowl.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '12분',
    difficulty: '쉬움',
    mainIngredients: const ['밥', '스팸', '달걀', '양파', '김가루'],
    seasonings: const ['진간장', '올리고당', '맛술', '마요네즈', '식용유'],
    allergyStatusMap: buildAllergyMap(
      included: {'달걀', '대두', '돼지고기'},
      unconfirmed: {'밀', '닭고기'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 스팸 100g, 달걀 2개, 양파 1/4개, 부순 김가루 1줌, 식용유 1스푼\n'
        '소스: 진간장 1.5스푼, 올리고당 1스푼, 맛술 1스푼, 마요네즈 1.5스푼\n\n'
        '1. 스팸은 작은 주사위 모양으로 썰고, 양파는 얇게 채 썰어 준비합니다.\n'
        '2. 팬에 식용유를 두르고 달걀 2개를 부드럽게 스크램블해 덜어둡니다.\n'
        '3. 같은 팬에 스팸과 양파를 노릇하게 볶다가 진간장, 올리고당, 맛술을 넣어 조립니다.\n'
        '4. 그릇에 따뜻한 밥을 담고 스크램블 달걀과 간장 스팸 양파를 올립니다.\n'
        '5. 마요네즈를 지그재그로 뿌리고 김가루를 듬뿍 올려 비벼 드세요.',
  ),
  MenuData(
    id: 'home_lunch_egg_tomato_stir_fry',
    groupId: 'grp_egg_tomato',
    name: '계란 토마토 볶음',
    imagePath: 'assets/images/menus/home_lunch_egg_tomato_stir_fry.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '10분',
    difficulty: '쉬움',
    mainIngredients: const ['달걀', '토마토', '대파', '밥'],
    seasonings: const ['굴소스', '케첩', '설탕', '소금', '후추', '식용유'],
    allergyStatusMap: buildAllergyMap(
      included: {'달걀', '조개류', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 달걀 3개, 완숙 토마토 2개, 대파 1/2대, 식용유 2스푼, 밥 1공기\n'
        '소스: 굴소스 0.5스푼, 케첩 1스푼, 설탕 0.5스푼, 소금 한 꼬집, 후추 약간\n\n'
        '1. 토마토는 한입 크기로 썰고, 달걀은 소금 한 꼬집을 넣어 잘 풀어줍니다.\n'
        '2. 달궈진 팬에 식용유를 두르고 달걀을 몽글몽글하게 80%만 익혀 따로 빼둡니다.\n'
        '3. 팬에 송송 썬 대파와 토마토를 넣고 센 불에서 살짝 볶아즙을 냅니다.\n'
        '4. 굴소스, 케첩, 설탕을 넣어 간을 맞추고 익혀둔 달걀을 다시 넣습니다.\n'
        '5. 후추를 살짝 뿌려 가볍게 섞은 뒤 따뜻한 밥 위에 덮어 즐기세요.',
  ),
  MenuData(
    id: 'home_lunch_daepae_soy_bowl',
    groupId: 'grp_pork_soy_bowl',
    name: '대패삼겹 간장덮밥',
    imagePath: 'assets/images/menus/home_lunch_daepae_soy_bowl.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '15분',
    difficulty: '쉬움',
    mainIngredients: const ['밥', '대패삼겹살', '양파', '대파', '달걀 노른자'],
    seasonings: const ['진간장', '맛술', '설탕', '다진 마늘', '후추'],
    allergyStatusMap: buildAllergyMap(
      included: {'달걀', '대두', '돼지고기'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 대패삼겹살 150g, 양파 1/2개, 대파 1/2대, 달걀 노른자 1개\n'
        '소스: 진간장 2스푼, 맛술 1스푼, 설탕 1스푼, 다진 마늘 0.5스푼, 후추 약간\n\n'
        '1. 양파는 채 썰고 대파는 송송 썰어 준비하며, 소스 재료를 미리 섞어둡니다.\n'
        '2. 달궈진 팬에 대패삼겹살을 올려 노릇하게 굽고 과한 기름은 키친타월로 닦아냅니다.\n'
        '3. 채 썬 양파를 넣어 투명해질 때까지 고기와 함께 볶습니다.\n'
        '4. 섞어둔 간장 소스를 부어 윤기 나게 졸여줍니다.\n'
        '5. 밥 위에 고기와 양파를 수북이 올리고 대파와 달걀 노른자를 얹어 완성합니다.',
  ),
  MenuData(
    id: 'home_lunch_chicken_breast_salad_bowl',
    groupId: 'grp_chicken_salad_bowl',
    name: '닭가슴살 아보카도 샐러드볼',
    imagePath: 'assets/images/menus/home_lunch_chicken_breast_salad_bowl.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '10분',
    difficulty: '쉬움',
    mainIngredients: const ['닭가슴살', '아보카도', '양상추', '방울토마토', '오이'],
    seasonings: const ['올리브유', '레몬즙', '소금', '후추'],
    allergyStatusMap: buildAllergyMap(included: {'닭고기'}),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 닭가슴살 150g, 아보카도 1/2개, 양상추 2줌, 방울토마토 6개, 오이 1/3개\n'
        '소스: 올리브유 1.5스푼, 레몬즙 1스푼, 소금 약간, 후추 약간\n\n'
        '1. 닭가슴살은 한입 크기로 썰어 소금, 후추로 간한 뒤 팬에 노릇하게 굽습니다.\n'
        '2. 양상추는 씻어 물기를 털고, 방울토마토와 오이, 아보카도는 먹기 좋게 썹니다.\n'
        '3. 볼에 채소를 담고 구운 닭가슴살과 아보카도를 올립니다.\n'
        '4. 올리브유와 레몬즙을 섞어 드레싱을 만듭니다.\n'
        '5. 먹기 직전에 드레싱을 뿌려 가볍게 섞어 드세요.',
  ),
  MenuData(
    id: 'home_lunch_mushroom_doenjang_bibimbap',
    groupId: 'grp_veggie_bibimbap',
    name: '버섯 강된장 비빔밥',
    imagePath: 'assets/images/menus/home_lunch_mushroom_doenjang_bibimbap.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '15분',
    difficulty: '쉬움',
    mainIngredients: const ['밥', '표고버섯', '애호박', '양파', '두부', '상추'],
    seasonings: const ['된장', '고춧가루', '다진 마늘', '참기름', '물'],
    allergyStatusMap: buildAllergyMap(included: {'대두'}, unconfirmed: {'밀'}),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 표고버섯 2개, 애호박 1/4개, 양파 1/4개, 두부 1/4모, 상추 4장\n'
        '소스: 시판 된장 1.5스푼, 고춧가루 0.5스푼, 다진 마늘 0.5스푼, 참기름 1스푼, 물 100ml\n\n'
        '1. 표고버섯, 애호박, 양파, 두부를 잘게 다져 준비합니다.\n'
        '2. 작은 냄비에 물 100ml와 된장을 풀고 다진 채소와 두부를 넣습니다.\n'
        '3. 중약불에서 고춧가루와 다진 마늘을 넣고 자작해질 때까지 7분간 끓입니다.\n'
        '4. 그릇에 따뜻한 밥과 채 썬 상추를 담습니다.\n'
        '5. 완성된 강된장과 참기름 1스푼을 올려 쓱쓱 비벼 드세요.',
  ),
  MenuData(
    id: 'home_lunch_shrimp_garlic_fried_rice',
    groupId: 'grp_shrimp_fried_rice',
    name: '마늘 새우 볶음밥',
    imagePath: 'assets/images/menus/home_lunch_shrimp_garlic_fried_rice.jpg',
    category: '집밥',
    time: '점심',
    cookingTime: '12분',
    difficulty: '쉬움',
    mainIngredients: const ['밥', '칵테일 새우', '마늘', '당근', '대파'],
    seasonings: const ['굴소스', '진간장', '식용유', '후추'],
    allergyStatusMap: buildAllergyMap(
      included: {'새우', '조개류', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 밥 1공기, 칵테일 새우 8마리, 마늘 5톨, 당근 1/5개, 대파 1/2대\n'
        '소스: 굴소스 1스푼, 진간장 0.5스푼, 식용유 2스푼, 후추 약간\n\n'
        '1. 마늘은 편 썰고, 당근과 대파는 잘게 다져 준비합니다.\n'
        '2. 팬에 식용유를 두르고 편 마늘을 볶아 향을 냅니다.\n'
        '3. 새우와 당근을 넣어 새우가 붉게 익을 때까지 볶습니다.\n'
        '4. 밥을 넣고 굴소스, 진간장을 둘러 센 불에서 고슬고슬하게 볶아줍니다.\n'
        '5. 대파와 후추를 넣고 30초간 더 볶아 마무리합니다.',
  ),

  // ===========================================================================
  // 2. 저녁 집밥 (8종: 기존 5종 + 신규 3종)
  // ===========================================================================
  MenuData(
    id: 'home_dinner_chadol_doenjang',
    groupId: 'grp_doenjang_stew',
    name: '차돌된장찌개',
    imagePath: 'assets/images/menus/home_dinner_chadol_doenjang.jpg',
    category: '집밥',
    time: '저녁',
    cookingTime: '25분',
    difficulty: '보통',
    mainIngredients: const [
      '차돌박이',
      '두부',
      '애호박',
      '양파',
      '청양고추',
      '홍고추',
      '대파',
      '팽이버섯',
    ],
    seasonings: const ['된장', '고추장', '다진 마늘', '고춧가루', '쌀뜨물'],
    allergyStatusMap: buildAllergyMap(
      included: {'소고기', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 차돌박이 150g, 찌개용 두부 1/2모, 애호박 1/3개, 양파 1/2개, 청양고추 2개, 홍고추 1개, 대파 1/2대, 팽이버섯 1/2봉지, 쌀뜨물 400ml\n'
        '소스: 시판 된장 2스푼, 고추장 0.5스푼, 다진 마늘 1스푼, 고춧가루 0.5스푼\n\n'
        '1. 냄비에 차돌박이를 넣고 중불에서 고기 기름이 충분히 나올 때까지 볶습니다.\n'
        '2. 쌀뜨물을 붓고 된장과 고추장을 체에 밭쳐 부드럽게 풀어줍니다.\n'
        '3. 국물이 끓어오르면 깍둑 썰기한 애호박, 양파, 다진 마늘, 고춧가루를 넣고 푹 끓입니다.\n'
        '4. 채소가 투명해지면 두부와 팽이버섯을 넣고 3분간 더 끓여줍니다.\n'
        '5. 마지막으로 썰어둔 청양고추, 홍고추, 대파를 넣고 한소끔 끓여 마무리합니다.',
  ),
  MenuData(
    id: 'home_dinner_pork_kimchi_stew',
    groupId: 'grp_kimchi_stew',
    name: '목살 김치찌개',
    imagePath: 'assets/images/menus/home_dinner_pork_kimchi_stew.jpg',
    category: '집밥',
    time: '저녁',
    cookingTime: '30분',
    difficulty: '보통',
    mainIngredients: const ['돼지 목살', '신김치', '두부', '대파', '양파', '청양고추'],
    seasonings: const ['국간장', '고춧가루', '다진 마늘', '새우젓', '후추', '식용유', '쌀뜨물'],
    allergyStatusMap: buildAllergyMap(included: {'돼지고기', '대두', '새우'}),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 돼지 목살 200g, 잘 익은 신김치 2종이컵, 찌개용 두부 1/2모, 대파 1대, 양파 1/2개, 청양고추 1개, 쌀뜨물 500ml, 식용유 1스푼\n'
        '소스: 국간장 1스푼, 고춧가루 1스푼, 다진 마늘 1스푼, 새우젓 0.5스푼, 후추 약간\n\n'
        '1. 냄비에 식용유를 두르고 목살을 넣어 후추를 살짝 뿌린 뒤 겉면이 노릇해지게 볶습니다.\n'
        '2. 썰어둔 양파와 신김치를 넣고 김치가 숨이 죽을 때까지 달달 볶아줍니다.\n'
        '3. 쌀뜨물을 붓고 국간장, 고춧가루, 다진 마늘을 넣어줍니다.\n'
        '4. 중약불에서 15분 이상 푹 끓여 고기와 김치의 깊은 맛을 우려냅니다.\n'
        '5. 새우젓으로 부족한 간을 맞추고, 두부, 대파, 청양고추를 얹어 5분 더 끓입니다.',
  ),
  MenuData(
    id: 'home_dinner_jeyuk',
    groupId: 'grp_jeyuk',
    name: '제육볶음',
    imagePath: 'assets/images/menus/home_dinner_jeyuk.jpg',
    category: '집밥',
    time: '저녁',
    cookingTime: '20분',
    difficulty: '보통',
    mainIngredients: const ['돼지 앞다리살', '양파', '대파', '당근', '청양고추'],
    seasonings: const ['고추장', '고춧가루', '진간장', '설탕', '다진 마늘', '참기름', '식용유'],
    allergyStatusMap: buildAllergyMap(
      included: {'돼지고기', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 돼지 앞다리살 250g, 양파 1/2개, 대파 1대, 당근 1/4개, 청양고추 1개, 식용유 1스푼\n'
        '소스: 고추장 1.5스푼, 고춧가루 1.5스푼, 진간장 2스푼, 설탕 1스푼, 다진 마늘 1스푼, 참기름 1스푼\n\n'
        '1. 볼에 고추장, 고춧가루, 진간장, 설탕, 다진 마늘을 섞어 양념장을 만듭니다.\n'
        '2. 돼지 앞다리살에 양념장을 넣고 조물조물 버무려 5분간 재워둡니다.\n'
        '3. 달궈진 팬에 식용유를 두르고 양념한 고기를 센 불에서 먼저 볶아줍니다.\n'
        '4. 고기가 반쯤 익으면 썰어둔 양파, 당근, 대파, 청양고추를 넣고 빠르게 볶습니다.\n'
        '5. 불을 끄기 직전 참기름 1스푼을 둘러 윤기와 고소함을 더해 마무리합니다.',
  ),
  MenuData(
    id: 'home_dinner_beef_miyeokguk',
    groupId: 'grp_miyeokguk',
    name: '소고기 미역국',
    imagePath: 'assets/images/menus/home_dinner_beef_miyeokguk.jpg',
    category: '집밥',
    time: '저녁',
    cookingTime: '30분',
    difficulty: '보통',
    mainIngredients: const ['소고기', '건미역', '물'],
    seasonings: const ['국간장', '다진 마늘', '액젓', '소금', '참기름'],
    allergyStatusMap: buildAllergyMap(included: {'소고기', '대두'}),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 국거리용 소고기 150g, 건미역 20g, 물 1000ml, 참기름 1.5스푼\n'
        '소스: 국간장 2스푼, 다진 마늘 1스푼, 액젓 0.5스푼, 소금 약간\n\n'
        '1. 건미역을 찬물에 15분간 불린 뒤 물기를 꼭 짜고 먹기 좋은 크기로 자릅니다.\n'
        '2. 냄비에 참기름을 두르고 소고기를 넣어 겉면이 익을 때까지 중불로 볶습니다.\n'
        '3. 불린 미역과 국간장 1스푼을 넣고 미역이 부드러워질 때까지 2분간 함께 볶습니다.\n'
        '4. 물 1000ml와 다진 마늘을 붓고 센 불에서 끓이다가 중약불로 15분간 푹 끓입니다.\n'
        '5. 남은 국간장과 액젓, 소금으로 입맛에 맞게 간을 맞춰 완성합니다.',
  ),
  MenuData(
    id: 'home_dinner_potato_gochujang_stew',
    groupId: 'grp_gochujang_stew',
    name: '감자 고추장찌개',
    imagePath: 'assets/images/menus/home_dinner_potato_gochujang_stew.jpg',
    category: '집밥',
    time: '저녁',
    cookingTime: '25분',
    difficulty: '보통',
    mainIngredients: const ['감자', '돼지 앞다리살', '애호박', '양파', '두부', '대파'],
    seasonings: const ['고추장', '고춧가루', '국간장', '다진 마늘', '설탕', '물'],
    allergyStatusMap: buildAllergyMap(
      included: {'돼지고기', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 감자 2개, 돼지고기 앞다리살 150g, 애호박 1/3개, 양파 1/2개, 두부 1/2모, 대파 1/2대, 물 500ml\n'
        '소스: 고추장 2스푼, 고춧가루 1스푼, 국간장 1스푼, 다진 마늘 1스푼, 설탕 0.5스푼\n\n'
        '1. 감자, 애호박, 양파, 두부는 한입 크기로 깍둑 썰어 준비합니다.\n'
        '2. 냄비에 돼지고기와 고추장 2스푼을 먼저 넣고 중불에서 고루 볶아 감칠맛을 냅니다.\n'
        '3. 물 500ml와 감자를 넣고 감자가 반쯤 익을 때까지 10분간 끓입니다.\n'
        '4. 애호박, 양파, 고춧가루, 국간장, 다진 마늘, 설탕을 넣고 걸쭉해지게 끓입니다.\n'
        '5. 마지막으로 두부와 대파를 올려 3분간 더 끓여 뜨끈하게 마무리합니다.',
  ),
  MenuData(
    id: 'home_dinner_eggplant_rice_bowl',
    groupId: 'grp_eggplant_bowl',
    name: '어향 가지 덮밥',
    category: '집밥',
    time: '저녁',
    cookingTime: '18분',
    difficulty: '보통',
    mainIngredients: const ['가지', '밥', '다진 돼지고기', '파프리카', '대파'],
    seasonings: const ['두반장', '진간장', '굴소스', '설탕', '다진 마늘', '전분물'],
    allergyStatusMap: buildAllergyMap(
      included: {'돼지고기', '대두', '조개류'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 가지 2개, 밥 1공기, 다진 돼지고기 100g, 파프리카 1/2개, 대파 1/2대\n'
        '소스: 두반장 1스푼, 진간장 1스푼, 굴소스 0.5스푼, 설탕 1스푼, 다진 마늘 1스푼, 전분물 2스푼\n\n'
        '1. 가지는 먹기 좋은 크기로 썰어 팬에 노릇하게 먼저 구워 덜어둡니다.\n'
        '2. 팬에 대파와 다진 마늘, 다진 돼지고기를 넣고 볶습니다.\n'
        '3. 두반장, 진간장, 굴소스, 설탕과 물 반 컵을 넣고 한소끔 끓입니다.\n'
        '4. 구운 가지와 파프리카를 넣고 전분물을 둘러 윤기 나게 농도를 맞춥니다.\n'
        '5. 따뜻한 밥 위에 듬뿍 올려 덮밥으로 완성합니다.',
  ),
  MenuData(
    id: 'home_dinner_chicken_teriyaki_bowl',
    groupId: 'grp_chicken_teriyaki',
    name: '데리야끼 닭다리살 덮밥',
    imagePath: 'assets/images/menus/home_dinner_chicken_teriyaki_bowl.jpg',
    category: '집밥',
    time: '저녁',
    cookingTime: '20분',
    difficulty: '쉬움',
    mainIngredients: const ['닭다리살', '밥', '양파', '쪽파'],
    seasonings: const ['진간장', '맛술', '올리고당', '다진 마늘', '후추'],
    allergyStatusMap: buildAllergyMap(included: {'닭고기', '대두'}),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 닭다리살 200g, 밥 1공기, 양파 1/2개, 쪽파 약간\n'
        '소스: 진간장 2스푼, 맛술 2스푼, 올리고당 1.5스푼, 다진 마늘 0.5스푼, 후추 약간\n\n'
        '1. 닭다리살은 한입 크기로 썰어 후추로 밑간합니다.\n'
        '2. 팬에 닭다리살 껍질 쪽부터 노릇하게 굽다가 채 썬 양파를 넣고 함께 볶습니다.\n'
        '3. 진간장, 맛술, 올리고당, 다진 마늘을 넣고 약불에서 윤기 나게 졸입니다.\n'
        '4. 그릇에 따뜻한 밥을 담고 조린 닭다리살과 양념을 올립니다.\n'
        '5. 송송 썬 쪽파를 뿌려 마무리합니다.',
  ),
  MenuData(
    id: 'home_dinner_tofu_mushroom_hotpot',
    groupId: 'grp_tofu_hotpot',
    name: '두부 버섯 맑은 전골',
    category: '집밥',
    time: '저녁',
    cookingTime: '20분',
    difficulty: '쉬움',
    mainIngredients: const ['두부', '표고버섯', '팽이버섯', '배추', '대파', '당근'],
    seasonings: const ['국간장', '소금', '다진 마늘', '참기름'],
    allergyStatusMap: buildAllergyMap(included: {'대두'}),
    infoTitle: '💡 재료 및 상세 조리법',
    infoContent:
        '재료: 두부 1모, 표고버섯 2개, 팽이버섯 1봉지, 배추 3장, 대파 1/2대, 당근 약간\n'
        '소스: 국간장 1.5스푼, 소금 0.5스푼, 다진 마늘 0.5스푼, 참기름 약간\n\n'
        '1. 배추와 두부, 표고버섯, 당근을 먹기 좋은 크기로 썰어 냄비에 둘러 담습니다.\n'
        '2. 물 600ml와 국간장, 다진 마늘을 넣고 중불에서 끓입니다.\n'
        '3. 채소가 숨이 죽으면 팽이버섯과 대파를 올리고 3분간 더 끓입니다.\n'
        '4. 부족한 간은 소금으로 맞춥니다.\n'
        '5. 불을 끄고 참기름 몇 방울을 떨어뜨려 담백하게 즐깁니다.',
  ),

  // ===========================================================================
  // 3. 점심 배달 (8종: 기존 5종 + 신규 3종)
  // ===========================================================================
  MenuData(
    id: 'delivery_lunch_jjajang_tangsuyuk',
    groupId: 'grp_chinese_noodle',
    name: '짜장면 + 탕수육',
    category: '배달',
    time: '점심',
    mainPrice: 13000,
    minOrderPrice: 15000,
    mainIngredients: const ['중화면', '돼지고기', '양파', '춘장'],
    seasonings: const ['춘장', '전분', '간장', '식초', '설탕'],
    allergyStatusMap: buildAllergyMap(
      included: {'밀', '돼지고기', '대두'},
      unconfirmed: {'달걀', '새우', '조개류'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 짜장면의 묵직함을 씻어줄 얼큰한 짬뽕 국물 추가\n'
        '• 간장+고춧가루 특제 소스에 찍어 먹는 바삭한 군만두\n'
        '• 아삭아삭한 단무지와 알싸한 생양파 듬뿍 세팅\n'
        '• 남은 짜장 소스에 비벼 먹는 든든한 공기밥 추가',
    sideItems: [
      DeliverySideItem(
        name: '얼큰한 짬뽕 국물',
        description: '짜장면의 묵직함을 씻어줄 얼큰한 국물',
        price: 2000,
        ingredients: const ['홍합', '오징어', '양파'],
        allergyStatusMap: buildAllergyMap(
          included: {'조개류', '대두'},
          unconfirmed: {'새우', '돼지고기', '밀'},
        ),
      ),
      DeliverySideItem(
        name: '바삭한 군만두 (5개)',
        description: '간장+고춧가루 특제 소스에 찍어 먹는 군만두',
        price: 4000,
        ingredients: const ['만두피', '돼지고기', '양파'],
        allergyStatusMap: buildAllergyMap(included: {'밀', '돼지고기', '대두'}),
      ),
      DeliverySideItem(
        name: '단무지·생양파 추가',
        description: '아삭아삭한 단무지와 알싸한 생양파 듬뿍',
        price: 1000,
        ingredients: const ['무', '양파'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '공기밥 추가',
        description: '남은 짜장 소스에 쓱쓱 비벼 먹는 든든한 공기밥',
        price: 2000,
        ingredients: const ['쌀밥'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_lunch_tonkatsu',
    groupId: 'grp_tonkatsu',
    name: '수제 돈카츠 정식',
    category: '배달',
    time: '점심',
    mainPrice: 12000,
    minOrderPrice: 15000,
    mainIngredients: const ['돼지 등심', '빵가루', '양배추', '밥'],
    seasonings: const ['돈카츠 소스', '와사비'],
    allergyStatusMap: buildAllergyMap(
      included: {'돼지고기', '밀', '달걀', '대두'},
      unconfirmed: {'우유'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 든든하고 따끈한 국물의 미니 우동 추가\n'
        '• 입가심을 도와줄 얇게 채 썬 양배추 샐러드 듬뿍\n'
        '• 돈카츠의 기름기를 싹 잡아줄 생와사비나 불닭 소스 곁들이기',
    sideItems: [
      DeliverySideItem(
        name: '미니 우동',
        description: '든든하고 따끈한 국물의 미니 우동 추가',
        price: 3000,
        ingredients: const ['우동면', '대파', '어묵'],
        allergyStatusMap: buildAllergyMap(
          included: {'밀', '대두'},
          unconfirmed: {'조개류'},
        ),
      ),
      DeliverySideItem(
        name: '양배추 샐러드 추가',
        description: '입가심을 도와줄 얇게 채 썬 양배추 샐러드 듬뿍',
        price: 2000,
        ingredients: const ['양배추', '오리엔탈 드레싱'],
        allergyStatusMap: buildAllergyMap(
          included: {'대두'},
          unconfirmed: {'땅콩'},
        ),
      ),
      DeliverySideItem(
        name: '생와사비·불닭 소스 세트',
        description: '돈카츠의 기름기를 싹 잡아줄 특제 소스',
        price: 1500,
        ingredients: const ['생와사비', '매운 소스'],
        allergyStatusMap: buildAllergyMap(
          included: {'대두'},
          unconfirmed: {'밀', '닭고기'},
        ),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_lunch_jeyuk_bento',
    groupId: 'grp_jeyuk',
    name: '직화 제육 도시락',
    category: '배달',
    time: '점심',
    mainPrice: 11500,
    minOrderPrice: 15000,
    mainIngredients: const ['돼지고기', '밥', '양파', '대파'],
    seasonings: const ['고추장', '간장', '마늘'],
    allergyStatusMap: buildAllergyMap(
      included: {'돼지고기', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 매콤한 불향을 부드럽게 감싸줄 구수한 미니 된장국\n'
        '• 반숙 노른자를 톡 터뜨려 비벼 먹는 계란후라이 추가\n'
        '• 바삭하게 구워 한 끼 만족도를 높여주는 미니 김치전',
    sideItems: [
      DeliverySideItem(
        name: '미니 된장국',
        description: '매콤한 불향을 부드럽게 감싸줄 구수한 된장국',
        price: 2000,
        ingredients: const ['된장', '두부', '대파'],
        allergyStatusMap: buildAllergyMap(included: {'대두'}),
      ),
      DeliverySideItem(
        name: '계란후라이 추가 (2개)',
        description: '반숙 노른자를 톡 터뜨려 비벼 먹는 계란후라이',
        price: 1500,
        ingredients: const ['달걀'],
        allergyStatusMap: buildAllergyMap(included: {'달걀'}),
      ),
      DeliverySideItem(
        name: '미니 김치전',
        description: '바삭하게 구워 한 끼 만족도를 높여주는 김치전',
        price: 3500,
        ingredients: const ['김치', '밀가루', '대파'],
        allergyStatusMap: buildAllergyMap(included: {'밀'}, unconfirmed: {'새우'}),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_lunch_kimbap_rabokki',
    groupId: 'grp_bunsik_combo',
    name: '프리미엄 김밥 + 라볶이 세트',
    category: '배달',
    time: '점심',
    mainPrice: 11000,
    minOrderPrice: 15000,
    mainIngredients: const ['김밥', '라면사리', '떡', '어묵', '달걀', '당근', '오이'],
    seasonings: const ['고추장', '고춧가루', '간장'],
    allergyStatusMap: buildAllergyMap(
      included: {'밀', '달걀', '대두'},
      unconfirmed: {'돼지고기', '우유'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 라볶이 국물에 푹 찍어 먹는 바삭한 김말이 튀김\n'
        '• 분식 세트의 완성도를 채워줄 쫄깃한 찰순대 (소)\n'
        '• 입안을 따뜻하게 풀어줄 진한 오뎅 국물 추가',
    sideItems: [
      DeliverySideItem(
        name: '바삭한 김말이 튀김 (4개)',
        description: '라볶이 국물에 푹 찍어 먹는 바삭한 김말이',
        price: 3000,
        ingredients: const ['김', '당면', '튀김옷'],
        allergyStatusMap: buildAllergyMap(included: {'밀', '대두'}),
      ),
      DeliverySideItem(
        name: '찰순대 (소)',
        description: '분식 세트의 완성도를 채워줄 쫄깃한 찰순대',
        price: 4000,
        ingredients: const ['순대', '당면'],
        allergyStatusMap: buildAllergyMap(
          included: {'돼지고기', '대두'},
          unconfirmed: {'밀'},
        ),
      ),
      DeliverySideItem(
        name: '오뎅 국물 추가',
        description: '입안을 따뜻하게 풀어줄 진한 어묵 국물',
        price: 1500,
        ingredients: const ['어묵', '대파'],
        allergyStatusMap: buildAllergyMap(
          included: {'밀', '대두'},
          unconfirmed: {'조개류'},
        ),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_lunch_salmon_poke',
    groupId: 'grp_poke_bowl',
    name: '연어 포케 볼',
    category: '배달',
    time: '점심',
    mainPrice: 13500,
    minOrderPrice: 15000,
    mainIngredients: const ['연어', '현미밥', '양파', '오이', '날치알'],
    seasonings: const ['간장 드레싱', '스리라차 마요'],
    allergyStatusMap: buildAllergyMap(
      included: {'대두', '달걀'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 신선한 연어와 찰떡궁합인 부드러운 아보카도 토핑 추가\n'
        '• 차가운 포케와 균형을 맞춰줄 따뜻한 미소된장국\n'
        '• 깔끔하게 입가심하기 좋은 제로 콜라',
    sideItems: [
      DeliverySideItem(
        name: '아보카도 토핑 추가',
        description: '신선한 연어와 찰떡궁합인 부드러운 아보카도',
        price: 2500,
        ingredients: const ['아보카도'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '미소된장국',
        description: '포케와 균형을 맞춰줄 따뜻한 미소된장국',
        price: 1500,
        ingredients: const ['미소된장', '두부', '미역'],
        allergyStatusMap: buildAllergyMap(included: {'대두'}),
      ),
      DeliverySideItem(
        name: '제로 콜라 (355ml)',
        description: '깔끔하게 입가심하기 좋은 시원한 제로 콜라',
        price: 2000,
        ingredients: const ['탄산음료'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_lunch_chicken_burrito_bowl',
    groupId: 'grp_mexican_bowl',
    name: '그릴 치킨 부리또 볼',
    category: '배달',
    time: '점심',
    mainPrice: 12000,
    minOrderPrice: 15000,
    mainIngredients: const ['닭가슴살', '밥', '강낭콩', '옥수수', '토마토', '양상추'],
    seasonings: const ['살사 소스', '사워크림', '라임즙'],
    allergyStatusMap: buildAllergyMap(
      included: {'닭고기', '우유'},
      unconfirmed: {'대두'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 바삭하게 곁들여 먹는 나초칩 & 과카몰리\n'
        '• 톡 쏘는 매콤함을 더해줄 할라피뇨 추가\n'
        '• 상큼하게 마무리하는 탄산수',
    sideItems: [
      DeliverySideItem(
        name: '나초칩 & 과카몰리',
        description: '바삭하게 곁들여 먹는 옥수수 나초칩과 아보카도 딥',
        price: 3000,
        ingredients: const ['옥수수칩', '아보카도', '토마토'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '할라피뇨·살사 추가',
        description: '톡 쏘는 매콤함을 더해줄 할라피뇨와 살사',
        price: 1000,
        ingredients: const ['할라피뇨', '토마토'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '라임 탄산수 (355ml)',
        description: '상큼하게 입가심하기 좋은 시원한 탄산수',
        price: 2000,
        ingredients: const ['탄산수'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_lunch_vietnam_pho',
    groupId: 'grp_pho',
    name: '소고기 쌀국수',
    category: '배달',
    time: '점심',
    mainPrice: 11500,
    minOrderPrice: 15000,
    mainIngredients: const ['쌀국수면', '소고기 양지', '숙주', '양파', '고수'],
    seasonings: const ['해선장', '스리라차', '피쉬소스'],
    allergyStatusMap: buildAllergyMap(
      included: {'소고기', '대두'},
      unconfirmed: {'땅콩', '조개류'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 바삭하고 고소한 베트남식 튀김만두 짜조 (3개)\n'
        '• 담백한 국물과 어울리는 새우 춘권\n'
        '• 든든함을 채워줄 미니 볶음밥',
    sideItems: [
      DeliverySideItem(
        name: '짜조 (3개)',
        description: '바삭하고 고소한 베트남식 튀김만두',
        price: 3500,
        ingredients: const ['라이스페이퍼', '돼지고기', '당근'],
        allergyStatusMap: buildAllergyMap(
          included: {'돼지고기', '대두'},
          unconfirmed: {'새우'},
        ),
      ),
      DeliverySideItem(
        name: '새우 춘권 (2개)',
        description: '바삭하게 튀겨낸 담백한 새우 춘권',
        price: 4000,
        ingredients: const ['춘권피', '새우'],
        allergyStatusMap: buildAllergyMap(included: {'새우', '밀'}),
      ),
      DeliverySideItem(
        name: '생수 / 탄산음료',
        description: '식사와 함께 곁들이기 좋은 시원한 음료',
        price: 1500,
        ingredients: const ['음료'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_lunch_tuna_salad_sandwich',
    groupId: 'grp_sandwich',
    name: '에그마요 크루아상 샌드위치 세트',
    category: '배달',
    time: '점심',
    mainPrice: 11000,
    minOrderPrice: 15000,
    mainIngredients: const ['크루아상', '달걀', '양상추', '토마토'],
    seasonings: const ['마요네즈', '홀그레인 머스타드'],
    allergyStatusMap: buildAllergyMap(
      included: {'밀', '우유', '달걀'},
      unconfirmed: {'땅콩', '대두'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 부드럽고 따뜻한 오늘의 양송이 스프\n'
        '• 상큼하게 곁들일 미니 과일 컵\n'
        '• 깔끔한 아이스 아메리카노',
    sideItems: [
      DeliverySideItem(
        name: '양송이 스프',
        description: '부드럽고 따뜻한 오늘의 양송이 스프',
        price: 4000,
        ingredients: const ['양송이버섯', '우유', '버터'],
        allergyStatusMap: buildAllergyMap(included: {'우유', '밀'}),
      ),
      DeliverySideItem(
        name: '미니 과일 컵',
        description: '상큼하게 곁들일 제철 과일 컵',
        price: 3500,
        ingredients: const ['사과', '방울토마토', '포도'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '아이스 아메리카노',
        description: '샌드위치와 잘 어울리는 깔끔한 아메리카노',
        price: 2500,
        ingredients: const ['원두', '물'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),

  // ===========================================================================
  // 4. 저녁 배달 (8종: 기존 5종 + 신규 3종)
  // ===========================================================================
  MenuData(
    id: 'delivery_dinner_spicy_chicken_feet',
    groupId: 'grp_chicken_feet',
    name: '매운 닭발',
    category: '배달',
    time: '저녁',
    mainPrice: 14000,
    minOrderPrice: 15000,
    mainIngredients: const ['닭발', '대파', '양배추'],
    seasonings: const ['고추장', '고춧가루', '마늘', '간장'],
    allergyStatusMap: buildAllergyMap(
      included: {'닭고기', '대두'},
      unconfirmed: {'밀'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 매운맛을 싹 잡아줄 톡톡 튀는 날치알 주먹밥\n'
        '• 입안을 달래주는 부드러운 푸딩 계란찜\n'
        '• 매콤한 닭발을 푹 찍어 먹을 고소한 마요네즈 듬뿍',
    sideItems: [
      DeliverySideItem(
        name: '날치알 주먹밥',
        description: '매운맛을 싹 잡아줄 톡톡 튀는 날치알 주먹밥',
        price: 4000,
        ingredients: const ['밥', '날치알', '김가루', '마요네즈'],
        allergyStatusMap: buildAllergyMap(
          included: {'달걀', '대두'},
          unconfirmed: {'새우'},
        ),
      ),
      DeliverySideItem(
        name: '푸딩 계란찜',
        description: '입안을 달래주는 부드러운 푸딩 계란찜',
        price: 4000,
        ingredients: const ['달걀', '대파'],
        allergyStatusMap: buildAllergyMap(included: {'달걀'}),
      ),
      DeliverySideItem(
        name: '고소한 마요네즈 딥',
        description: '매콤한 닭발을 푹 찍어 먹을 마요네즈 듬뿍',
        price: 1000,
        ingredients: const ['마요네즈'],
        allergyStatusMap: buildAllergyMap(included: {'달걀', '대두'}),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_dinner_tteokbokki',
    groupId: 'grp_tteokbokki',
    name: '국물 떡볶이와 튀김',
    category: '배달',
    time: '저녁',
    mainPrice: 11000,
    minOrderPrice: 15000,
    mainIngredients: const ['밀떡', '어묵', '양배추', '대파', '오징어 튀김'],
    seasonings: const ['고추장', '고춧가루', '설탕'],
    allergyStatusMap: buildAllergyMap(
      included: {'밀', '대두'},
      unconfirmed: {'조개류', '달걀'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 국물에 푹 찍어 먹을 바삭한 모둠 튀김 (김말이, 오징어 등)\n'
        '• 혀끝의 매운맛을 달달하게 달래줄 쿨피스\n'
        '• 남은 국물에 싹싹 비벼 먹는 든든한 참치마요 컵밥',
    sideItems: [
      DeliverySideItem(
        name: '바삭한 모둠 튀김',
        description: '국물에 푹 찍어 먹을 김말이·오징어 모둠 튀김',
        price: 4000,
        ingredients: const ['김말이', '오징어', '고구마'],
        allergyStatusMap: buildAllergyMap(
          included: {'밀', '대두'},
          unconfirmed: {'달걀'},
        ),
      ),
      DeliverySideItem(
        name: '쿨피스 (930ml)',
        description: '혀끝의 매운맛을 달달하게 달래줄 쿨피스',
        price: 2000,
        ingredients: const ['유산균 음료'],
        allergyStatusMap: buildAllergyMap(included: {'우유'}),
      ),
      DeliverySideItem(
        name: '참치마요 컵밥',
        description: '남은 국물에 싹싹 비벼 먹는 든든한 참치마요 컵밥',
        price: 4500,
        ingredients: const ['밥', '참치', '마요네즈', '김가루'],
        allergyStatusMap: buildAllergyMap(included: {'달걀', '대두'}),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_dinner_malatang',
    groupId: 'grp_malatang',
    name: '1인 마라탕',
    category: '배달',
    time: '저녁',
    mainPrice: 12000,
    minOrderPrice: 15000,
    mainIngredients: const ['청경채', '목이버섯', '팽이버섯', '두부피', '소고기', '옥수수면'],
    seasonings: const ['마라 소스', '땅콩 소스', '마늘'],
    allergyStatusMap: buildAllergyMap(
      included: {'땅콩', '대두', '소고기'},
      unconfirmed: {'밀', '새우', '조개류'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 얼얼한 마라 국물과 최고의 밸런스를 이루는 새콤달콤 미니 꿔바로우\n'
        '• 쫀득한 식감을 한층 살려줄 분모자·중국당면 추가\n'
        '• 마라 국물과 번갈아 먹기 좋은 고슬고슬 계란볶음밥',
    sideItems: [
      DeliverySideItem(
        name: '미니 꿔바로우',
        description: '얼얼한 국물과 완벽한 조화의 새콤달콤 꿔바로우',
        price: 5000,
        ingredients: const ['돼지고기', '감자전분'],
        allergyStatusMap: buildAllergyMap(included: {'돼지고기'}),
      ),
      DeliverySideItem(
        name: '분모자·중국당면 추가',
        description: '쫀득한 식감을 한층 살려줄 인기 사리 추가',
        price: 2500,
        ingredients: const ['분모자', '중국당면'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '계란볶음밥 (소)',
        description: '마라 국물과 번갈아 먹기 좋은 고슬고슬 볶음밥',
        price: 3500,
        ingredients: const ['밥', '달걀', '대파'],
        allergyStatusMap: buildAllergyMap(included: {'달걀', '대두'}),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_dinner_bossam',
    groupId: 'grp_bossam',
    name: '1인 보쌈 정식',
    category: '배달',
    time: '저녁',
    mainPrice: 13500,
    minOrderPrice: 15000,
    mainIngredients: const ['돼지 수육', '보쌈김치', '상추', '마늘'],
    seasonings: const ['새우젓', '쌈장'],
    allergyStatusMap: buildAllergyMap(included: {'돼지고기', '새우', '대두'}),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 부드러운 수육을 싸 먹으면 꿀맛인 새콤달콤 미니 비빔 막국수\n'
        '• 아삭한 식감으로 느끼함을 잡아줄 보쌈김치·무말랭이 추가\n'
        '• 든든한 저녁 식사로 마무리해 줄 구수한 된장찌개',
    sideItems: [
      DeliverySideItem(
        name: '미니 비빔 막국수',
        description: '부드러운 수육을 싸 먹으면 꿀맛인 비빔 막국수',
        price: 4500,
        ingredients: const ['메밀면', '오이', '양념장'],
        allergyStatusMap: buildAllergyMap(
          included: {'대두'},
          unconfirmed: {'밀', '달걀'},
        ),
      ),
      DeliverySideItem(
        name: '보쌈김치·무말랭이 추가',
        description: '아삭한 식감으로 느끼함을 잡아줄 김치·무말랭이',
        price: 2500,
        ingredients: const ['배추김치', '무말랭이'],
        allergyStatusMap: buildAllergyMap(included: {'새우'}),
      ),
      DeliverySideItem(
        name: '구수한 된장찌개',
        description: '든든한 저녁 식사로 마무리해 줄 된장찌개',
        price: 3000,
        ingredients: const ['된장', '두부', '호박'],
        allergyStatusMap: buildAllergyMap(included: {'대두'}),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_dinner_yangnyeom_chicken',
    groupId: 'grp_chicken',
    name: '순살 양념치킨 1인 세트',
    category: '배달',
    time: '저녁',
    mainPrice: 13000,
    minOrderPrice: 15000,
    mainIngredients: const ['닭다리살', '튀김옷', '땅콩 토핑'],
    seasonings: const ['양념치킨 소스', '마늘', '물엿'],
    allergyStatusMap: buildAllergyMap(
      included: {'닭고기', '밀', '대두', '땅콩'},
      unconfirmed: {'달걀', '우유'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 겉바속촉 쭉 늘어나는 고소한 모짜렐라 치즈볼 (4개)\n'
        '• 양념 소스에 찍어 먹기 좋은 바삭한 케이준 감자튀김\n'
        '• 치킨의 완성도를 높여줄 시원한 콜라 (500ml)',
    sideItems: [
      DeliverySideItem(
        name: '모짜렐라 치즈볼 (4개)',
        description: '겉바속촉 쭉 늘어나는 고소한 모짜렐라 치즈볼',
        price: 4000,
        ingredients: const ['모짜렐라 치즈', '찹쌀반죽'],
        allergyStatusMap: buildAllergyMap(included: {'우유', '밀'}),
      ),
      DeliverySideItem(
        name: '케이준 감자튀김',
        description: '양념 소스에 찍어 먹기 좋은 바삭한 감자튀김',
        price: 3500,
        ingredients: const ['감자'],
        allergyStatusMap: buildAllergyMap(unconfirmed: {'밀', '대두'}),
      ),
      DeliverySideItem(
        name: '콜라 (500ml)',
        description: '치킨의 완성도를 높여줄 시원한 탄산음료',
        price: 2000,
        ingredients: const ['탄산음료'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_dinner_rose_pasta',
    groupId: 'grp_pasta',
    name: '쉬림프 로제 파스타',
    category: '배달',
    time: '저녁',
    mainPrice: 13500,
    minOrderPrice: 15000,
    mainIngredients: const ['파스타면', '새우', '토마토', '양파', '마늘'],
    seasonings: const ['생크림', '토마토소스', '올리브유'],
    allergyStatusMap: buildAllergyMap(
      included: {'밀', '새우', '우유'},
      unconfirmed: {'조개류'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 로제 소스를 싹 찍어 먹기 좋은 바삭한 갈릭 브레드\n'
        '• 느끼함을 잡아줄 상큼한 피클 & 할라피뇨 추가\n'
        '• 파스타와 어울리는 시원한 사이다',
    sideItems: [
      DeliverySideItem(
        name: '갈릭 브레드 (2조각)',
        description: '로제 소스를 찍어 먹기 좋은 바삭한 마늘빵',
        price: 2500,
        ingredients: const ['바게트', '버터', '마늘'],
        allergyStatusMap: buildAllergyMap(included: {'밀', '우유'}),
      ),
      DeliverySideItem(
        name: '수제 피클·할라피뇨 추가',
        description: '느끼함을 잡아줄 아삭하고 상큼한 피클',
        price: 1500,
        ingredients: const ['오이 피클', '할라피뇨'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '사이다 (355ml)',
        description: '파스타와 깔끔하게 어울리는 시원한 사이다',
        price: 2000,
        ingredients: const ['탄산음료'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_dinner_gopchang_stew',
    groupId: 'grp_jjigae_delivery',
    name: '김치찌개 + 계란말이 1인 세트',
    category: '배달',
    time: '저녁',
    mainPrice: 13000,
    minOrderPrice: 15000,
    mainIngredients: const ['돼지고기', '신김치', '두부', '대파', '달걀'],
    seasonings: const ['고춧가루', '국간장', '마늘'],
    allergyStatusMap: buildAllergyMap(
      included: {'돼지고기', '대두', '달걀'},
      unconfirmed: {'새우'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 찌개 국물에 쓱쓱 비벼 먹기 좋은 고소한 김가루 밥\n'
        '• 칼칼한 국물에 찰떡인 라면 사리 추가\n'
        '• 바삭하게 구워진 스팸 구이 (3조각)',
    sideItems: [
      DeliverySideItem(
        name: '고소한 김가루 공기밥',
        description: '찌개 국물에 쓱쓱 비벼 먹기 좋은 공기밥',
        price: 2000,
        ingredients: const ['밥', '김가루'],
        allergyStatusMap: buildAllergyMap(),
      ),
      DeliverySideItem(
        name: '라면 사리',
        description: '칼칼한 국물에 찰떡인 쫄깃한 라면 사리',
        price: 2000,
        ingredients: const ['라면사리'],
        allergyStatusMap: buildAllergyMap(included: {'밀'}),
      ),
      DeliverySideItem(
        name: '스팸 구이 (3조각)',
        description: '김치찌개와 최고의 궁합을 자랑하는 스팸 구이',
        price: 3000,
        ingredients: const ['스팸'],
        allergyStatusMap: buildAllergyMap(included: {'돼지고기', '대두'}),
      ),
    ],
  ),
  MenuData(
    id: 'delivery_dinner_salmon_sushi',
    groupId: 'grp_sushi',
    name: '모둠 초밥 10p 세트',
    category: '배달',
    time: '저녁',
    mainPrice: 14000,
    minOrderPrice: 15000,
    mainIngredients: const ['연어', '광어', '생새우', '계란말이', '초밥용 쌀'],
    seasonings: const ['간장', '와사비', '배합초'],
    allergyStatusMap: buildAllergyMap(
      included: {'새우', '달걀', '대두'},
      unconfirmed: {'밀', '조개류'},
    ),
    infoTitle: '🔥 최고의 사이드 꿀조합',
    infoContent:
        '추천 사이드 메뉴:\n'
        '• 따끈하고 부드러운 일본식 계란찜 자왕무시\n'
        '• 바삭하게 튀겨낸 통새우 튀김 (2개)\n'
        '• 깔끔한 미니 냉모밀',
    sideItems: [
      DeliverySideItem(
        name: '자왕무시 (일본식 계란찜)',
        description: '따끈하고 부드러운 감칠맛 계란찜',
        price: 3000,
        ingredients: const ['달걀', '표고버섯'],
        allergyStatusMap: buildAllergyMap(included: {'달걀', '대두'}),
      ),
      DeliverySideItem(
        name: '통새우 튀김 (2개)',
        description: '바삭하게 튀겨낸 큼직한 통새우 튀김',
        price: 3500,
        ingredients: const ['새우', '튀김옷'],
        allergyStatusMap: buildAllergyMap(included: {'새우', '밀'}),
      ),
      DeliverySideItem(
        name: '생와사비·락교 추가',
        description: '초밥의 풍미를 살려주는 생와사비와 락교',
        price: 1000,
        ingredients: const ['생와사비', '락교'],
        allergyStatusMap: buildAllergyMap(),
      ),
    ],
  ),
];
