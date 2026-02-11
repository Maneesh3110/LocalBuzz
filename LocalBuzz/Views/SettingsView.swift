//
//  SettingsView.swift
//  LocalBuzz
//

import SwiftUI
import CoreLocation

struct SettingsView: View {
    let locationManager: LocationManager
    @Bindable var viewModel: NewsViewModel
    let notificationManager: NotificationManager

    var body: some View {
        NavigationStack {
            List {
                // MARK: - Location Section
                Section {
                    HStack {
                        Label("Current Location", systemImage: "location.fill")
                        Spacer()
                        Text(locationManager.locationName)
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                            .lineLimit(1)
                    }

                    HStack {
                        Label("Location Access", systemImage: "lock.shield")
                        Spacer()
                        Text(locationStatusText)
                            .foregroundStyle(locationStatusColor)
                            .font(.subheadline)
                    }
                } header: {
                    Text("Location")
                }

                // MARK: - Radius Section
                Section {
                    ForEach(RadiusOption.allCases) { radius in
                        Button {
                            viewModel.updateRadius(radius)
                        } label: {
                            HStack {
                                Text(radius.displayName)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if viewModel.selectedRadius == radius {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                    }
                } header: {
                    Text("News Radius")
                } footer: {
                    Text("Control how far away news articles are fetched from your current location.")
                }

                // MARK: - Notifications Section
                Section {
                    HStack {
                        Label("Breaking News Alerts", systemImage: "bell.badge.fill")
                        Spacer()
                        if notificationManager.isEnabled {
                            Text("Enabled")
                                .foregroundStyle(.green)
                                .font(.subheadline)
                        } else {
                            Button("Enable") {
                                Task {
                                    await notificationManager.requestPermission()
                                }
                            }
                            .font(.subheadline)
                        }
                    }
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Get notified about accidents, weather alerts, crime, and road closures near you.")
                }

                // MARK: - About Section
                Section {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }

                    Label("Privacy Policy", systemImage: "hand.raised.fill")

                    Label("Rate LocalBuzz", systemImage: "star.fill")
                } header: {
                    Text("About")
                } footer: {
                    Text("LocalBuzz never stores your location data on any server. All location processing happens on your device.")
                }
            }
            .navigationTitle("Settings")
        }
    }

    // MARK: - Helpers

    private var locationStatusText: String {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse: return "When In Use"
        case .authorizedAlways: return "Always"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        case .notDetermined: return "Not Set"
        @unknown default: return "Unknown"
        }
    }

    private var locationStatusColor: Color {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways: return .green
        case .denied, .restricted: return .red
        default: return .orange
        }
    }
}
