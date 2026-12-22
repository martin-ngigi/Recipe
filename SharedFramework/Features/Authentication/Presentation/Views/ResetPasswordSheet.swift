/*
* Created by Martin Wainaina on 06/09/2026
*
* Feel free to contribute.
*/

//
//  ResetPasswordSheet.swift
//  Recipe
//
//  Created by Hummingbird on 07/09/2025.
//

import SwiftUI

struct ResetPasswordSheet: View {
    @Binding var email: String
    var resetEmailErrors: [String: String]
    var popNotificationData: PopNotificationData?
    @Binding var isPopNotificationPresented: Bool
    var isEmailValid: Bool
    var isLoading: Bool
    var onEmailChange: (String) -> Void
    var onDismiss: () -> Void
    var onSubmit: () -> Void

    var body: some View {
        NavigationStack{
            Form{
                Section{
                    FormFieldRow(
                        kind: .text,
                        text: $email,
                        title: "Username or email",
                        placeholder: "Email",
                        systemImage: "envelope.fill",
                        errorMessage: resetEmailErrors["resetEmail"] ?? "",
                        isFocused: true,
                        keyboardType: .emailAddress,
                        textContentType: .username,
                        submitLabel: .next,
                        onSubmit: {
                            if isEmailValid{
                                onSubmit()
                            }
                        },
                        onTextChange: { newEmail in
                            onEmailChange(newEmail)
                        }
                    )
                } footer: {
                    Text("Please enter your email address to receive password reset instructions.")
                }

            }
            .customToolbar(
                title: "Reset Password",
                backIcon: "xmark",
                confirmIcon: "checkmark",
                isConfirmDisabled: !isEmailValid,
                isConfirmLoading: isLoading,
                onTapBack: {
                    
                },
                dismissAction: {
                    onDismiss()
                },
                confirmAction: {
                    onSubmit()
                }
            )
            .overlay {
                CustomPushNotificationView(
                    data: popNotificationData,
                    isPresented: $isPopNotificationPresented
                )
            }
        }
    }
}

#Preview {
    ResetPasswordSheet(
        email: .constant(""),
        resetEmailErrors: [:],
        popNotificationData: PopNotificationData(
            title: "Success",
            message: "You have been authentication successfully using Google.",
            type: .success
        ),
        isPopNotificationPresented: .constant(false),
        isEmailValid: true,
        isLoading: false,
        onEmailChange: { _ in

        },
        onDismiss: {

        },
        onSubmit: {

        }
    )
}
