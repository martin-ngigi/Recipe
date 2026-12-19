/*
* Created by Martin Wainaina on 26/08/2026
*
* Feel free to contribute.
*/

//
//  ChefDetailsView.swift
//  Recipe
//
//  Created by Hummingbird on 04/07/2025.
//

import SwiftUI

struct ChefDetailsView: View {
    @StateObject var chefViewModel = ChefViewModel()
    @StateObject var rateViewModel = RateViewModel()
    @StateObject var loginViewModel = LoginViewModel()
    var chef: UserModel?
    var user: UserModel?
    @EnvironmentObject var tabRouter: TabRouter
    @EnvironmentObject var router: Router
    private let collapsedRecipeCount = 3
    @ScaledMetric(relativeTo: .callout) private var statNumberSize: CGFloat = 58
    
    private var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    private var recipesList: [RecipeModel] {
        chefViewModel.chef?.recipesList ?? []
    }

    private var ratings: [AllRatingModel] {
        chefViewModel.chef?.allRates ?? []
    }

    private var averageRating: Double {
        Double(chefViewModel.chef?.rate?.ratingFormatted ?? "") ?? 0
    }

    var body: some View {
        List {
            
            Section {
                VStack(spacing: 16) {
                    Button {
                        withAnimation(.spring()) {
                            chefViewModel.updateIsShowChefImageOverlay(value: true)
                        }
                    } label: {
                        CustomImageView(
                            url: chef?.avatarName ?? "",
                            width: 120,
                            height: 120
                        )
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(.separator, lineWidth: 1))
                        .shadow(color: .black.opacity(0.12), radius: 12, y: 6)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("View chef photo")

                    VStack(spacing: 2) {
                        Text(chefViewModel.chef?.name ?? "")
                            .font(.title.bold())
                            .multilineTextAlignment(.center)

                        Text(chefViewModel.chef?.email ?? "")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 8) {
                        StarRatingView(rating: averageRating)

                        Text(chefViewModel.chef?.rate?.ratingFormatted ?? "0.0")
                            .font(.subheadline.weight(.semibold))

                        Text("(\(ratings.count))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(
                        "Rated \(chefViewModel.chef?.rate?.ratingFormatted ?? "0.0") out of 5, \(ratings.count) reviews"
                    )
                    
                    CustomButton(
                        buttonName: "Rate this chef",
                        leadingIcon: "star.bubble",
                        onTap: {
                            onTapRateMe()
                        }
                    )
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            
            Section {
                HStack(spacing: 16) {
                    statTile(icon: "fork.knife", value: "\(recipesList.count)", label: "Recipes")
                    statTile(icon: "star.bubble", value: "\(ratings.count)", label: "Reviews")
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if !recipesList.isEmpty {
                
                Section("Most Liked (\(recipesList.count))") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 8) {
                            ForEach(recipesList, id: \.recipeId) { recipe in
                                MostLikedRecipesCard(recipe: recipe)
                                    .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                        content
                                            .scaleEffect(1.0 - 0.1 * abs(phase.value))
                                            .opacity(1.0 - 0.3 * abs(phase.value))
                                    }
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .contentMargins(.horizontal, 16, for: .scrollContent)
                    .scrollTargetBehavior(.viewAligned)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                
                Section("All Recipes \(recipesList.count)") {
                    let visibleCount = chefViewModel.isShowAllRecipeItems
                        ? recipesList.count
                        : min(recipesList.count, collapsedRecipeCount)
                    
                    ForEach(Array(recipesList.prefix(visibleCount).enumerated()), id: \.offset) { _, recipe in
                        RecipeCard(
                            recipe: recipe,
                            background: Color.clear,
                            onTap: { _ in
                            }
                        )
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)

                    if recipesList.count > collapsedRecipeCount {
                        Button {
                            withAnimation(.spring()) {
                                chefViewModel.isShowAllRecipeItems.toggle()
                            }
                        } label: {
                            HStack {
                                Text(
                                    chefViewModel.isShowAllRecipeItems
                                        ? "Show Less"
                                        : "Show \(recipesList.count - collapsedRecipeCount) More"
                                )
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .rotationEffect(.degrees(chefViewModel.isShowAllRecipeItems ? 180 : 0))
                                    .imageScale(.small)
                            }
                        }
                    }
                }
            }

            Section ("Ratings & Reviews \(ratings.count)"){
                if ratings.isEmpty {
                    ContentUnavailableView(
                        "No Reviews Yet",
                        systemImage: "star.bubble",
                        description: Text("Be the first to rate this chef.")
                    )
                    .listRowBackground(Color.clear)
                }
                else {
                    ForEach(Array(ratings.enumerated()), id: \.offset) { _, rating in
                        reviewRow(rating)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .tint(Color.theme.primaryColor)
        .sensoryFeedback(.selection, trigger: chefViewModel.isShowAllRecipeItems)
        .task {
            await onViewAppear()
        }
        .overlay {
            Group {
                if chefViewModel.isShowRating {
                    RatingView(
                        rating: $chefViewModel.rating,
                        comment: $chefViewModel.comment,
                        onDismiss: {
                            chefViewModel.isShowRating = false
                        },
                        onSubmit: { rate, comment in
                            Task { await createUpdateRate(rate: rate, comment: comment) }
                        }
                    )
                }
                else if chefViewModel.isShowAlertDialog {
                    CustomAlertDialog(
                        isPresented: $chefViewModel.isShowAlertDialog,
                        title: chefViewModel.dialogEntity.title,
                        text: chefViewModel.dialogEntity.message,
                        confirmButtonText: chefViewModel.dialogEntity.confirmButtonText,
                        dismissButtonText: chefViewModel.dialogEntity.dismissButtonText,
                        imageName: chefViewModel.dialogEntity.icon,
                        onDismiss: {
                            chefViewModel.dialogEntity.onDismiss?()
                        },
                        onConfirmation: {
                            chefViewModel.dialogEntity.onConfirm?()
                        }
                    )
                }
                else if chefViewModel.isShowChefImageOverlay {
                    ImageOverlay(
                        image: chef?.avatarName ?? "",
                        imageWidth: .infinity,
                        imageHeight: 300,
                        onDismiss: {
                            chefViewModel.updateIsShowChefImageOverlay(value: false)
                        }
                    )
                }
            }
        }
    }

    private func statTile(icon: String, value: String, label: String) -> some View {
        HStack(alignment: .lastTextBaseline, spacing: 8) {
            Text(value)
                .font(.system(size: statNumberSize, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: icon)
                    .font(.callout)

                Text(label)
                    .font(.callout)
            }
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .bottomLeading)
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: Guidelines.cornerRadius, style: .continuous)
        )
    }

    private func reviewRow(_ rating: AllRatingModel) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(String(rating.rater.name.prefix(1)).uppercased())
                .font(.headline)
                .foregroundStyle(Color.theme.primaryColor)
                .frame(width: 40, height: 40)
                .background(Color.theme.primaryColor.opacity(0.15), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(rating.rater.name)
                    .font(.headline)

                StarRatingView(rating: Double(rating.rating))

                Text(rating.comment)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }


    func onTapRateMe() {
        if chefViewModel.user != nil {
            chefViewModel.isShowRating = true
        }
        else {
            chefViewModel.updateIsShowAlertDialog(value: true)
            chefViewModel.updateDialogEntity(
                value: DialogEntity(
                    title: "Login Required",
                    message: "You need to login to rate a chef. Do you want to login now?",
                    icon: "",
                    confirmButtonText: "Proceed",
                    dismissButtonText: "Cancel",
                    onConfirm: {
                        chefViewModel.updateIsShowAlertDialog(value: false)
                        router.popToRoot()
                        tabRouter.selectedTab = .profile
                    },
                    onDismiss: {
                        chefViewModel.updateIsShowAlertDialog(value: false)
                    }
                )
            )
        }
    }

    func onViewAppear() async {
        let user = loginViewModel.fetchUserFromLocalStorage()
        chefViewModel.updateUser(user: user)

        if chefViewModel.chef == nil {
            chefViewModel.updateChef(chef: chef)
        }
        guard !isPreview else { return }

        await chefViewModel.fetchChefByID(
            chefId: chef?.openID ?? "",
            onSuccess: { chefViewModel.updateChef(chef: $0) },
            onFailure: { _ in
                // Keep the seeded chef instead of wiping the screen
                if chefViewModel.chef == nil { chefViewModel.updateChef(chef: nil) }
            }
        )
    }

    func createUpdateRate(rate: Int, comment: String) async {
        await rateViewModel.createUpdateRate(
            createRateRequestModel: CreateRateRequestModel(
                raterID: user?.openID ?? "",
                rateeID: chef?.openID ?? "",
                rating: rate,
                comment: comment
            ),
            onSuccess: { createRateResponseModel in
                chefViewModel.isShowRating = false
                chefViewModel.chef?.allRates = createRateResponseModel.data.ratings
                chefViewModel.chef?.rate = createRateResponseModel.data.totalRate
            },
            onFailure: { error in
                chefViewModel.isShowRating = false
                chefViewModel.updateIsShowAlertDialog(value: true)
                chefViewModel.updateDialogEntity(
                    value: DialogEntity(
                        title: "Error occurred",
                        message: error,
                        icon: "",
                        confirmButtonText: "",
                        dismissButtonText: "Okay",
                        onConfirm: {
                            chefViewModel.updateIsShowAlertDialog(value: false)
                        },
                        onDismiss: {
                            chefViewModel.updateIsShowAlertDialog(value: false)
                        }
                    )
                )
            }
        )
    }
}

// MARK: - Star rating

/// Five SF Symbol stars (full, half or empty) for a 0...5 rating.
private struct StarRatingView: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { index in
                Image(systemName: symbol(for: index))
                    .foregroundStyle(.orange)
            }
        }
        .font(.caption)
        .accessibilityHidden(true)
    }

    private func symbol(for index: Int) -> String {
        let value = rating - Double(index - 1)
        if value >= 0.75 { return "star.fill" }
        if value >= 0.25 { return "star.leadinghalf.filled" }
        return "star"
    }
}

#Preview {
    let chef = UserModel.dummyChefResoinse?.data
    NavigationStack {
        ChefDetailsView(chef: chef)
            .environmentObject(Router())
            .environmentObject(TabRouter())
    }
}
