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
        Form{
            
           

            Text("Please enter your email address to receive password reset instructions.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            BorderedInputField(
                text: $email,
                placeholder: "myemail@gmail.com",
                description: "Email",
                error: resetEmailErrors["resetEmail"] ?? "",
                keyboardType: .emailAddress,
                onTextChange: { newEmail in
                    onEmailChange(newEmail)
                }
            )

            HStack {
                CustomButton(
                    buttonName: "Cancel",
                    backgroundColor: Color.clear,
                    buttonNameColor: Color.theme.primaryColor,
                    onTap: onDismiss
                )

                CustomButton(
                    buttonName: "Submit",
                    borderColor: Color.clear,
                    isDisabled: !isEmailValid,
                    isLoading: isLoading,
                    onTap: onSubmit
                )
            }

            Spacer()
        }
        .customToolbar(
            title: "Reset Password",
            onTapBack: {
                
            }
        )
//        .overlay {
//            CustomPushNotificationView(
//                data: popNotificationData,
//                isPresented: $isPopNotificationPresented
//            )
//        }
    }
}

#Preview {
    NavigationStack{
        ResetPasswordSheet(
            email: .constant(""),
            resetEmailErrors: [:],
            popNotificationData: PopNotificationData(
                title: "Success",
                message: "You have been authentication successfully using Google.",
                type: .success
            ),
            isPopNotificationPresented: .constant(true),
            isEmailValid: false,
            isLoading: false,
            onEmailChange: { _ in

            },
            onDismiss: {

            },
            onSubmit: {

            }
        )
    }
}
