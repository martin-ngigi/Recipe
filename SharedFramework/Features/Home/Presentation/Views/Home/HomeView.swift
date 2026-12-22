/*
* Created by Martin Wainaina on 16/08/2026
*
* Feel free to contribute.
*/

//
//  HomeView.swift
//  Recipe
//
//  Created by Martin on 13/03/2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var homeViewModel = HomeViewModel()
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var tabRouter: TabRouter
    @Namespace private var namespace

    var body: some View {
        NavigationView {
            HomeContentView(
                justForYouList: homeViewModel.justForYouList,
                isJustForYouLoading: homeViewModel.fetchHomeDataState == .isLoading,
                justForYouCurrentIndex: homeViewModel.currentIndex,
                onTapJustForYouItem: { router.push(.recipedetails(recipe: $0)) },
                onUpdateJustForYouCurrentIndex: { homeViewModel.currentIndex = $0 },
                trendingRecipesList: homeViewModel.trendingRecipesList,
                namespace: namespace,
                onTapSeeAllTrendingRecipes: {
                    router.push(.trendingRecipes(list: homeViewModel.trendingRecipesList))
                },
                newRecipesList: homeViewModel.justForYouList,
                popularChefsList: homeViewModel.popularChefsList,
                isPopularChefsLoading: homeViewModel.fetchHomeDataState == .isLoading,
                onTapSeeAllPopularChefs: {
                    router.push(.popularChefs(list: homeViewModel.popularChefsList))
                },
                searchField: $homeViewModel.searchField,
                recipePage: $homeViewModel.recipePage,
                chefPage: $homeViewModel.chefPage,
                search: { await search($0) },
                onTapSearchRecipe: { router.push(.recipedetails(recipe: $0)) },
                onTapSearchChef: { router.push(.chefdetails(chef: $0)) },
                onTapProfile: { tabRouter.selectedTab = .profile },
                onTapNotifications: { router.push(.notifications) },
                onRefresh: { await fetchHomeData() },
                isFullScreenLoading: homeViewModel.fetchHomeDataState == .isLoading,
                isShowInbuiltAlert: $homeViewModel.isShowInbuiltAlert,
                inbuiltAlert: homeViewModel.inbuiltAlert,
                onTapAlertRetry: {
                    Task { await fetchHomeData() }
                }
            )
        }
    }

    private func fetchHomeData() async {
        await homeViewModel.fetchHomeData(
            onSuccess: { _ in },
            onFailure: { error in
                homeViewModel.updateIsShowInbuiltAlert(value: true)
                homeViewModel.updateInbuiltAlert(
                    value: InbuiltAlert(
                        title: "Something went wrong!",
                        message: error
                    )
                )
            }
        )
    }

    private func search(_ text: String) async -> SearchOutcome {
        var outcome: SearchOutcome = .failure("Please try again.")
        await homeViewModel.searchAll(
            searchText: text,
            onSuccess: { response in
                outcome = .success(recipes: response.recipes, chefs: response.chefs)
            },
            onFailure: { error in
                outcome = .failure(error)
            }
        )
        return outcome
    }
}

struct HomeContentView: View {
    var justForYouList: [RecipeModel]
    var isJustForYouLoading: Bool
    var justForYouCurrentIndex: Int
    var onTapJustForYouItem: (RecipeModel) -> Void
    var onUpdateJustForYouCurrentIndex: (Int) -> Void

    var trendingRecipesList: [RecipeModel]
    var namespace: Namespace.ID
    var onTapSeeAllTrendingRecipes: () -> Void

    var newRecipesList: [RecipeModel]

    var popularChefsList: [UserModel]
    var isPopularChefsLoading: Bool
    var onTapSeeAllPopularChefs: () -> Void

    @Binding var searchField: String
    @Binding var recipePage: Int
    @Binding var chefPage: Int
    var search: (String) async -> SearchOutcome
    var onTapSearchRecipe: (RecipeModel) -> Void
    var onTapSearchChef: (UserModel) -> Void

    var onTapProfile: () -> Void
    var onTapNotifications: () -> Void
    var onRefresh: () async -> Void
    var isFullScreenLoading: Bool

    @Binding var isShowInbuiltAlert: Bool
    var inbuiltAlert: InbuiltAlert?
    var onTapAlertRetry: () -> Void

    @State private var submittedQuery = ""
    @State private var searchScope: SearchScope = .all

    private var searchQuery: String {
        searchField.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var suggestions: [String] {
        guard !searchQuery.isEmpty else { return [] }

        let recipes = trendingRecipesList.map(\.name)
        let chefs = popularChefsList.map(\.name)

        let candidates: [String]
        switch searchScope {
        case .all: candidates = recipes + chefs
        case .recipes: candidates = recipes
        case .chefs: candidates = chefs
        }

        var seen = Set<String>()
        return Array(
            candidates
                .filter { $0.localizedStandardContains(searchQuery) }
                .filter { seen.insert($0).inserted }
                .prefix(8)
        )
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                JustForYouSliderView(
                    recipes: justForYouList,
                    isLoading: isJustForYouLoading,
                    currentIndex: justForYouCurrentIndex,
                    onTap: onTapJustForYouItem,
                    onUpdateCurrentIndex: onUpdateJustForYouCurrentIndex
                )
                .padding(.top, 32)
                .padding(.bottom, 64)

                TrendingRecipesHome(
                    recipes: trendingRecipesList,
                    namespace: namespace,
                    onTapSeeAll: onTapSeeAllTrendingRecipes
                )

                NewRecipesSection(
                    recipes: newRecipesList,
                    namespace: namespace,
                    onTapSeeAll: {}
                )

                PopularChefsComponent(
                    chefs: popularChefsList,
                    isLoading: isPopularChefsLoading,
                    namespace: namespace,
                    onTapSeeAll: onTapSeeAllPopularChefs
                )
                .padding(.horizontal, Guidelines.horizontalPadding)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Recipe Picks")
        .navigationSubtitle("Discover best recipes")
        .navigationBarTitleDisplayMode(.large)
        .searchable(
            text: $searchField,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Recipes and chefs"
        )
        .searchScopes($searchScope, activation: .onSearchPresentation) {
            ForEach(SearchScope.allCases) { scope in
                Text(scope.title).tag(scope)
            }
        }
        .searchSuggestions {
            if searchQuery != submittedQuery {
                ForEach(suggestions, id: \.self) { suggestion in
                    Label(suggestion, systemImage: "magnifyingglass")
                        .searchCompletion(suggestion)
                }
            }
        }
        .onSubmit(of: .search) {
            submittedQuery = searchQuery
        }
        .onChange(of: searchField) {
            if searchQuery.isEmpty {
                submittedQuery = ""
                searchScope = .all
            }
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: onTapProfile) {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                        .foregroundStyle(.gray)
                }
                .accessibilityLabel("Profile")
            }
            .sharedBackgroundVisibility(.hidden)

            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onTapNotifications) {
                    Image(systemName: "bell.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                        .foregroundStyle(.gray)
                }
                .accessibilityLabel("Notifications")
                .badge(2)
            }
        }
        .refreshable {
            await onRefresh()
        }
        .overlay {
            if !submittedQuery.isEmpty {
                SearchResultsView(
                    query: submittedQuery,
                    scope: searchScope,
                    recipePage: $recipePage,
                    chefPage: $chefPage,
                    search: search,
                    onTapRecipe: onTapSearchRecipe,
                    onTapChef: onTapSearchChef
                )
            }
        }
        .task {
            await onRefresh()
        }
        .fullScreenProgressOverlay(isShowing: isFullScreenLoading)
        /*
        .alert(
            inbuiltAlert?.title ?? "",
            isPresented: $isShowInbuiltAlert,
            presenting: inbuiltAlert
        ) { _ in
            Button("Retry", action: onTapAlertRetry)
            Button("Cancel", role: .cancel) {}
        } message: { alert in
            Text(alert.message)
        }
        */
    }
}

#Preview {
    @Previewable @Namespace var namespace
    @Previewable @State var searchField = ""
    @Previewable @State var recipePage = 0
    @Previewable @State var chefPage = 0
    @Previewable @State var isShowInbuiltAlert = false

    NavigationStack {
        HomeContentView(
            justForYouList: HomeResponseModel.mockData?.data.justForYou ?? [], //RecipeModel.dummyList,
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

#Preview {
    HomeView()
        .environmentObject(Router())
        .environmentObject(TabRouter())
}
