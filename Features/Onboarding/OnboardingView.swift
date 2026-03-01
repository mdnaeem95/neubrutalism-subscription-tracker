import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var showNotificationPage = false
    var onComplete: () -> Void

    private let pages = OnboardingPageData.pages

    var body: some View {
        ZStack {
            Color.neuBackground.ignoresSafeArea()

            if showNotificationPage {
                notificationPage
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            } else {
                featurePages
            }
        }
        .animation(NeuDesign.springAnimation, value: currentPage)
        .animation(NeuDesign.springAnimation, value: showNotificationPage)
    }

    // MARK: - Feature Pages

    private var featurePages: some View {
        VStack(spacing: 0) {
            // Skip
            HStack {
                Spacer()
                Button("Skip") {
                    completeOnboarding()
                }
                .font(.neuBody)
                .foregroundStyle(Color.neuTextSecondary)
                .padding()
            }

            Spacer()

            // Content
            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                    OnboardingPageView(page: page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            Spacer()

            // Page dots
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? pages[currentPage].color : Color.neuTextSecondary.opacity(0.3))
                        .frame(width: index == currentPage ? 12 : 8, height: index == currentPage ? 12 : 8)
                        .animation(NeuDesign.reduceMotion ? .default : .spring(response: 0.3), value: currentPage)
                }
            }
            .padding(.bottom, NeuDesign.spacingMD)

            // Next / Continue
            Button(currentPage == pages.count - 1 ? "Continue" : "Next") {
                if currentPage < pages.count - 1 {
                    currentPage += 1
                } else {
                    withAnimation {
                        showNotificationPage = true
                    }
                }
            }
            .neuButtonStyle(.primary)
            .padding(.horizontal, NeuDesign.spacingMD)
            .padding(.bottom, NeuDesign.spacingXL)
        }
    }

    // MARK: - Notification Permission

    private var notificationPage: some View {
        VStack(spacing: NeuDesign.spacingMD) {
            HStack {
                Spacer()
                Button("Skip") {
                    completeOnboarding()
                }
                .font(.neuBody)
                .foregroundStyle(Color.neuTextSecondary)
                .padding()
            }

            Spacer()

            Image(systemName: "bell.badge.fill")
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(Color.neuPrimary)

            Text("Stay Ahead of\nRenewals")
                .font(.neuDisplay)
                .foregroundStyle(Color.neuText)
                .multilineTextAlignment(.center)

            Text("Get notified before subscriptions renew so you're never caught off guard.")
                .font(.neuBody)
                .foregroundStyle(Color.neuTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, NeuDesign.spacingLG)

            Spacer()

            Button("Enable Notifications") {
                Task {
                    _ = await NotificationService.shared.requestPermission()
                    completeOnboarding()
                }
            }
            .neuButtonStyle(.primary)
            .padding(.horizontal, NeuDesign.spacingMD)

            Button("Not Now") {
                completeOnboarding()
            }
            .font(.neuBody)
            .foregroundStyle(Color.neuTextSecondary)
            .padding(.bottom, NeuDesign.spacingXL)
        }
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: AppConstants.UserDefaultsKeys.hasCompletedOnboarding)
        onComplete()
    }
}

// MARK: - Single Page

private struct OnboardingPageView: View {
    let page: OnboardingPageData

    var body: some View {
        VStack(spacing: NeuDesign.spacingLG) {
            // Icon in a card
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.neuText)
                    .frame(width: 124, height: 124)
                    .offset(x: 4, y: 4)

                RoundedRectangle(cornerRadius: 24)
                    .fill(page.color)
                    .frame(width: 124, height: 124)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.neuText, lineWidth: 3)
                    )

                Image(systemName: page.icon)
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            Text(page.headline)
                .font(.neuDisplay)
                .foregroundStyle(Color.neuText)
                .multilineTextAlignment(.center)

            Text(page.body)
                .font(.neuBody)
                .foregroundStyle(Color.neuTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, NeuDesign.spacingLG)
        }
        .padding(.horizontal, NeuDesign.spacingMD)
    }
}

#Preview {
    OnboardingView {}
}
