import Foundation
import FluidAudio

/// Core ML recognition of completed 16 kHz mono segments. No network fallback.
struct CohereEngine: Sendable {
    let models: CoherePipeline.LoadedModels

    static func directory(_ root: URL) -> URL {
        if let bundled = Bundle.main.url(forResource: "cohere-nano-q8", withExtension: nil) {
            return bundled
        }
        return root.appendingPathComponent("voice/cohere-nano-q8")
    }

    static func load(_ root: URL) async throws -> Self {
        let dir = directory(root)
        return try await Self(models: CoherePipeline.loadModels(
            encoderDir: dir, decoderDir: dir, vocabDir: dir,
            model: .transcribe2Nano, decoderVariant: .v4, wordTimestamps: false
        ))
    }

    func transcribe(_ samples: [Float]) async throws -> String {
        try Task.checkCancellation()
        let result = try await CoherePipeline().transcribeLong(
            audio: samples, models: models, language: .english, transcriptMode: .verbatim
        )
        return result.text
    }
}

public func cohereInstalled(modelsRoot: URL) -> Bool {
    let dir = CohereEngine.directory(modelsRoot)
    return ["cohere_encoder_v3.mlmodelc/weights/weight.bin",
            "cohere_decoder_cache_external_v4.mlmodelc/weights/weight.bin",
            "vocab.json"].allSatisfy {
        FileManager.default.isReadableFile(atPath: dir.appendingPathComponent($0).path)
    }
}
