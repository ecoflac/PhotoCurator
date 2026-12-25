import SwiftUI

struct DashboardView: View {
    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                sidebar
                dashboardContent(title: DashboardSection.overview.title)
            }
            .background(Color(nsColor: .controlBackgroundColor))
            .navigationDestination(for: DashboardSection.self) { section in
                HStack(spacing: 0) {
                    sidebar
                    dashboardContent(title: section.title)
                }
                .background(Color(nsColor: .controlBackgroundColor))
            }
        }
    }

    private func dashboardContent(title: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header(title: title)
                welcomeCard
                featureGrid
                privacyNote
            }
            .padding(36)
            .frame(maxWidth: 1040, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.accentColor.gradient, in: RoundedRectangle(cornerRadius: 11))
                Text("PhotoCurator")
                    .font(.headline)
            }
            .padding(.bottom, 28)

            ForEach(DashboardSection.allCases) { section in
                NavigationLink(value: section) {
                    Label(section.title, systemImage: section.icon)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .contentShape(RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.primary.opacity(0.72))
            }

            Spacer()
            Label("On-device processing", systemImage: "lock.shield")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
        }
        .padding(20)
        .frame(width: 230, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    private func header(title: String) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.largeTitle.bold())
                Text("A clearer view of your photo library.")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {} label: {
                Label("Connect library", systemImage: "photo.badge.plus")
            }
            .buttonStyle(.borderedProminent)
            .disabled(true)
            .help("Apple Photos access will be added in a future version.")
        }
    }

    private var welcomeCard: some View {
        HStack(spacing: 24) {
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 42, weight: .light))
                .foregroundStyle(.white.opacity(0.95))
                .frame(width: 92, height: 92)
                .background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 22))
            VStack(alignment: .leading, spacing: 10) {
                Text("Ready for a fresh overview?")
                    .font(.title2.bold())
                Text("Connect your Apple Photos library in a future version to find blurry shots, duplicates, and screenshots.")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
                Text("No library connected")
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.15), in: Capsule())
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(28)
        .background(LinearGradient(colors: [Color.accentColor, Color.accentColor.opacity(0.76)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 20))
    }

    private var featureGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What PhotoCurator will help you review")
                .font(.title3.bold())
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                FeatureCard(title: "Blurry photos", detail: "Spot motion blur and focus issues", icon: "viewfinder", tint: .orange)
                FeatureCard(title: "Duplicates", detail: "Group exact copies and similar shots", icon: "square.on.square", tint: .indigo)
                FeatureCard(title: "Best shot", detail: "Highlight strong photos within a group", icon: "star", tint: .yellow)
                FeatureCard(title: "Screenshots", detail: "Sort screenshots and other categories", icon: "rectangle.dashed", tint: .mint)
            }
        }
    }

    private var privacyNote: some View {
        Label("Your photos stay on your Mac. You review every cleanup suggestion.", systemImage: "hand.raised")
            .font(.callout)
            .foregroundStyle(.secondary)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
    }
}

private enum DashboardSection: String, CaseIterable, Identifiable {
    case overview, review, groups, settings
    var id: String { rawValue }
    var title: String {
        switch self {
        case .overview: "Overview"
        case .review: "Review"
        case .groups: "Groups"
        case .settings: "Settings"
        }
    }
    var icon: String {
        switch self {
        case .overview: "square.grid.2x2"
        case .review: "checkmark.circle"
        case .groups: "rectangle.3.group"
        case .settings: "gearshape"
        }
    }
}

private struct FeatureCard: View {
    let title: String
    let detail: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 42, height: 42)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 14))
    }
}
