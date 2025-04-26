//
//  ArrayExtensions.swift
//  EasyStride
//
//  Created by Zlanny on 4/16/25.
//

import Foundation
// MARK: - Safe Index Extension
extension Array {
    /// Safely retrieves the element at the specified index.
    ///
    /// - Parameter index: The index to access.
    /// - Returns: The element at the specified index, or `nil` if the index is out of bounds.
    subscript(safeIndex index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
