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
    let columns1 = [GridItem(.flexible()), GridItem(.flexible())]
    var columns3: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 16), count: 2)
        
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    var columns2: [GridItem] {
        if dynamicTypeSize.isAccessibilitySize {
            return [GridItem(.flexible())]
        }
        
        if horizontalSizeClass == .regular { //iPad
            return [GridItem(.adaptive(minimum: 160), spacing: 16)]
        }
        
        return [GridItem(.adaptive(minimum: 160), spacing: 16)]
    }
    

    var columns: [GridItem] {
        let minimumWidth: CGFloat = dynamicTypeSize.isAccessibilitySize ? 360 : 160
        return [GridItem(.adaptive(minimum: minimumWidth), spacing: 16)]
    }
    let columns4 = Array( repeating: GridItem(.flexible(), spacing: 16, alignment: .top), count: 2)

    @StateObject var homeViewModel = HomeViewModel()
    @EnvironmentObject var router: Router
    @EnvironmentObject var tabRouter: TabRouter
    @Namespace private var namespace
    let horizontalMargins = 16.0

    var body: some View {
        NavigationView{
            HomeContentView(
                justForYouList: homeViewModel.justForYouList,
                isJustForYouLoading: homeViewModel.fetchHomeDataState == .isLoading,
                justForYouCurrentIndex: homeViewModel.currentIndex,
                onTapJustForYouItem: { recipe in
                    router.push(.recipedetails(recipe: recipe))
                },
                onUpdateJustForYouCurrentIndex: { currentIndex in
                    homeViewModel.currentIndex = currentIndex
                },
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
                onTapProfile: {
                    tabRouter.selectedTab = .profile
                },
                onTapNotifications: {
                    router.push(.notifications)
                },
                onRefreshable: {
                    Task {
                        await fetchHomeData()
                    }
                },
                onTask: {
                    Task{
                        await fetchHomeData()
                    }
                },
                isFullScreenLoading: homeViewModel.fetchHomeDataState == .isLoading,
                isShowInbuiltAlert: $homeViewModel.isShowInbuiltAlert,
                inbuiltAlert: homeViewModel.inbuiltAlert,
                onTapAlertRetry: {
                    Task { await fetchHomeData() }
                }
            )
        }
    }

    func fetchHomeData() async {
        await homeViewModel.fetchHomeData(
            onSuccess: { _ in

            },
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
    
    var onTapProfile: () -> Void
    var onTapNotifications: () -> Void
    var onRefreshable: () -> Void
    var onTask: () -> Void
    var isFullScreenLoading: Bool
    
    @Binding var isShowInbuiltAlert: Bool
    var inbuiltAlert: InbuiltAlert?
    var onTapAlertRetry: () -> Void
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                
                JustForYouSliderView(
                    recipes: justForYouList,
                    isLoading: isJustForYouLoading,
                    currentIndex: justForYouCurrentIndex,
                    onTap: { recipe in
                        onTapJustForYouItem(recipe)
                    },
                    onUpdateCurrentIndex: { currentIndex in
                        onUpdateJustForYouCurrentIndex(currentIndex)
                    }
                )
                .padding(.bottom, 32)
                
                TrendingRecipesHome(
                    recipes: trendingRecipesList,
                    namespace: namespace,
                    onTapSeeAll: {
                        onTapSeeAllTrendingRecipes()
                    }
                )
               
                NewRecipesSection(
                    recipes: newRecipesList,
                    namespace: namespace,
                    onTapSeeAll: {

                    }
                )
                
                PopularChefsComponent(
                    chefs: popularChefsList,
                    isLoading: isPopularChefsLoading,
                    namespace: namespace,
                    onTapSeeAll: {
                        onTapSeeAllPopularChefs()
                    }
                )
                .padding(.horizontal, Guidelines.horizontalPadding)

            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Recipe Picks")
        .navigationSubtitle("Discover best recipes")
        .searchable(
            text: $searchField,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search recipes"
        )
        .scrollEdgeEffectStyle(.soft, for: .top)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Dismiss") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil,
                        from: nil,
                        for: nil
                    )
                }
            }
            
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    onTapProfile()
                } label: {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                        .foregroundColor(Color.gray)
                    
                }
                .accessibilityLabel("Profile")
            }
            .sharedBackgroundVisibility(.hidden)
            
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    onTapNotifications()
                } label: {
                    Image(systemName: "bell.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                        .foregroundColor(Color.gray)
                }
                .accessibilityLabel("Notifications")
                .badge(2)
            }
            
        }
        .refreshable {
            onRefreshable()
        }
        .task {
            onTask()
        }
        .fullScreenProgressOverlay(isShowing: isFullScreenLoading)
        .alert(isPresented: $isShowInbuiltAlert) {
            Alert(
                title: Text(inbuiltAlert?.title ?? ""),
                message: Text(inbuiltAlert?.message ?? ""),
                primaryButton: .default(Text("Retry")) {
                    onTapAlertRetry()
                },
                secondaryButton: .cancel()
            )
        }
        /*
        .overlay {
            HomeSearchOverlay(
                searchField: $homeViewModel.searchField,
                isShowSearchResults: .constant(!homeViewModel.searchField.isEmpty),
                recipePage: $homeViewModel.recipePage,
                chefPage: $homeViewModel.chefPage,
                isLoading: homeViewModel.searchState == .isLoading,
                onSearchTextChange: { _ in
                    Task {
                        await homeViewModel.searchAll(
                            searchText: homeViewModel.searchField,
                            onSuccess: { searchResponseModel in
                                homeViewModel.searchRecipes = searchResponseModel.recipes
                                homeViewModel.searchChefs = searchResponseModel.chefs
                            },
                            onFailure: { _ in
                                
                            }
                        )
                    }
                },
                recipes: homeViewModel.searchRecipes,
                chefs: homeViewModel.searchChefs,
                onTapRecipe: { recipe in
                    router.push(.recipedetails(recipe: recipe))
                },
                onTapChef: { chef in
                    router.push(.chefdetails(chef: chef))
                }
            )
            .ignoresSafeArea()
            .frame(maxWidth: .infinity)
        }
        */
    }
}


#Preview {
    HomeView()
        .environmentObject(Router())
        .environmentObject(TabRouter())

}
