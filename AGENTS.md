# 뭐 먹지? (Flutter) 프로젝트 정책

## 언어 고정 규칙 (필수)

- 앞으로의 모든 설명, 계획, 질문, 코드 변경 요약, 검수 보고, 워크플로우 파일 내용은 반드시 한국어로만 작성한다.

## 기본 작업 정책

- 답변 시작 시 `(이해도 {n}%)`를 표기하고, 이해도가 90% 미만이면 추가 질문을 먼저 한다.
- 코드를 수정하기 전 반드시 `lib/week12/PRD.md`(및 프로젝트 `PRD.md`)의 요구사항 ID와 인수 조건을 먼저 확인한다.
- 요청한 요구사항 ID 범위 밖의 기능이나 파일, `class_work/` 폴더의 기존 수업 백업 파일은 수정하지 않는다.
- 새로운 외부 패키지(`pubspec.yaml`) 추가가 필요하면 먼저 이유를 설명하고 승인을 받는다.
- 수정 후 검증 명령 실행 결과를 정직하게 보고하며, 실행하지 않은 검사는 미실행, 기대와 다른 결과는 실패로 구분해 기록한다.

## 필수 사후 검수 워크플로우 연동

- 코드 수정이나 기능 구현을 요청받아 작업을 수행할 때마다(예: `prd-check` 스킬 이후 `lib/main.dart`, `test/widget_test.dart` 생성·수정 포함) 작업을 종료하기 전에 반드시 `.agents/workflows/verify-what-to-eat.md` 워크플로우를 실행한다.
- 워크플로우의 5단계 검수(`class_work/` 무결성 확인 → `lib/week12/PRD.md` 체크리스트 재점검 → 기존 핵심 기능 회귀 확인 → `dart format --output=none --set-exit-if-changed lib/main.dart test/widget_test.dart` · `flutter analyze lib test` · `flutter test` 실행 → 누락·실패 시 수정 후 1~4단계 재검수) 중 1건이라도 누락되거나 실패하면 완료 처리하지 않는다.