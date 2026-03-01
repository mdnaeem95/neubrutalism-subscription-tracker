import SwiftUI

enum TabItem: Int, CaseIterable {
    case home
    case subscriptions
    case add
    case calendar
    case settings

    var title: String {
        switch self {
        case .home: "Home"
        case .subscriptions: "Subs"
        case .add: "Add"
        case .calendar: "Calendar"
        case .settings: "Settings"
        }
    }

    var icon: String {
        switch self {
        case .home: "house"
        case .subscriptions: "list.bullet"
        case .add: "plus"
        case .calendar: "calendar"
        case .settings: "gearshape"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home: "house.fill"
        case .subscriptions: "list.bullet"
        case .add: "plus"
        case .calendar: "calendar"
        case .settings: "gearshape.fill"
        }
    }
}

struct NeuTabBar: View {
    @Binding var selectedTab: TabItem

    var body: some View {
        HStack {
            ForEach(TabItem.allCases, id: \.self) { tab in
                if tab == .add {
                    addButton(tab: tab)
                } else {
                    tabButton(tab: tab)
                }
            }
        }
        .padding(.horizontal, NeuDesign.spacingSM)
        .padding(.top, NeuDesign.spacingSM)
        .padding(.bottom, NeuDesign.spacingXS)
        .background(Color.neuSurface)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.neuText)
                .frame(height: NeuDesign.borderWidth)
        }
    }

    private func tabButton(tab: TabItem) -> some View {
        Button {
            withAnimation(NeuDesign.springAnimation) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: selectedTab == tab ? tab.selectedIcon : tab.icon)
                    .font(.system(size: 20, weight: selectedTab == tab ? .bold : .regular))
                    .foregroundStyle(selectedTab == tab ? Color.neuPrimary : Color.neuTextSecondary)

                Text(tab.title)
                    .font(.spaceMono(size: 10, weight: selectedTab == tab ? .bold : .regular))
                    .foregroundStyle(selectedTab == tab ? Color.neuPrimary : Color.neuTextSecondary)
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
    }

    private func addButton(tab: TabItem) -> some View {
        Button {
            withAnimation(NeuDesign.springAnimation) {
                selectedTab = tab
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .fill(Color.neuText)
                    .frame(width: 48, height: 36)
                    .offset(x: 2, y: 2)

                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .fill(Color.neuPrimary)
                    .overlay(
                        RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                            .stroke(Color.neuText, lineWidth: 2)
                    )
                    .frame(width: 48, height: 36)

                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityLabel("Add subscription")
    }
}

#Preview {
    VStack {
        Spacer()
        NeuTabBar(selectedTab: .constant(.home))
    }
    .background(Color.neuBackground)
}
