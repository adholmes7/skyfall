import Foundation

// ---------------------------------------------------------------------------
// Voice activation: hands-free (always listening) or hold to talk
// ---------------------------------------------------------------------------

public enum VoiceActivation: String, Sendable {
    case handsFree
    case holdToTalk
}

/// The speech recognition engine to use.
public enum VoiceEngineKind: String, Sendable, CaseIterable {
    /// Parakeet TDT via sherpa-onnx (the default, recommended).
    case parakeet
    case cohere
    /// Apple's on-device SpeechAnalyzer + SpeechTranscriber.
    case appleSpeechAnalyzer

    public var displayName: String {
        switch self {
        case .cohere: return "Cohere Transcribe 2.0 Nano"
        case .parakeet: return "Parakeet TDT 0.6B int8"
        case .appleSpeechAnalyzer: return "Apple SpeechAnalyzer"
        }
    }

    public var detail: String {
        switch self {
        case .cohere: return "Local English · waits for a pause · requires scripts/fetch_cohere.sh"
        case .parakeet: return "Recommended · best result in Skyfall's voice benchmark"
        case .appleSpeechAnalyzer: return "On-device Apple speech recognition · no download needed"
        }
    }
}

public struct VoiceSettings {
    public static let activationKey = "skyfall.voiceActivation"
    public static let engineKey = "skyfall.voiceEngine"
    public static let speakRepliesKey = "skyfall.speakReplies"

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var activation: VoiceActivation {
        get {
            VoiceActivation(rawValue: defaults.string(forKey: Self.activationKey) ?? "") ?? .handsFree
        }
        nonmutating set { defaults.set(newValue.rawValue, forKey: Self.activationKey) }
    }

    public var holdToTalk: Bool { activation == .holdToTalk }

    public var engine: VoiceEngineKind {
        get {
            VoiceEngineKind(rawValue: defaults.string(forKey: Self.engineKey) ?? "") ?? .parakeet
        }
        nonmutating set { defaults.set(newValue.rawValue, forKey: Self.engineKey) }
    }

    /// Speak the agent's answers out loud with the system voice (opt-in).
    public var speakReplies: Bool {
        get { defaults.bool(forKey: Self.speakRepliesKey) }
        nonmutating set { defaults.set(newValue, forKey: Self.speakRepliesKey) }
    }
}
