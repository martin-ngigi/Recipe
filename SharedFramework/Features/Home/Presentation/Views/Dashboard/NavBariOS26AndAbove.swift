/*
* Created by Martin Wainaina on 14/08/2026
*
* Feel free to contribute.
*/

//
//  NavBariOS26AndAbove.swift
//  Recipe
//
//  Created by RAFIKI on 20/05/2026.
//

import SwiftUI

@available(iOS 26.0, *)
struct NavBariOS26AndAbove<Home: View>: View {
    @EnvironmentObject var tabRouter: TabRouter
    @State private var search: String = ""
    private let home: Home

    init(@ViewBuilder home: () -> Home) {
        self.home = home()
    }

    var body: some View {
        TabView(selection: $tabRouter.selectedTab) {

            TabSection {
                Tab(
                    TabItemEntity.home.title,
                    systemImage: TabItemEntity.home.icon,
                    value: TabItemEntity.home
                ) {
                    home
                }

                Tab(
                    TabItemEntity.favourites.title,
                    systemImage: TabItemEntity.favourites.icon,
                    value: TabItemEntity.favourites
                ) {
                    FavouritesListView()
                }

                Tab(
                    TabItemEntity.profile.title,
                    systemImage: TabItemEntity.profile.icon,
                    value: TabItemEntity.profile
                ) {
                    Group {
                        if LocalState.isLogedIn {
                            ProfileView(
                                onLogoutSuccess: {
                                    LocalState.isLogedIn = false
                                    tabRouter.selectedTab = .profile
                                },
                                onLogoutFailed: { _ in }
                            )
                        } else {
                            LoginView(
                                onLoginSuccess: {
                                    LocalState.isLogedIn = true
                                    tabRouter.selectedTab = .profile
                                },
                                onLoginFailure: { _ in }
                            )
                        }
                    }
                }

                Tab(
                    TabItemEntity.settings.title,
                    systemImage: TabItemEntity.settings.icon,
                    value: TabItemEntity.settings
                ) {
                    SettingsScreen()
                }
            }

            TabSection {
                Tab(
                    TabItemEntity.search.title,
                    systemImage: "magnifyingglass",
                    value: TabItemEntity.search,
                    role: .prominent
                ) {
                    NavigationStack {
                        Text("Search coming soon..")
                            .navigationTitle("Search")
                    }
                }
            }

        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory {
            ChefQuoteView()
        }
        .tabViewStyle(.sidebarAdaptable)
        .searchable(text: $search)
        .tint(Color.theme.primaryColor)
    }
}


@available(iOS 26.0, *)
extension NavBariOS26AndAbove where Home == HomeView {
    init() {
        self.init { HomeView() }
    }
}

#if DEBUG
/// Home screen backed by mock data, so previews never hit the network.
struct HomePreview: View {
    @Namespace private var namespace
    @State private var searchField = ""
    @State private var recipePage = 0
    @State private var chefPage = 0
    @State private var isShowInbuiltAlert = false

    var body: some View {
        NavigationStack {
            HomeContentView(
                justForYouList: HomeResponseModel.mockData?.data.justForYou ?? [],
                isJustForYouLoading: false,
                justForYouCurrentIndex: 0,
                onTapJustForYouItem: { _ in },
                onUpdateJustForYouCurrentIndex: { _ in },
                trendingRecipesList: HomeResponseModel.mockData?.data.trendingRecipes ?? [],
                namespace: namespace,
                onTapSeeAllTrendingRecipes: {},
                newRecipesList: HomeResponseModel.mockData?.data.trendingRecipes ?? [],
                popularChefsList: HomeResponseModel.mockData?.data.popularChefs ?? [],
                isPopularChefsLoading: false,
                onTapSeeAllPopularChefs: {},
                searchField: $searchField,
                recipePage: $recipePage,
                chefPage: $chefPage,
                search: { query in
                    try? await Task.sleep(for: .seconds(1))
                    let recipes = RecipeModel.dummyList.filter {
                        $0.name.localizedStandardContains(query)
                    }
                    return .success(recipes: recipes, chefs: [])
                },
                onTapSearchRecipe: { _ in },
                onTapSearchChef: { _ in },
                onTapProfile: {},
                onTapNotifications: {},
                onRefresh: {},
                isFullScreenLoading: false,
                isShowInbuiltAlert: $isShowInbuiltAlert,
                inbuiltAlert: nil,
                onTapAlertRetry: {}
            )
        }
    }
}
#endif

@available(iOS 26.0, *)
#Preview {
    NavBariOS26AndAbove { HomePreview() }
        .environmentObject(TabRouter())
        .environmentObject(ThemesViewModel())
        .environmentObject(Router())
}
