/*
* Created by Martin Wainaina on 08/11/2026
*
* Feel free to contribute.
*/

//
//  FormFieldRow.swift
//  Recipe
//

import SwiftUI


struct FormFieldRow: View {
    enum Kind { case text, secure }

    let kind: Kind
    @Binding var text: String
    var title: LocalizedStringKey
    var placeholder: LocalizedStringKey
    var systemImage: String? = nil
    var errorMessage: String = ""
    var isFocused: Bool = false
    var isRevealed: Bool = false
    var tint: Color = Color.theme.primaryColor
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil
    var autocapitalization: TextInputAutocapitalization = .never
    var submitLabel: SubmitLabel = .next
    var hasClearButton: Bool = true
    var onSubmit: () -> Void = {}
    var onToggleReveal: () -> Void = {}
    var onTextChange: (String) -> Void = { _ in }

    private var hasError: Bool { !errorMessage.isEmpty }

    var body: some View {
        HStack(spacing: 16) {
            
            if let systemImage {
                Image(systemName: systemImage)
                    .imageScale(.medium)
                    .accessibilityHidden(true)
            }

            Group{
                switch kind {
                case .text:
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(autocapitalization)
                        .autocorrectionDisabled()
                case .secure:
                    if isRevealed {
                        TextField(placeholder, text: $text)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    else {
                        SecureField(placeholder, text: $text)
                    }
                }
            }
            .font(.body)
            .keyboardType(keyboardType)
            .textContentType(textContentType)
            .submitLabel(submitLabel)
            .onSubmit(onSubmit)
            .accessibilityLabel(Text(title))
            .accessibilityHint(errorMessage)

            Group{
                switch kind {
                case .text:
                    if hasClearButton && isFocused && !text.isEmpty {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                            .contentShape(Rectangle())
                            .tappableArea(onTap: {text = ""})
                            .accessibilityLabel("Clear text")
                    }
                case .secure:
                    Image(systemName: isRevealed ? "eye" : "eye.slash")
                        .contentTransition(.symbolEffect(.replace))
                        .foregroundStyle(.secondary)
                        .contentShape(Rectangle())
                        .tappableArea(onTap: onToggleReveal)
                        .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
                }
            }
        }
        .onChange(of: text) { _, newValue in
            onTextChange(newValue)
        }
    }
}

struct FormErrorLabel: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.circle.fill")
            .font(.footnote)
            .foregroundStyle(Color.red)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    List {
        Section {
            FormFieldRow(
                kind: .text,
                text: .constant("martin@"),
                title: "Email",
                placeholder: "Email or username",
                systemImage: "envelope.fill",
                errorMessage: "Enter a valid email address",
                keyboardType: .emailAddress
            )
            FormFieldRow(
                kind: .secure,
                text: .constant("secret"),
                title: "Password",
                placeholder: "Password",
                systemImage: "lock.fill",
                textContentType: .password
            )
        } footer: {
            FormErrorLabel(message: "Enter a valid email address")
        }
    }
}
