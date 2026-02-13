//
//  OnboardingView.swift
//  DF860w1
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0
    @State private var lineHeight: CGFloat = 0
    @State private var blocksOffset: CGFloat = 200
    @State private var blocksOpacity: Double = 0
    @State private var indicatorPosition: CGFloat = 0
    @State private var targetVisible: Bool = false
    @State private var lockGlow: Bool = false

    var body: some View {
        ZStack {
            Theme.primaryBackground
                .ignoresSafeArea()

            TabView(selection: $currentPage) {
                onboardingPage1
                    .tag(0)
                onboardingPage2
                    .tag(1)
                onboardingPage3
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.35), value: currentPage)
        }
        .onChange(of: currentPage) { page in
            resetAnimations()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                runAnimations(for: page)
            }
        }
        .onAppear {
            runAnimations(for: 0)
        }
    }

    private var onboardingPage1: some View {
        VStack(spacing: 32) {
            Spacer()
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Theme.primaryAccent)
                    .frame(width: 4, height: lineHeight)
            }
            .frame(height: 120)
            .animation(.easeOut(duration: 1.2), value: lineHeight)

            VStack(spacing: 12) {
                Text("Build with intention")
                    .font(.title.weight(.semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Every habit starts with awareness")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            Spacer()

            Button(action: { currentPage = 1 }) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(Theme.primaryBackground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.primaryAccent, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    private var onboardingPage2: some View {
        VStack(spacing: 32) {
            Spacer()
            HStack(spacing: 8) {
                ForEach(0..<5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Theme.surfaceBlock)
                        .frame(width: 44, height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Theme.primaryAccent.opacity(0.5), lineWidth: 1)
                        )
                        .offset(y: blocksOffset)
                        .opacity(blocksOpacity)
                }
            }
            .frame(height: 120)

            VStack(spacing: 12) {
                Text("Structure creates progress")
                    .font(.title.weight(.semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Small steps, consistent rhythm")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            Spacer()

            Button(action: { currentPage = 2 }) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(Theme.primaryBackground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.primaryAccent, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    private var onboardingPage3: some View {
        VStack(spacing: 32) {
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Theme.surfaceBlock)
                    .frame(width: 200, height: 60)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Theme.secondaryAccent.opacity(0.4), lineWidth: 1)
                    )
                    .opacity(targetVisible ? 1 : 0)

                RoundedRectangle(cornerRadius: 6)
                    .fill(Theme.secondaryAccent)
                    .frame(width: 40, height: 44)
                    .shadow(color: Theme.secondaryAccent.opacity(lockGlow ? 0.8 : 0.3), radius: lockGlow ? 12 : 4)
                    .offset(x: indicatorPosition)
                    .opacity(targetVisible ? 1 : 0)
            }
            .frame(height: 100)

            VStack(spacing: 12) {
                Text("Consistency defines growth")
                    .font(.title.weight(.semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Rise through daily practice")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            Spacer()

            Button(action: {
                appState.completeOnboarding()
            }) {
                Text("Start")
                    .font(.headline)
                    .foregroundColor(Theme.primaryBackground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.primaryAccent, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    private func resetAnimations() {
        lineHeight = 0
        blocksOffset = 200
        blocksOpacity = 0
        indicatorPosition = 0
        targetVisible = false
        lockGlow = false
    }

    private func runAnimations(for page: Int) {
        switch page {
        case 0:
            lineHeight = 100
        case 1:
            blocksOffset = 0
            blocksOpacity = 1
        case 2:
            targetVisible = true
            withAnimation(.easeInOut(duration: 0.8)) {
                indicatorPosition = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                lockGlow = true
            }
        default:
            break
        }
    }
}

#Preview("Onboarding - iPhone SE") {
    OnboardingView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("Onboarding - iPad") {
    OnboardingView()
        .environmentObject(AppState())
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M3)"))
}
