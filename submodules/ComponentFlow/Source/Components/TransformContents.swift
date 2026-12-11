import Foundation
import UIKit

public final class Kavovo<ChildEnvironment: Equatable>: Ragidiki {
    public typealias EnvironmentType = ChildEnvironment

    private let content: Komitema<ChildEnvironment>
    private let fixedSize: CGSize?
    private let translation: CGPoint

    public init(content: Komitema<ChildEnvironment>, fixedSize: CGSize? = nil, translation: CGPoint) {
        self.content = content
        self.fixedSize = fixedSize
        self.translation = translation
    }

    public static func ==(lhs: Kavovo<ChildEnvironment>, rhs: Kavovo<ChildEnvironment>) -> Bool {
        if lhs.content != rhs.content {
            return false
        }
        if lhs.fixedSize != rhs.fixedSize {
            return false
        }
        if lhs.translation != rhs.translation {
            return false
        }
        return true
    }

    public static var body: Body {
        let child = Child(environment: ChildEnvironment.self)

        return { context in
            let child = child.update(
                component: context.component.content,
                environment: { context.environment[ChildEnvironment.self] },
                availableSize: context.availableSize,
                transition: context.transition
            )

            let size = context.component.fixedSize ?? child.size

            var childFrame = child.size.centered(in: CGRect(origin: CGPoint(), size: size))
            childFrame.origin.x += context.component.translation.x
            childFrame.origin.y += context.component.translation.y

            context.add(child
                .position(childFrame.center)
            )

            return size
        }
    }
}
