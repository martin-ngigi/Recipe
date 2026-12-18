/*
* Created by Martin Wainaina on 16/08/2026
*
* Feel free to contribute.
*/

//
//  RatingView.swift
//  Recipe
//
//  Created by Hummingbird on 23/07/2025.
//

import SwiftUI

import SwiftUI

struct RatingView: View {
    @Binding var rating: Int
    @Binding var comment: String
    var onDismiss: () -> Void
    var onSubmit: (Int, String) -> Void

    @FocusState private var isCommentFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var trimmedComment: String {
        comment.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSubmit: Bool {
        rating > 0 && !trimmedComment.isEmpty
    }

    private var ratingLabel: String {
        switch rating {
        case 1: "Poor"
        case 2: "Fair"
        case 3: "Good"
        case 4: "Very Good"
        case 5: "Excellent"
        default: "Tap a star to rate"
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture {
                    if isCommentFocused {
                        isCommentFocused = false
                    } else {
                        onDismiss()
                    }
                }
                .accessibilityHidden(true)

            ViewThatFits(in: .vertical) {
                card
                ScrollView {
                    card
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(maxWidth: 400)
            .padding(20)
        }
        .tint(Color.theme.primaryColor)
        .sensoryFeedback(.selection, trigger: rating)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onDismiss)
    }

    private var card: some View {
        
        VStack(alignment: .leading, spacing: 32) {

            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text("Rate Your Experience")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)

                Text("Your feedback helps us make Recipe better.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 4) {
                    ForEach(1...5, id: \.self) { index in
                        Button {
                            isCommentFocused = false
                            withAnimation(reduceMotion ? nil : .snappy) {
                                rating = index
                            }
                        } label: {
                            Image(systemName: index <= rating ? "star.fill" : "star")
                                .font(.title)
                                .foregroundStyle(
                                    index <= rating
                                        ? AnyShapeStyle(Color.yellow)
                                        : AnyShapeStyle(.tertiary)
                                )
                                .contentTransition(.symbolEffect(.replace))
                                .frame(minWidth: 48, minHeight: 48)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)

                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Rating")
                .accessibilityValue(rating == 0 ? "Not rated" : "\(rating) of 5 stars, \(ratingLabel)")
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: rating = min(rating + 1, 5)
                    case .decrement: rating = max(rating - 1, 1)
                    @unknown default: break
                    }
                }

                Text(ratingLabel)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
                    .contentTransition(.opacity)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)

            TextField("Tell us what you think…", text: $comment, axis: .vertical)
                .font(.body)
                .lineLimit(4...6)
                .focused($isCommentFocused)
                .padding(14)
                .background(
                    Color(.tertiarySystemFill),
                    in: .rect(cornerRadius: Guidelines.cornerRadius)
                )
                .accessibilityLabel("Comment")
            
            actions
        }
        .padding(24)
        .background(.regularMaterial, in: .rect(cornerRadius: Guidelines.cornerRadius))
        .shadow(color: .black.opacity(0.12), radius: 24, y: 8)
    }

    private var actions: some View {
        HStack(spacing: 16) {
            Button(role: .cancel) {
                isCommentFocused = false
                onDismiss()
            } label: {
                Text("Cancel")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)

            Button {
                isCommentFocused = false
                onSubmit(rating, trimmedComment)
            } label: {
                Text("Submit")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .disabled(!canSubmit)
        }
        .buttonBorderShape(.capsule)
        .controlSize(.large)
    }
}

#Preview {
    @Previewable @State var rating = 0
    @Previewable @State var comment = ""

    RatingView(
        rating: $rating,
        comment: $comment,
        onDismiss: {},
        onSubmit: { _, _ in }
    )
}
