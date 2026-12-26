import Foundation
import CryptoKit
import Darwin

struct ImportFailure: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}

struct Installation {
    static let sourceHash = "6cd6b285c85f7f957b6242d3a44c6753ec1451af0b9d35555f3b79e1954c60f4"
    static let imageHash = "94444ada83252db265565787d15c856e2e411f3235aab3658c9738f3cebd8aec"
    static let marker = ".pcnative-cue-assets"
    static let markerText = "PCNative Cue Club 2 bundle assets\n"
    static let helpers = [
        "ucrtbase.dll": "8bf1198d9fab33078f36a7fdb5d945db5dd94bdfeb61bc01a9061af4df6c1a28",
        "vcruntime140.dll": "b1d00f148285601ebe9e805ebdae43a91876e780315a6a9eb4a9140f2ec7a740"
    ]

    let root: URL
    let resources: URL
    let messages: ImportText
    var install: URL { root.appendingPathComponent("Imported", isDirectory: true) }
    var contents: URL { install.appendingPathComponent("Contents", isDirectory: true) }
    var data: URL { contents.appendingPathComponent("Resources/GameData", isDirectory: true) }
    var host: URL { contents.appendingPathComponent("MacOS/CueClub2Game") }
    var frameworks: URL { contents.appendingPathComponent("Frameworks", isDirectory: true) }
    private var marker: URL { data.appendingPathComponent(Self.marker) }

    private func digest(_ bytes: Data) -> String {
        SHA256.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
    }

    private func read(_ file: URL) throws -> Data {
        let attributes = try file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        guard attributes.isRegularFile == true, attributes.isSymbolicLink != true,
              file.resolvingSymlinksInPath().path == file.path else {
            throw ImportFailure(messages.invalid + "\n" + file.lastPathComponent)
        }
        return try Data(contentsOf: file)
    }

    private func assetList() throws -> [String: String] {
        let path = resources.appendingPathComponent("assets.json")
        return try JSONDecoder().decode([String: String].self, from: Data(contentsOf: path))
    }

    // Only the exact previously tested build is accepted. The edits affect a
    // private copy. The final mapped image is also checked by the native host.
    private func image(_ source: URL) throws -> Data {
        var bytes = try read(source.appendingPathComponent("cueclub2.exe"))
        let hash = digest(bytes)
        if hash == Self.imageHash { return bytes }
        guard hash == Self.sourceHash else { throw ImportFailure(messages.version) }
        let descriptor = 0x13066c
        let last = 0x1307c0
        let expected: [UInt8] = [0x64,0x22,0x13,0, 0,0,0,0, 0,0,0,0, 0x2a,0x24,0x13,0, 0x90,0xf2,0x11,0]
        guard bytes[descriptor..<(descriptor+20)].elementsEqual(expected) else {
            throw ImportFailure(messages.version)
        }
        bytes.replaceSubrange(descriptor..<last, with: bytes[(descriptor+20)..<last] + Data(repeating: 0, count: 20))
        let edits: [(Int, [UInt8], [UInt8])] = [
            (0xe2b54, [0x68,0x62,0x98,0x05,0x00], [0xe9,0x6a,0,0,0]),
            (0xe3740, [0xe8,0xfb,0xa8,0xf5,0xff], [0xe9,0x6c,0,0,0]),
            (0x400ca, [0xe8,0x71,0xdf,0xff,0xff], [0xe9,0x73,0,0,0]),
            (0xe5570, [0x55,0x8b,0xec,0x83,0xec,0x18], [0xc3,0xcc,0xcc,0xcc,0xcc,0xcc])
        ]
        for (start, before, after) in edits {
            let range = start..<(start+before.count)
            guard bytes[range].elementsEqual(before) else { throw ImportFailure(messages.version) }
            bytes.replaceSubrange(range, with: after)
        }
        guard digest(bytes) == Self.imageHash else { throw ImportFailure(messages.version) }
        return bytes
    }

    var ready: Bool {
        guard let bytes = try? read(marker), bytes == Data(Self.markerText.utf8) else { return false }
        return ["cueclub2.exe", "ucrtbase.dll", "vcruntime140.dll", "gfx", "audio", "txt"].allSatisfy {
            fm.fileExists(atPath: data.appendingPathComponent($0).path)
        }
    }

    func verify() throws {
        guard ready, digest(try read(data.appendingPathComponent("cueclub2.exe"))) == Self.imageHash else {
            throw ImportFailure(messages.invalid)
        }
        for (name, hash) in Self.helpers {
            guard digest(try read(data.appendingPathComponent(name))) == hash else {
                throw ImportFailure(messages.invalid + "\n" + name)
            }
        }
        for (name, hash) in try assetList() {
            guard digest(try read(data.appendingPathComponent(name))) == hash else {
                throw ImportFailure(messages.invalid + "\n" + name)
            }
        }
    }

    func importGame(_ input: URL) throws {
        var source = input.resolvingSymlinksInPath().standardizedFileURL
        let destination = install.resolvingSymlinksInPath().path
        if destination == source.path || destination.hasPrefix(source.path + "/") ||
            source.path.hasPrefix(destination + "/") {
            throw ImportFailure(messages.invalid)
        }
        if source.pathExtension.lowercased() == "app" {
            source = source.appendingPathComponent("Contents/Resources/GameData")
        }
        if !fm.fileExists(atPath: source.appendingPathComponent("cueclub2.exe").path) {
            let nested = source.appendingPathComponent("Cue Club 2", isDirectory: true)
            if fm.fileExists(atPath: nested.appendingPathComponent("cueclub2.exe").path) { source = nested }
        }
        guard fm.fileExists(atPath: source.appendingPathComponent("cueclub2.exe").path) else {
            throw ImportFailure(messages.invalid)
        }
        let executable = try image(source)
        let assets = try assetList()
        let stage = root.appendingPathComponent(".import-" + UUID().uuidString, isDirectory: true)
        let target = stage.appendingPathComponent("Contents/Resources/GameData", isDirectory: true)
        try fm.createDirectory(at: target, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        defer { try? fm.removeItem(at: stage) }
        try executable.write(to: target.appendingPathComponent("cueclub2.exe"))
        for (name, hash) in Self.helpers {
            let bytes = try read(resources.appendingPathComponent("Runtime/" + name))
            guard digest(bytes) == hash else { throw ImportFailure(messages.invalid + "\n" + name) }
            try bytes.write(to: target.appendingPathComponent(name))
        }
        for (name, hash) in assets.sorted(by: { $0.key < $1.key }) {
            let bytes = try read(source.appendingPathComponent(name))
            guard digest(bytes) == hash else { throw ImportFailure(messages.invalid + "\n" + name) }
            let destination = target.appendingPathComponent(name)
            let folder = destination.deletingLastPathComponent()
            if !fm.fileExists(atPath: folder.path) {
                try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            }
            try bytes.write(to: destination)
        }
        try Data(Self.markerText.utf8).write(to: target.appendingPathComponent(Self.marker))
        if fm.fileExists(atPath: install.path) {
            guard (try? read(marker)) == Data(Self.markerText.utf8) else { throw ImportFailure(messages.invalid) }
            guard renamex_np(stage.path, install.path, UInt32(RENAME_SWAP)) == 0 else {
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
            }
        } else {
            try fm.moveItem(at: stage, to: install)
        }
    }

    // The verified host resolves its payload relative to Contents/MacOS.
    // Refresh its private runtime from the signed app, including after updates.
    func prepareRuntime() throws {
        try verify()
        let appContents = resources.deletingLastPathComponent()
        let stage = root.appendingPathComponent(".runtime-" + UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: stage, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? fm.removeItem(at: stage) }
        let binary = stage.appendingPathComponent("MacOS", isDirectory: true)
        try fm.createDirectory(at: binary, withIntermediateDirectories: false)
        try fm.copyItem(at: appContents.appendingPathComponent("MacOS/CueClub2Game"),
                        to: binary.appendingPathComponent("CueClub2Game"))
        try fm.copyItem(at: appContents.appendingPathComponent("Frameworks"), to: stage.appendingPathComponent("Frameworks"))
        for name in ["MacOS", "Frameworks"] {
            let source = stage.appendingPathComponent(name)
            let target = contents.appendingPathComponent(name)
            if fm.fileExists(atPath: target.path) {
                guard renamex_np(source.path, target.path, UInt32(RENAME_SWAP)) == 0 else {
                    throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
                }
            } else {
                try fm.moveItem(at: source, to: target)
            }
        }
    }
}
