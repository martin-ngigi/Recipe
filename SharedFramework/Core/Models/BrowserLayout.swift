/*
* Created by Martin Wainaina on 29/11/2026
*
* Feel free to contribute.
*/

//
//  BrowserLayout.swift
//  Recipe
//
//  Created by RAFIKI on 27/11/2026.
//

import Foundation

enum BrowserLayout: String, Identifiable, CaseIterable {
    case grid
    case list

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .grid: return "Gallery"
        case .list: return "List"
        }
    }

    var imageName: String {
        switch self {
        case .grid: return "square.grid.2x2"
        case .list: return "list.bullet"
        }
    }
}
