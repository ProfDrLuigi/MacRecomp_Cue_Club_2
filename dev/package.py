#!/usr/bin/env python3
"""Package a local, verified PCNative Cue Club 2 app without the game payload."""
import argparse
import hashlib
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
HOST_HASH = "3967411a87ad0bdab51b243b7f9205ff59c77dc5d4465a2cece6f6e1490d3a24"
RUNTIME = {
    "ucrtbase.dll": "8bf1198d9fab33078f36a7fdb5d945db5dd94bdfeb61bc01a9061af4df6c1a28",
    "vcruntime140.dll": "b1d00f148285601ebe9e805ebdae43a91876e780315a6a9eb4a9140f2ec7a740",
}


def run(*args):
    subprocess.run([str(x) for x in args], check=True)


def checked_copy(source, target, expected):
    if hashlib.sha256(source.read_bytes()).hexdigest() != expected:
        raise ValueError(f"Unexpected build component: {source.name}")
    shutil.copy2(source, target)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--local-app", type=Path, required=True)
    parser.add_argument("--licenses", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    original = args.local_app.resolve(strict=True)
    output = args.output.absolute()
    if output.exists() or output.suffix != ".app":
        parser.error("Choose a new .app output path.")
    run("codesign", "--verify", "--deep", "--strict", original)
    src = original / "Contents"
    plist = plistlib.loads((src / "Info.plist").read_bytes())
    if plist["PCNativeGameBuildDate"] != "2026-01-23":
        raise ValueError("Unexpected game build")
    plist["CFBundleIdentifier"] = "org.pcnative.cue-club-2.wrapper"
    plist["CFBundleDevelopmentRegion"] = "en"
    plist["CFBundleShortVersionString"] = "1.0.0"
    plist["CFBundleVersion"] = "1"
    output.parent.mkdir(parents=True, exist_ok=True)
    cache = output.parent / "swift-cache"
    cache.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        app = Path(temp) / "Cue Club 2.app"
        contents = app / "Contents"
        mac = contents / "MacOS"
        resources = contents / "Resources"
        mac.mkdir(parents=True)
        (resources / "Runtime").mkdir(parents=True)
        (contents / "Info.plist").write_bytes(plistlib.dumps(plist))
        checked_copy(src / "MacOS/CueClub2Game", mac / "CueClub2Game", HOST_HASH)
        shutil.copytree(src / "Frameworks", contents / "Frameworks", symlinks=True)
        for file in ("CueClub2.icns", "MoltenVK_icd.json"):
            shutil.copy2(src / "Resources" / file, resources / file)
        shutil.copy2(HERE / "assets.json", resources / "assets.json")
        for file, digest in RUNTIME.items():
            checked_copy(src / "Resources/GameData" / file, resources / "Runtime" / file, digest)
        shutil.copytree(args.licenses, resources / "Licenses", ignore=shutil.ignore_patterns(".DS_Store"))
        shutil.copy2(HERE.parent / "LICENSE", resources / "Licenses/PCNative-LICENSE")
        shutil.copy2(HERE / "THIRD_PARTY_NOTICES.md", resources / "Licenses/PCNative-THIRD_PARTY_NOTICES.md")
        run("xcrun", "swiftc", "-swift-version", "5", "-O", "-target", "arm64-apple-macos26.6",
            "-module-cache-path", cache, "-framework", "AppKit", "-framework", "CryptoKit",
            "-framework", "UniformTypeIdentifiers", *sorted(HERE.glob("*.swift")), "-o", mac / "CueClub2")
        run("codesign", "--force", "--sign", "-", mac / "CueClub2")
        run("codesign", "--force", "--sign", "-", app)
        run("codesign", "--verify", "--deep", "--strict", app)
        app.rename(output)
    print(output)


if __name__ == "__main__":
    main()
