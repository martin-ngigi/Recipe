/*
* Created by Martin Wainaina on 13/09/2026
*
* Feel free to contribute.
*/

//
//  HomeSearchOverlay.swift
//  Recipe
//
//  Created by Hummingbird on 27/07/2025.
//

import SwiftUI

import SwiftUI

enum SearchScope: CaseIterable, Identifiable {
    case all, recipes, chefs

    var id: Self { self }

    var title: String {
        switch self {
        case .all: "All"
        case .recipes: "Recipes"
        case .chefs: "Chefs"
        }
    }
}

enum SearchOutcome {
    case success(recipes: [RecipeModel], chefs: [UserModel])
    case failure(String)
}

struct SearchResultsView: View {
    let query: String
    let scope: SearchScope
    @Binding var recipePage: Int
    @Binding var chefPage: Int
    let search: (String) async -> SearchOutcome
    let onTapRecipe: (RecipeModel) -> Void
    let onTapChef: (UserModel) -> Void

    private enum Phase {
        case loading
        case loaded(recipes: [RecipeModel], chefs: [UserModel])
        case failed(String)
    }

    private struct Request: Equatable {
        var query: String
        var attempt: Int
    }

    @State private var phase: Phase = .loading
    @State private var attempt = 0

    var body: some View {
        Group {
            switch phase {
            case .loading:
                ProgressView("Searching…")

            case .failed(let message):
                ContentUnavailableView {
                    Label("Search Unavailable", systemImage: "exclamationmark.magnifyingglass")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try Again") { attempt += 1 }
                        .buttonStyle(.bordered)
                }

            case .loaded(let allRecipes, let allChefs):
                let recipes = scope == .chefs ? [] : allRecipes
                let chefs = scope == .recipes ? [] : allChefs

                if recipes.isEmpty && chefs.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    ScrollView {
                        SearchOverlayView(
                            recipePage: $recipePage,
                            chefPage: $chefPage,
                            recipes: recipes,
                            chefs: chefs,
                            onTapRecipe: onTapRecipe,
                            onTapChef: onTapChef
                        )
                        .padding(.horizontal, Guidelines.horizontalPadding)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .task(id: Request(query: query, attempt: attempt)) {
            phase = .loading
            let outcome = await search(query)

            // Never let a stale response replace results for a newer query.
            guard !Task.isCancelled else { return }

            switch outcome {
            case .success(let recipes, let chefs):
                phase = .loaded(recipes: recipes, chefs: chefs)
            case .failure(let message):
                phase = .failed(message)
            }
        }
    }
}

/*
#Preview {
    HomeSearchOverlay(
        searchField: .constant(""),
        isShowSearchResults: .constant(true),
        recipePage: .constant(0),
        chefPage: .constant(0),
        isLoading: false,
        onSearchTextChange: { _ in

        },
        recipes: HomeResponseModel.mockData?.data.trendingRecipes ?? [],
        chefs: HomeResponseModel.mockData?.data.popularChefs ?? [],
        onTapRecipe: { _ in

        },
        onTapChef: { _ in

        }
    )
}
*/
