//
//  Home.swift
//  TabViewAnimation
//
//  Created by Ivan Voznyi on 9/29/25.
//

import SwiftUI

enum Tab: String, CaseIterable {
    case home = "Home"
    case search = "Search"
    case settings = "Settings"
    
    var systemImage: String {
        switch self {
        case .home:
            return "house"
        case .search:
            return "magnifyingglass"
        case .settings:
            return "gearshape"
        }
    }
}


struct OffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = .zero
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

extension View {
    @ViewBuilder
    func offsetX(completion: @escaping (CGFloat) -> ()) -> some View {
        self.overlay {
            GeometryReader { geometry in
                let minX = geometry.frame(in: .scrollView(axis: .horizontal)).minX
                
                Color.clear.preference(key: OffsetKey.self, value: minX)
                    .onPreferenceChange(OffsetKey.self, perform: completion)
            }
        }
    }
}

struct HomeView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color(
                red: 42 / 255,
                green: 157 / 255,
                blue: 143 / 255
            ))
            .padding()
            .frame(width: .infinity, height: .infinity)
    }
}

struct SearchView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color(
                red: 38 / 255,
                green: 70 / 255,
                blue: 83 / 255
            ))
            .padding()
            .frame(width: .infinity, height: .infinity)
    }
}

struct SettingsView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color(
                red: 34 / 255,
                green: 51 / 255,
                blue: 59 / 255
            ))
            .padding()
            .frame(width: .infinity, height: .infinity)
    }
}


struct Home: View {
    @State private var selectedTab: Tab? = .home
    @Environment(\.colorScheme) private var scheme: ColorScheme
    @State private var tabProgress: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Button {
                    
                } label: {
                    Image(systemName: "line.3.horizontal")
                }
                Spacer()
                Button {
                    
                } label: {
                    Image(systemName: "bell.badge")
                }
            }
            .font(.title2)
            .overlay {
                Text("Hello World!")
                    .font(.title3.bold())
            }
            .foregroundStyle(.primary)
            .padding(15)
            
            GeometryReader { geo in
                let size = geo.size
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        HomeView()
                            .containerRelativeFrame(.horizontal)
                            .id(Tab.home)
                        
                        SearchView()
                            .containerRelativeFrame(.horizontal)
                            .id(Tab.search)
                        SettingsView()
                            .containerRelativeFrame(.horizontal)
                            .id(Tab.settings)
                    }
                    .scrollTargetLayout()
                    .offsetX { value in
                        let progress = -value / (size.width * CGFloat(Tab.allCases.count - 1))
                        tabProgress = max(min(progress, 1),0)
                    }
                }
                .scrollPosition(id: $selectedTab)
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.paging)
            }
            CustomTabBar()
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
    
    @ViewBuilder
    func CustomTabBar() -> some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.rawValue) { tab in
                TabItemView(tab: tab, tabProgress: tabProgress, selectedTab: $selectedTab)
            }
        }
        .background {
            GeometryReader {
                let size = $0.size
                let capsuleWidth = size.width / CGFloat(Tab.allCases.count)
                
                Capsule()
                    .fill(scheme == .dark ? .black : .white)
                    .frame(width: capsuleWidth)
                    .offset(x: tabProgress * (size.width - capsuleWidth))
            }
        }
        .padding(3)
        .background(.gray.opacity(0.1), in: .capsule)
        .padding(.horizontal, 10)
    }
}

struct TabItemView: View {
    let tab: Tab
    var tabProgress: CGFloat
    @Binding var selectedTab: Tab?
    @State private var isPressed = false
    var body: some View {
        
        
        HStack(spacing: 10) {
            Image(systemName: tab.systemImage)
            Text(tab.rawValue)
                .font(.callout)
        }
        .foregroundStyle(selectedTab == tab ? .primary : .secondary)
        .scaleEffect(selectedTab != tab && isPressed ? 0.95 : (selectedTab == tab ? 1.2 : 1))
        .animation(.snappy, value: selectedTab)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .contentShape(.capsule)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    isPressed = false
                    withAnimation(.snappy) {
                        selectedTab = tab
                    }
                }
        )
    }
}


#Preview {
    Home()
}
