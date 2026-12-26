import Foundation
import Testing
@testable import FreefallCore

@Suite struct TalkGestureTests {
    @Test func holdTalksUntilRelease() {
        var g = TalkGesture()
        #expect(g.down(at: 0) == .start)
        #expect(g.up(at: 1.2) == .stop)
    }

    @Test func tapStartsAndASecondTapStops() {
        var g = TalkGesture()
        #expect(g.down(at: 0) == .start)
        #expect(g.up(at: 0.1) == .none)  // short press: keeps listening
        #expect(g.down(at: 3) == .stop)
        #expect(g.up(at: 3.1) == .none)  // the release of the stopping tap does nothing
        #expect(g.down(at: 5) == .start)  // and the next press starts again
    }

    @Test func anotherKeyWhileHeldCancels() {
        var g = TalkGesture()
        #expect(g.down(at: 0) == .start)
        #expect(g.otherKey() == .stop)  // fn+arrow, fn+delete: not a talk press
        #expect(g.up(at: 0.1) == .none)  // so a quick fn+key never latches
        #expect(g.down(at: 2) == .start)
    }

    @Test func otherKeysWhileLatchedAreTyping() {
        var g = TalkGesture()
        _ = g.down(at: 0)
        _ = g.up(at: 0.1)
        #expect(g.otherKey() == .none)
        #expect(g.down(at: 4) == .stop)
    }

    @Test func fnIsAllowedOnItsOwn() {
        #expect(Shortcut.fn.display == "Fn")
        #expect(Shortcut.fn.words == "Fn")
        #expect(ShortcutRules.allowed(Shortcut.fn))
        #expect(Shortcut(keyCode: 0, modifiers: []).isFn == false)
    }

    @Test func fnSurvivesSaveAndLoad() {
        let name = "freefall.tests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        var s = CompanionSettings.load(from: d)
        s.talk = .fn
        s.save(to: d)
        #expect(CompanionSettings.load(from: d).talk == .fn)
    }

    @Test func ollamaTagsListInstalledModels() {
        let json = #"{"models":[{"name":"qwen3-vl:30b-a3b-instruct","size":1},{"name":"muse-glimmer:30b-mlx","size":2}]}"#
        #expect(LocalModels.names(fromOllamaTags: Data(json.utf8)) == ["muse-glimmer:30b-mlx", "qwen3-vl:30b-a3b-instruct"])
        #expect(LocalModels.names(fromOllamaTags: Data("not json".utf8)).isEmpty)
    }
}
