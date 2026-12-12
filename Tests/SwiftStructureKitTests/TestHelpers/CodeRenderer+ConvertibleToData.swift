//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Foundation
import SwiftStructureKit
import SwiftStructureKitTestSupport

extension CodeRenderer: ConvertibleToData {
    public func convertToData() -> Data {
        self.data()
    }
}
