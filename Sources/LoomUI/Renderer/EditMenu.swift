import Foundation
import LoomCore
import LoomGeometry

struct EditMenu {
    final class Panel {
        var close: (() -> Void)?
    }

    typealias Command = LoomEditCommand

    struct Misspelling {
        let range: Range<Int>
        let word: String
        let guesses: [String]

        var commands: [Command] { (guesses.isEmpty ? [.noGuesses] : guesses.map(Command.guess)) + [.ignoreSpelling, .learnSpelling] }
    }

    let panel = Panel()
    var commands = Command.editing
    var enabled: Set<Command> = []
    var misspelling: Misspelling?
    var copied: String?
    weak var owner: Screen?

    func rows(_ localized: (String) -> String?) -> [Value] {
        commands.enumerated().flatMap { index, command -> [Value] in
            let row = Value.record(["id": .int(index), "title": .string(command.title(localized)), "enabled": .bool(enabled.contains(command)), "full": true])
            return command.opensGroup && index > 0 ? [.record(["separator": true]), row] : [row]
        }
    }
}

extension Screen {
    var top: Screen { enclosing?.top ?? self }

    public func anchorRect(id: String) -> CGRect? {
        func find(_ e: Element) -> Element? {
            if e.style.hidden { return nil }
            if e.style.id == id { return e }
            for c in e.children where e.hostsChosenAlternative(c) {
                if let hit = find(c) { return hit }
            }
            return nil
        }
        guard let target = find(runtime.root) else { return nil }
        return layer(target).then(placement).bounds(CGRect(origin: .zero, size: target.layerFrame.size))
    }

    public func makeWay() {
        settlePress()
        endGlide()
        hideTooltips()
        closeEditMenus()
    }

    func closeStaleMenu() {
        let active = Screen.isWindowActive(), left = wasActive && !active
        wasActive = active
        if left {
            closeEditMenus()
            cancelTabs()
        }
        if let menu = painter.menu, menu.owner.map(contains) != true { closeEditMenus() }
    }

    private func cancelTabs() {
        if painter.tabs?.cancelSelection() == true { loom_host_redraw() }
        nestedScreens.forEach { $0.cancelTabs() }
    }

    func closeEditMenus() {
        guard painter.menu != nil else { return }
        painter.menu = nil
        loom_host_redraw()
    }

    private func contains(_ screen: Screen) -> Bool { screen === self || nestedScreens.contains { $0.contains(screen) } }
}
