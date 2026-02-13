//
//  Extensions.swift
//  DF860w1
//

import Foundation

extension Optional where Wrapped == String {
    var isEmptyOrNil: Bool {
        self?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
    }
}
