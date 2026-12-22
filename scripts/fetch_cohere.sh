#!/bin/bash
# Download only the Core ML pair and vocabulary used by CohereEngine.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
lock="$root/config/cohere-nano.sha256"
voice="${1:-$HOME/Library/Application Support/Skyfall/models}/voice"
dest="$voice/cohere-nano-q8"
revision=e7abe35295a4d6e7cea3d8c81655f7223f10b31f
base="https://huggingface.co/FluidInference/cohere-transcribe-2.0-nano-coreml/resolve/$revision/q8"
if [[ -e "$dest" ]]; then
    (cd "$dest" && shasum -a 256 -c "$lock")
    exit 0
fi
mkdir -p "$voice"
tmp="$(mktemp -d "$voice/.nano.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
while read -r hash file; do
    mkdir -p "$tmp/$(dirname "$file")"
    curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 "$base/$file" -o "$tmp/$file"
done < "$lock"
(cd "$tmp" && shasum -a 256 -c "$lock")
[[ ! -e "$dest" ]]
mv "$tmp" "$dest"
