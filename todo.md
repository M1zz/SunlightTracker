# 햇빛바라기 TODO

지난 작업 이력은 git log 에 있다. 여기에는 아직 남은 것만 둔다.

## 유료 순간 고치기 (2026-12-28)
- [x] 페이월이 어느 순간에 떴는지 통계에 남김(`ProPaywallView` 의 `paywallShown(reason:)`: widget · liveActivity · monthlyStats · weekGoal · settings)
- [ ] 사람이 정할 것: 주 · 월 구독의 무료 체험(연 구독만 첫 해 할인이 있다)

## 햇빛 배터리 개편 (2026-11-15)
- [ ] 실기기에서 위젯 · 라이브 액티비티 · 컴플리케이션 모양 확인

## 아이폰 듀오 대응 (2026-10-31)
- [ ] 가로로 편 화면 · 실기기 확인
- [ ] ⚠️ Xcode 27.0 빌드는 듀오에서 호환 틀(아이폰 크기)로 뜬다. 27.1 로 빌드해야 펼친 배치가 켜진다
- 확인: 듀오 시뮬레이터에 Debug 빌드 → `xcrun simctl launch <기기> <번들 ID> -FoldPretend`

## 잠금화면 위젯 (2026-12-24)
- [x] 햇빛 배터리 · 오늘 받은 햇빛 — 둥근 칸 · 네모 칸 · 한 줄 (무료, LockScreenSunWidget)
- [ ] 실기기 잠금화면에서 세 모양 확인
