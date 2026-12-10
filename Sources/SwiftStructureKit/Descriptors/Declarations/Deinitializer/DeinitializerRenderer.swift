//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum DeinitializerRenderer {
    static func render(_ descriptor: DeinitializerDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.render(descriptor.comment, to: &writer)

        writer.writeLine { writer in
            writer.write("deinit")
            writer.block(descriptor.body)
        }
    }
}
