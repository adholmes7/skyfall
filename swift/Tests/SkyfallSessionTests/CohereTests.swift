import Foundation
import Testing
@testable import SkyfallSession

@Suite struct CohereTests {
    @Test func engineSelection() throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = VoiceSettings(defaults: defaults)
        #expect(settings.engine == .parakeet)
        settings.engine = .cohere
        #expect(VoiceSettings(defaults: defaults).engine == .cohere)
        #expect(VoiceEngineKind.allCases.contains(.cohere))
        settings.engine = .appleSpeechAnalyzer
        #expect(VoiceSettings(defaults: defaults).engine == .appleSpeechAnalyzer)
    }

    @Test func missingModel() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        #expect(!cohereInstalled(modelsRoot: root))
    }
}
