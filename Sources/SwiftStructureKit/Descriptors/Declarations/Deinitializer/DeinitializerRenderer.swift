//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum DeinitializerRenderer {
    static func render(_ descriptor: DeinitializerDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.render(descriptor.comment, to: &writer)

        writer.writeLine { line in
            line.token("deinit")
            line.block(descriptor.body)
        }
    }
}
