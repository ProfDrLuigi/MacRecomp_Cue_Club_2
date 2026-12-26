import Foundation
import Darwin

struct Options {
    var prepare = false
    var direct = false
    var show = false
    var diagnostic = false
    var seconds: Int?
    var game: URL?
    var home: URL?
    var language: String?
    var hud: Bool?

    init() throws {
        var args = ArraySlice(CommandLine.arguments.dropFirst())
        while let argument = args.popFirst() {
            let pair = argument.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            let key = String(pair[0])
            func value() throws -> String {
                guard let text = pair.count == 2 ? String(pair[1]) : args.popFirst(), !text.isEmpty else {
                    throw ImportFailure("Missing value for " + key)
                }
                return text
            }
            switch key {
            case "--prepare": prepare = true
            case "--play": direct = true
            case "--show-launcher": show = true
            case "--diagnostics": diagnostic = true
            case "--seconds":
                guard let limit = Int(try value()), (1...3600).contains(limit) else {
                    throw ImportFailure("Invalid diagnostic duration")
                }
                seconds = limit
            case "--game": game = URL(fileURLWithPath: try value(), isDirectory: true)
            case "--home", "--data-root": home = URL(fileURLWithPath: try value(), isDirectory: true)
            case "--language": language = try value()
            case "--hud":
                let flag = try value()
                guard flag == "0" || flag == "1" else { throw ImportFailure("--hud requires 0 or 1") }
                hud = flag == "1"
            case "-AppleLanguages": _ = try value()
            default:
                if !argument.hasPrefix("-psn_") { throw ImportFailure("Unknown option " + argument) }
            }
        }
        guard !(prepare && direct), (diagnostic || seconds == nil), (prepare || game == nil) else {
            throw ImportFailure("Invalid Cue Club 2 launch options")
        }
    }
}

final class GameLock {
    private let descriptor: Int32

    init(support: URL, busy: String) throws {
        try fm.createDirectory(at: support, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let fd = open(support.appendingPathComponent(".running").path, O_RDWR | O_CREAT | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        guard flock(fd, LOCK_EX | LOCK_NB) == 0 else {
            close(fd)
            throw ImportFailure(busy)
        }
        descriptor = fd
    }

    deinit { close(descriptor) }
}
