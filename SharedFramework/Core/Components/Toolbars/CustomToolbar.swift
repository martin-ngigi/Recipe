/*
* Created by Martin Wainaina on 29/07/2026
*
* Feel free to contribute.
*/

//
//  CustomToolbar.swift
//  Recipe
//
//  Created by Martin on 04/04/2025.
//

import SwiftUI

struct ToolbarMenuItem {
    let title: String
    let systemImage: String?
    let action: () -> Void

    init(title: String, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }
}

struct ToolbarBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content
                .toolbarBackground(.hidden, for: .navigationBar)
        }
        else {
            content
        }
    }
}


struct CustomToolbar: ViewModifier {
    let title: String
    let backIcon: String
    let backName: String
    let dismissIcon: String
    let dismissName: String
    let confirmIcon: String
    let isConfirmDisabled: Bool
    let isConfirmLoading: Bool
    let isDismissLoading: Bool
    let displayMode: NavigationBarItem.TitleDisplayMode
    let menuItems: [ToolbarMenuItem]
    let onTapBack: () -> Void
    let dismissAction: () -> Void
    let confirmAction: () -> Void


    @ViewBuilder
    private var backButton: some View {
        if !backIcon.isEmpty {
            Button(action: onTapBack) {
                Image(systemName: backIcon)
                    .imageScale(.large)
                    .contentShape(Rectangle())
            }
        }
        else if !backName.isEmpty {
            Button(backName, action: onTapBack)
        }
    }

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(displayMode)
            .modifier(ToolbarBackgroundModifier())
            .toolbar {

                ToolbarItem(placement: .topBarLeading) {
                    backButton
                }
                // .sharedBackgroundVisibility(.hidden)

                ToolbarSpacer(.fixed)

                ToolbarItem {

                    if !menuItems.isEmpty {
                        Menu {
                            ForEach(Array(menuItems.enumerated()), id: \.offset) { _, item in
                                Button(action: item.action) {
                                    if let systemImage = item.systemImage {
                                        Label(item.title, systemImage: systemImage)
                                    }
                                    else {
                                        Text(item.title)
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .imageScale(.large)
                                .contentShape(Rectangle())
                        }
                    }
                }

                ToolbarSpacer(.fixed)
 
                ToolbarItem {
                    if !dismissIcon.isEmpty {
                        if isDismissLoading {
                            ProgressView()
                        }
                        else {
                            Button(action: dismissAction) {
                                Image(systemName: dismissIcon)
                                    .imageScale(.large)
                                    .contentShape(Rectangle())
                            }
                        }
                    }
                    else if !dismissName.isEmpty {
                        if isDismissLoading {
                            ProgressView()
                        }
                        else {
                            Button(dismissName, action: dismissAction)
                        }
                    }
                    else if !confirmIcon.isEmpty {
                        if isConfirmLoading{
                            ProgressView()
                        }
                        else {
                            Button("", systemImage: confirmIcon, role: .confirm) {
                                confirmAction()
                            }
                            .tint(Color.theme.primaryColor)
                            .disabled(isConfirmDisabled)
                        }
                    }
                }
                // .sharedBackgroundVisibility(.hidden)

                ToolbarItemGroup(placement: .keyboard) {

                    Spacer()

                    Button {
                        UIApplication.shared.sendAction(
                            #selector(UIResponder.resignFirstResponder),
                            to: nil,
                            from: nil,
                            for: nil
                        )
                    } label: {
                        Text("Done")
                            .foregroundColor(Color.theme.primaryColor)
                    }
                    .buttonStyle(.plain)
                }

            }
            .customScrollEdgeEffectStyle()
    }
}


extension View {
    
    func customToolbar(
        title: String,
        backIcon: String = "",
        backName: String = "",
        dismissIcon: String = "",
        dismissName: String = "",
        confirmIcon: String = "",
        isConfirmDisabled: Bool = false,
        isDismissLoading: Bool = false,
        isConfirmLoading: Bool = false,
        displayMode: NavigationBarItem.TitleDisplayMode = .large,
        menuItems: [ToolbarMenuItem] = [],
        onTapBack: @escaping () -> Void = {},
        dismissAction: @escaping () -> Void = {},
        confirmAction: @escaping () -> Void = {},
    ) -> some View {
        self.modifier(
            CustomToolbar(
                title: title,
                backIcon: backIcon,
                backName: backName,
                dismissIcon: dismissIcon,
                dismissName: dismissName,
                confirmIcon: confirmIcon,
                isConfirmDisabled: isConfirmDisabled,
                isConfirmLoading: isConfirmLoading,
                isDismissLoading: isDismissLoading,
                displayMode: displayMode,
                menuItems: menuItems,
                onTapBack: onTapBack,
                dismissAction: dismissAction,
                confirmAction: confirmAction
            )
        )
    }

}

#Preview {
    NavigationView {
        VStack {}
            .customToolbar(title: "Title")
    }
}

#Preview ("With Names"){
    NavigationStack{
        VStack{}
            .customToolbar(
                title: "Steve Jobs",
                backName: "Cancel",
                dismissName: "Edit",
                isDismissLoading: false
            )
    }
}

#Preview("Menu") {
    NavigationStack {
        List {
            
        }
        .customToolbar(
            title: "List",
            menuItems: [
                ToolbarMenuItem(
                    title: BrowserLayout.list.title,
                    systemImage: BrowserLayout.list.imageName,
                    action: {

                    }
                ),

                ToolbarMenuItem(
                    title: BrowserLayout.grid.title,
                    systemImage: BrowserLayout.grid.imageName,
                    action: {

                    }
                )
            ]
        )
    }
}

#Preview("Confirmation") {
    NavigationStack {
        List {
 

        }
        .customToolbar(
            title: "Steve",
            backIcon: "xmark",
            dismissIcon: "",
            confirmIcon: "checkmark",
            isConfirmDisabled: false,
            isConfirmLoading: false,
            displayMode: .inline,
            onTapBack: {
                
            },
            dismissAction: {

            },
            confirmAction: {

            }
        )
    }
}

