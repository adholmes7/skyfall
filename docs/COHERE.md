# Skyfall Dev on Apple silicon

This fork adds local English command transcription with Cohere Transcribe
2.0 Nano through FluidAudio and Core ML. It uses the q8 v3 encoder, v4
FP16 decoder and vocabulary from FluidInference, pinned in
`scripts/fetch_cohere.sh` and `config/cohere-nano.sha256`. No API key is used.
Model downloads contact Hugging Face. Recognition has no cloud fallback.

## Build a separate copy

Use Swift 6.4 and the macOS 27 SDK. From the repository root run

```sh
scripts/fetch_runtime.sh
scripts/fetch_cohere.sh "$PWD/build/dev-models"
(cd swift && swift build -c release --product SkyfallApp)
SKYFALL_DEV_COHERE_DIR="$PWD/build/dev-models/voice/cohere-nano-q8" scripts/build_app.sh
codesign --verify --strict --deep "build/Skyfall Dev.app"
```

The development app has its own preferences and privacy grants. It shares
Skyfall's existing Application Support directory, including language model,
Silero VAD, custom words and action log. The app contains the Nano model.
When running from source without an embedded model, run
`scripts/fetch_cohere.sh` without arguments to install it under Skyfall's
default models directory. Select the engine under Settings → Speech engine.

## First run

Quit any other Skyfall instance to avoid hotkey conflicts. Open Skyfall Dev,
complete setup and grant the permissions you need to this copy. The development
defaults are Cohere, hold Option–Space to talk, and Live mode off. Check the
transcript before enabling Live mode. A pause of at least 550 ms can split a
command. Cohere receives final segments only and skips partial recognition.
Rebuilding with an ad hoc signature can require new permissions.

To check recognition without enabling desktop actions, use a 16 kHz mono WAV
and an installed Silero VAD model.

```sh
"build/Skyfall Dev.app/Contents/MacOS/Skyfall" --real-check /path/to/sample.wav
```

To switch back, quit Skyfall Dev and reopen the original signed Skyfall app.
