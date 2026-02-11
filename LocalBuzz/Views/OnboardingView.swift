//
//  OnboardingView.swift
//  LocalBuzz
//

import SwiftUI

struct OnboardingView: View {
    let locationManager: LocationManager
    let onComplete: () -> Void

    @State private var currentPage = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                // Page 1: Welcome
                OnboardingPageView(
                    icon: "newspaper.fill",
                    iconColor: .blue,
                    title: "Welcome to LocalBuzz",
                    subtitle: "Your hyperlocal neighborhood news aggregator. Stay informed about what's happening right around you."
                )
                .tag(0)

                // Page 2: Map Discovery
                OnboardingPageView(
                    icon: "map.fill",
                    iconColor: .green,
                    title: "News on the Map",
                    subtitle: "See exactly where events are happening with our interactive map view. Discover news near you."
                )
                .tag(1)

                // Page 3: Location Permission
                locationPermissionPage
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            if currentPage < 2 {
                Button {
                    withAnimation {
                        currentPage += 1
                    }
                } label: {
                    Text("Next")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .background(Color(.systemBackground))
    }

    // MARK: - Location Permission Page

    private var locationPermissionPage: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.orange.opacity(0.15))
                    .frame(width: 120, height: 120)

                Image(systemName: "location.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.orange)
            }
            .padding(.bottom, 8)

            Text("Enable Location")
                .font(.title.bold())

            Text("LocalBuzz needs your location to find news in your neighborhood. Your location data never leaves your device.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            VStack(spacing: 12) {
                Button {
                    locationManager.requestPermission()
                    completeOnboarding()
                } label: {
                    HStack {
                        Image(systemName: "location.fill")
                        Text("Enable Location")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                }

                Button {
                    completeOnboarding()
                } label: {
                    Text("Maybe Later")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: AppConstants.hasCompletedOnboarding)
        onComplete()
    }
}

// MARK: - Onboarding Page Template

struct OnboardingPageView: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 120, height: 120)

                Image(systemName: icon)
                    .font(.system(size: 52))
                    .foregroundStyle(iconColor)
            }
            .padding(.bottom, 8)

            Text(title)
                .font(.title.bold())

            Text(subtitle)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(locationManager: LocationManager()) { }
}
