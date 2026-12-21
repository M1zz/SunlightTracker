//
//  OnboardingView.swift
//  SunlightTracker
//
//  처음 연 사람에게 한 번만 보여 주는 두 쪽짜리 안내.
//
//  1. 햇빛 배터리 — 오늘 화면과 같은 해 그림(SunGaugeView)으로 산책을 한 번 해 본다.
//     밖에 있던 분만큼 차는 셈도 앱과 같은 것(SunlightManager.chargeAmount)을 쓴다. 미리보기라 저장하지 않는다.
//  2. 카메라 — 이 앱이 밖에 나간 것을 알아채는 길은 앞 카메라로 재는 밝기 하나다.
//     왜 필요한지 보여 주는 바로 이 쪽에서 묻고, 오늘 화면으로 들어가 햇빛을 재기 시작한다.
//

import SwiftUI
import AVFoundation
import LeeoKit

enum Onboarding {
    static let seenKey = "hasSeenOnboarding"

    /// 스토어 스크린샷 실행(`-ScreenshotTab` 등)에서는 띄우지 않는다. 저장은 하지 않는다.
    static var isScreenshotRun: Bool {
        ["ScreenshotTab", "ScreenshotIdle", "ScreenshotPaywall", "ScreenshotRecordMode"]
            .contains { UserDefaults.standard.object(forKey: $0) != nil }
    }

    /// `-ForceOnboarding` 으로 켜면 쓰던 사람이어도 안내를 띄운다. 출시 빌드에서는 늘 거짓.
    static var isForced: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-ForceOnboarding")
        #else
        false
        #endif
    }

    /// 이미 쓰던 사람(기록 · 설정이 있거나 카메라 · 건강 앱을 이미 물었다)은 본 것으로 둔다.
    static func markSeenIfExistingUser() {
        let defaults = UserDefaults.standard
        if isForced { defaults.set(false, forKey: seenKey); return }
        guard !defaults.bool(forKey: seenKey) else { return }
        let existing = defaults.object(forKey: "sunlight_records_v2") != nil
            || defaults.object(forKey: "app_settings_v2") != nil
            || defaults.bool(forKey: "health_daylight_enabled")
            || AVCaptureDevice.authorizationStatus(for: .video) != .notDetermined
        if existing { defaults.set(true, forKey: seenKey) }
    }
}

struct OnboardingView: View {
    /// 하루 목표(분). 새로 깐 앱이면 기본 30분.
    let goalMinutes: Int
    /// 안내를 닫는다. `startNow` 가 거짓이면 이번에는 저절로 재기 시작하지 않는다.
    let onFinish: (_ startNow: Bool) -> Void

    @State private var step = 0
    @State private var walkedMinutes = 0
    @State private var isWalking = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var walkDone: Bool { walkedMinutes >= goalMinutes }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                if step == 0 {
                    Button("건너뛰기") { skip() }
                        .font(.body.weight(.medium))
                        .foregroundStyle(DayPalette.inkSoft)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                }
            }
            .frame(minHeight: 44)

            // 큰 글자에서도 잘리지 않게: 평소엔 가운데, 넘치면 넘겨 읽는다.
            GeometryReader { geo in
                ScrollView {
                    Group {
                        if step == 0 { batteryStep } else { cameraStep }
                    }
                    .padding(.horizontal, 28)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity, minHeight: geo.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            footer
                .frame(maxWidth: 520)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
        .background(
            ZStack {
                LinearGradient(colors: [DayPalette.skyTop, DayPalette.skyBottom], startPoint: .top, endPoint: .bottom)
                HorizonPhoto(name: "OnboardingSunrise", share: 0.4)
            }
            .ignoresSafeArea()
        )
    }

    // MARK: - 1. 햇빛 배터리

    private var batteryStep: some View {
        VStack(spacing: 8) {
            SunGaugeView(
                level: SunlightManager.chargeAmount(minutes: walkedMinutes, goalMinutes: goalMinutes),
                hoursLeft: 0,
                isCharging: isWalking
            )
            .frame(maxWidth: 360)

            Text("밖에 있을수록 차오르는 햇빛 배터리")
                .font(.title2.bold())
                .foregroundStyle(DayPalette.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Group {
                if walkDone {
                    Text("하루 \(goalMinutes)분을 채우면 가득 차요.\n실내에 있으면 조금씩 줄어들어요.")
                } else {
                    Text("햇빛 아래 있던 시간만큼 해가 빛나요.\n산책을 한 번 해 볼까요?")
                }
            }
                .font(.callout)
                .foregroundStyle(DayPalette.inkSoft)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.top, 4)
        }
    }

    // MARK: - 2. 카메라

    private var cameraStep: some View {
        VStack(spacing: 18) {
            // 나무 사이로 드는 아침 햇살 — 카메라는 이 밝기만 본다
            Image("OnboardingMorningRays")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 160, height: 160)
                .clipShape(Circle())
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "camera.aperture")
                        .font(.system(size: 28, weight: .regular))
                        .foregroundStyle(DayPalette.ink)
                        .frame(width: 56, height: 56)
                        .background(Circle().fill(DayPalette.disc))
                        .overlay(Circle().strokeBorder(DayPalette.skyTop, lineWidth: 3))
                }
                .accessibilityHidden(true)

            Text("밖에 나가면 저절로 재요")
                .font(.title2.bold())
                .foregroundStyle(DayPalette.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 12) {
                Text("앱을 열어 두면 앞 카메라로 주변 밝기만 보고 밖에 나간 것을 알아채요.")
                Text("사진은 찍지도, 남기지도 않아요.")
                    .fontWeight(.semibold)
            }
            .font(.callout)
            .foregroundStyle(DayPalette.inkSoft)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
        }
    }

    // MARK: - 아래 단추

    @ViewBuilder
    private var footer: some View {
        if step == 0 {
            if walkDone {
                primaryButton("다음", icon: "arrow.right") {
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { step = 1 }
                }
            } else {
                primaryButton("\(goalMinutes)분 산책해 보기", icon: "figure.walk") { walk() }
                    .disabled(isWalking)
            }
        } else {
            VStack(spacing: 6) {
                primaryButton("햇빛 받으러 가기", icon: "sun.max.fill") { allowCameraAndStart() }
                Button("나중에") { complete(startNow: false) }
                    .font(.body.weight(.medium))
                    .foregroundStyle(DayPalette.inkSoft)
                    .frame(minHeight: 44)
            }
        }
    }

    private func primaryButton(_ title: LocalizedStringKey, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3.weight(.bold))
                    .accessibilityHidden(true)
                Text(title)
                    .font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity, minHeight: 60)
            .foregroundStyle(DayPalette.onAction)
            .background(Capsule().fill(DayPalette.go))
            .shadow(color: DayPalette.go.opacity(0.25), radius: 12, y: 6)
        }
    }

    // MARK: - 동작

    /// 하루 목표만큼의 산책을 3초 남짓에 몰아 보여 준다. 동작 줄이기면 한 번에 채운다.
    private func walk() {
        guard !isWalking else { return }
        isWalking = true
        Task { @MainActor in
            if reduceMotion {
                walkedMinutes = goalMinutes
            } else {
                let tick = Duration.milliseconds(max(3000 / max(goalMinutes, 1), 30))
                while walkedMinutes < goalMinutes {
                    try? await Task.sleep(for: tick)
                    walkedMinutes += 1
                }
            }
            isWalking = false
        }
    }

    /// 카메라는 여기서 한 번 묻는다. 거절해도 오늘 화면으로 들어가고, 시간은 ＋ 로 직접 더할 수 있다.
    private func allowCameraAndStart() {
        Task { @MainActor in
            _ = await AVCaptureDevice.requestAccess(for: .video)
            complete(startNow: true)
        }
    }

    private func complete(startNow: Bool) {
        LeeoAnalyticsCenter.track(.custom(name: "onboarding_completed", parameters: [:]))
        onFinish(startNow)
    }

    private func skip() {
        LeeoAnalyticsCenter.track(.custom(name: "onboarding_skipped", parameters: [:]))
        onFinish(true)
    }
}

#Preview {
    OnboardingView(goalMinutes: 30) { _ in }
}
