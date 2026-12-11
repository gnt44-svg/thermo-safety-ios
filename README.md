# THERMO SAFETY iOS v1.0.3

SwiftUI / iOS 16+ / 개인용 unsigned IPA 빌드. 기존 웹앱과 별개 저장소 사용을 권장합니다.

## GitHub 업로드 (Windows)
1. 새 저장소 `thermo-safety-ios`를 생성합니다.
2. ZIP 압축을 풀고 **압축 해제 폴더 내부**의 `App`, `Tests`, `project.yml`, `README.md`를 저장소 루트에 업로드합니다. App 폴더 내부 구조를 유지하세요.
3. GitHub 웹에서 Add file → Create new file → 파일 이름 `.github/workflows/build.yml` 입력. 별도로 제공한 build.yml의 내용을 붙여넣고 Commit합니다. ZIP 안의 같은 파일을 사용해도 됩니다. 숨김 폴더가 웹 업로드에서 누락될 수 있어 별도 생성하는 방법을 권장합니다.
4. Actions → Build THERMO SAFETY iOS IPA → Run workflow → 성공 후 Artifacts → THERMO-SAFETY-unsigned-IPA 다운로드.
5. ZIP 압축을 해제한 후 아이폰 AltStore → My Apps → + → ThermoSafety-unsigned.ipa 선택. AltServer 연결 필요.

빌드 스크립트는 루트 또는 `THERMO_SAFETY_iOS_v1.0.2` (기존 v1.0.0, v1.0.1도 지원) 폴더의 project.yml을 찾습니다. 워크플로 파일 자체는 반드시 저장소 루트의 `.github/workflows/`에 있어야 합니다.

## 변경 사항
- v1.0.3: 인트로 배경, 회전 링, 텍스트 및 진행선에 메인 UI와 동일한 색상 팔레트 적용. 애니메이션 시간, 기존 아이콘, 계산식, 안전 안내 유지. 기존 저장소에서는 App/ThermoApp.swift 및 project.yml만 같은 경로에 교체하면 됩니다. 워크플로는 기존 폴더 경로를 유지한다면 변경할 필요 없습니다.
- v1.0.2: 일반 사용자 대상 문구 정리 및 기업 내부 적용 관련 메뉴 제거. 기존 UI, 아이콘, 인트로, 계산식 및 안전 안내 유지. App Store 출시를 완료한 버전은 아닙니다.
- 최종 기존 아이콘 재사용(512px 원본과 Brand 픽셀 일치), 1.25초 밝은 인트로(탭하여 건너뛰기, 동작 줄이기 설정 준수). 메인 화면은 기존 오프라인 v1.3.0 HTML/CSS의 밝은 배경, 파란 버튼, 좌우 입력칸, 단계별 결과 카드 및 접이식 안내를 SwiftUI로 재구현. 웹뷰를 사용하지 않습니다. 네이티브 버전에 맞게 오프라인 안내와 버전 표기만 조정하고 기존 iOS v1.0.0의 습도 외삽 보호를 유지합니다.
- 기존 Python v1.2.7/PWA 산출식, 31/33/35/38℃ 참고 단계 유지.
- 입력 범위 기온 20℃ 이상, 상대습도 5~100%. 기온 >50℃ 또는 습도 >99%는 외삽으로 분류해 숫자는 표시하되 위험 단계 판정을 하지 않습니다. 습도 조건은 Stull(2011) 적용 범위를 반영한 변경입니다.
- 기기 내부 계산, 서버/계정/광고/분석 SDK 없음. 출처 링크는 인터넷 필요.
- 복사열, 작업강도, 보호구 미반영. WBGT 측정 및 작업 안전 판정을 대체하지 않습니다. 온열환경 평가에 참고하는 계산 도구입니다.

## 검증
Linux Swift 계산 코어 컴파일/경계·입력 검증 및 SwiftUI 소스 구문 파싱 통과. 계산 코어는 기존 iOS v1.0.0과 동일합니다. Xcode/iOS SDK 빌드 및 실기기 동작은 아직 미검증. GitHub Actions에서 확인 필요.

출처: https://github.com/gnt44-svg/thermo-safety/blob/main/heat_app.py
Stull (2011): https://doi.org/10.1175/JAMC-D-11-0143.1

기존 iOS 저장소에 업데이트할 경우 App/ThermoApp.swift와 project.yml만 교체하면 됩니다. 기존 프로젝트 경로를 그대로 유지하세요. 새 저장소라면 ZIP 전체를 사용합니다.
