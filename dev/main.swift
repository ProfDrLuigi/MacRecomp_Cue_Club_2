import AppKit
import Darwin
import UniformTypeIdentifiers

let bundle = Bundle.main
let fm = FileManager.default
let defaults = UserDefaults.standard

private struct LauncherStrings {
    let gameBuild: String
    let appVersion: String
    let language: String
    let hud: String
    let hide: String
    let cancel: String
    let play: String
    let alreadyRunning: String
    let exited: String
    let log: String

    init(_ gameBuild: String, _ appVersion: String, _ language: String, _ hud: String,
         _ hide: String, _ cancel: String, _ play: String, _ alreadyRunning: String,
         _ exited: String, _ log: String) {
        self.gameBuild = gameBuild
        self.appVersion = appVersion
        self.language = language
        self.hud = hud
        self.hide = hide
        self.cancel = cancel
        self.play = play
        self.alreadyRunning = alreadyRunning
        self.exited = exited
        self.log = log
    }
}

private struct Language {
    let folder: String
    let locale: String
    let name: String
    let strings: LauncherStrings

    init(_ folder: String, _ locale: String, _ name: String, _ strings: LauncherStrings) {
        self.folder = folder
        self.locale = locale
        self.name = name
        self.strings = strings
    }

    private static let english = LauncherStrings(
        "Game build", "App version", "Game language", "Show Metal HUD",
        "Don’t show again", "Cancel", "Play", "Cue Club 2 is already running.",
        "Cue Club 2 exited unexpectedly.", "Game log")

    static let available: [Language] = [
        .init("German", "de", "Deutsch", .init(
            "Spielbuild", "App-Version", "Spielsprache", "Metal-HUD anzeigen",
            "Nicht nochmal zeigen", "Abbrechen", "Spielen", "Cue Club 2 läuft bereits.",
            "Cue Club 2 wurde unerwartet beendet.", "Spielprotokoll")),
        .init("English-GB", "en-GB", "English (Global)", english),
        .init("English-US", "en-US", "English (US)", english),
        .init("Spanish", "es", "Español", .init(
            "Compilación del juego", "Versión de la app", "Idioma del juego", "Mostrar el HUD de Metal",
            "No volver a mostrar", "Cancelar", "Jugar", "Cue Club 2 ya está en ejecución.",
            "Cue Club 2 se cerró inesperadamente.", "Registro del juego")),
        .init("French", "fr", "Français", .init(
            "Version du jeu", "Version de l’app", "Langue du jeu", "Afficher le HUD Metal",
            "Ne plus afficher", "Annuler", "Jouer", "Cue Club 2 est déjà en cours d’exécution.",
            "Cue Club 2 s’est fermé de manière inattendue.", "Journal du jeu")),
        .init("Italian", "it", "Italiano", .init(
            "Versione del gioco", "Versione dell’app", "Lingua del gioco", "Mostra HUD di Metal",
            "Non mostrare più", "Annulla", "Gioca", "Cue Club 2 è già in esecuzione.",
            "Cue Club 2 si è chiuso in modo imprevisto.", "Registro di gioco")),
        .init("Dutch", "nl", "Nederlands", .init(
            "Gamebuild", "Appversie", "Speltaal", "Metal-HUD tonen",
            "Niet meer tonen", "Annuleren", "Spelen", "Cue Club 2 is al gestart.",
            "Cue Club 2 is onverwacht afgesloten.", "Spellogboek")),
        .init("Polish", "pl", "Polski", .init(
            "Kompilacja gry", "Wersja aplikacji", "Język gry", "Pokaż HUD Metal",
            "Nie pokazuj ponownie", "Anuluj", "Graj", "Cue Club 2 jest już uruchomiony.",
            "Cue Club 2 został nieoczekiwanie zamknięty.", "Dziennik gry")),
        .init("Portuguese-PT", "pt-PT", "Português (Portugal)", .init(
            "Compilação do jogo", "Versão da aplicação", "Idioma do jogo", "Mostrar HUD do Metal",
            "Não voltar a mostrar", "Cancelar", "Jogar", "O Cue Club 2 já está em execução.",
            "O Cue Club 2 foi encerrado inesperadamente.", "Registo do jogo")),
        .init("Russian", "ru", "Русский", .init(
            "Сборка игры", "Версия приложения", "Язык игры", "Показывать HUD Metal",
            "Больше не показывать", "Отмена", "Играть", "Cue Club 2 уже запущена.",
            "Игра Cue Club 2 неожиданно завершилась.", "Журнал игры")),
        .init("Turkish", "tr", "Türkçe", .init(
            "Oyun derlemesi", "Uygulama sürümü", "Oyun dili", "Metal HUD’u göster",
            "Bir daha gösterme", "İptal", "Oyna", "Cue Club 2 zaten çalışıyor.",
            "Cue Club 2 beklenmedik şekilde kapandı.", "Oyun günlüğü")),
        .init("Portuguese-BR", "pt-BR", "Português (Brasil)", .init(
            "Compilação do jogo", "Versão do app", "Idioma do jogo", "Mostrar HUD do Metal",
            "Não mostrar novamente", "Cancelar", "Jogar", "O Cue Club 2 já está em execução.",
            "O Cue Club 2 fechou inesperadamente.", "Log do jogo"))
    ]

    static func preferred() -> Language {
        for identifier in Locale.preferredLanguages {
            let locale = Locale(identifier: identifier)
            guard let code = locale.language.languageCode?.identifier else { continue }
            if let region = locale.region?.identifier,
               let exact = available.first(where: { $0.locale == "\(code)-\(region)" }) {
                return exact
            }
            if let match = available.first(where: { $0.locale.split(separator: "-").first == Substring(code) }) {
                return match
            }
        }
        return available[1]
    }
}

final class Launcher: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let options: Options
    private let support: URL
    private let installation: Installation
    private let strings = Language.preferred().strings
    private let messages = ImportText.localized[Language.preferred().locale] ?? .english
    private let fileStatus = NSTextField(labelWithString: "")
    private let importButton = NSButton()
    private let filesButton = NSButton()
    private var importing = false
    private var lock: GameLock?
    private var app: NSApplication { .shared }

    init(options: Options, support: URL, installation: Installation) {
        self.options = options
        self.support = support
        self.installation = installation
    }

    private let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 500, height: 510),
                                  styleMask: [.titled, .closable, .fullSizeContentView],
                                  backing: .buffered, defer: false)
    private let gameVersion = NSTextField(labelWithString: "")
    private let appVersion = NSTextField(labelWithString: "")
    private let languageLabel = NSTextField(labelWithString: "")
    private let languagePicker = NSPopUpButton()
    private let metalHUD = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let hideLauncher = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let cancel = NSButton()
    private let play = NSButton()

    private var language = Language.preferred()
    private var child: Process?
    private var log: FileHandle?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let saved = Language.available.first { $0.folder == defaults.string(forKey: "CueLanguage") }
        language = Language.available.first { $0.folder == options.language } ?? saved ?? Language.preferred()
        metalHUD.state = (options.hud ?? defaults.bool(forKey: "MetalHUD")) ? .on : .off
        hideLauncher.state = saved != nil && defaults.bool(forKey: "HideLauncher") ? .on : .off
        if options.direct {
            do { try launch() }
            catch { fputs(error.localizedDescription + "\n", stderr); exit(20) }
            return
        }

        if installation.ready, hideLauncher.state == .on, !NSEvent.modifierFlags.contains(.option), !options.show {
            do {
                try launch()
                return
            } catch {
                NSAlert(error: error).runModal()
            }
        }

        configureWindow()
        window.center()
        window.makeKeyAndOrderFront(nil)
        app.activate()
    }

    private func configureWindow() {
        window.title = "Cue Club 2"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = NSColor(srgbRed: 0.065, green: 0.09, blue: 0.115, alpha: 1)
        guard let content = window.contentView else { return }

        let muted = NSColor(srgbRed: 0.68, green: 0.73, blue: 0.77, alpha: 1)
        let gold = NSColor(srgbRed: 0.86, green: 0.72, blue: 0.46, alpha: 1)
        let title = NSTextField(labelWithString: "Cue Club 2")
        title.font = NSFont(name: "Georgia-Bold", size: 40) ?? .boldSystemFont(ofSize: 40)
        title.textColor = gold
        title.frame = NSRect(x: 32, y: 398, width: 330, height: 52)
        let subtitle = NSTextField(labelWithString: "Pool & Snooker")
        subtitle.font = .systemFont(ofSize: 16, weight: .medium)
        subtitle.textColor = .labelColor
        subtitle.frame = NSRect(x: 34, y: 374, width: 310, height: 21)
        let art = NSImageView(frame: NSRect(x: 356, y: 346, width: 112, height: 112))
        if let icon = bundle.url(forResource: "CueClub2", withExtension: "icns") {
            art.image = NSImage(contentsOf: icon)
        }
        art.imageScaling = .scaleProportionallyUpOrDown

        gameVersion.font = .systemFont(ofSize: 13)
        gameVersion.textColor = muted
        gameVersion.frame = NSRect(x: 34, y: 346, width: 310, height: 18)
        appVersion.font = .systemFont(ofSize: 12)
        appVersion.textColor = muted
        appVersion.frame = NSRect(x: 34, y: 326, width: 310, height: 18)
        let separator = NSBox(frame: NSRect(x: 32, y: 307, width: 436, height: 1))
        separator.boxType = .separator
        languageLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        languageLabel.frame = NSRect(x: 33, y: 273, width: 434, height: 20)
        languagePicker.frame = NSRect(x: 32, y: 232, width: 436, height: 34)
        languagePicker.controlSize = .large
        languagePicker.addItems(withTitles: Language.available.map(\.name))
        if let selected = Language.available.firstIndex(where: { $0.folder == language.folder }) {
            languagePicker.selectItem(at: selected)
        }
        languagePicker.target = self
        languagePicker.action = #selector(changeLanguage)
        metalHUD.frame = NSRect(x: 32, y: 196, width: 436, height: 23)
        hideLauncher.frame = NSRect(x: 32, y: 168, width: 436, height: 23)

        fileStatus.frame = NSRect(x: 34, y: 123, width: 434, height: 34)
        fileStatus.font = .systemFont(ofSize: 13, weight: .medium)
        fileStatus.maximumNumberOfLines = 2
        fileStatus.lineBreakMode = .byWordWrapping
        importButton.frame = NSRect(x: 32, y: 78, width: 212, height: 36)
        importButton.bezelStyle = .rounded
        importButton.target = self
        importButton.action = #selector(chooseGame)
        importButton.title = messages.choose
        filesButton.frame = NSRect(x: 254, y: 78, width: 214, height: 36)
        filesButton.bezelStyle = .rounded
        filesButton.target = self
        filesButton.action = #selector(openFiles)
        filesButton.title = messages.show
        updateFiles()

        cancel.frame = NSRect(x: 216, y: 20, width: 112, height: 36)
        cancel.bezelStyle = .rounded
        cancel.target = self
        cancel.action = #selector(quit)
        cancel.keyEquivalent = "\u{1b}"
        play.frame = NSRect(x: 340, y: 20, width: 128, height: 36)
        play.bezelStyle = .rounded
        play.target = self
        play.action = #selector(start)
        play.keyEquivalent = "\r"
        window.defaultButtonCell = play.cell as? NSButtonCell
        window.initialFirstResponder = languagePicker

        let views: [NSView] = [title, subtitle, art, gameVersion, appVersion, separator, languageLabel,
                               languagePicker, metalHUD, hideLauncher, fileStatus, importButton, filesButton, cancel, play]
        views.forEach(content.addSubview)
        updateLabels()
    }

    private func updateLabels() {
        let game = bundle.object(forInfoDictionaryKey: "PCNativeGameBuildDate") as? String ?? ""
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        gameVersion.stringValue = "\(strings.gameBuild) \(game)"
        appVersion.stringValue = "\(strings.appVersion) \(version)"
        languageLabel.stringValue = strings.language
        languagePicker.setAccessibilityLabel(strings.language)
        metalHUD.title = strings.hud
        hideLauncher.title = strings.hide
        cancel.title = strings.cancel
        play.title = strings.play
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { child == nil }

    @objc private func changeLanguage() {
        guard Language.available.indices.contains(languagePicker.indexOfSelectedItem) else { return }
        language = Language.available[languagePicker.indexOfSelectedItem]
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool { !importing }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        importing || child != nil ? .terminateCancel : .terminateNow
    }

    private func updateFiles() {
        let ready = installation.ready
        fileStatus.stringValue = importing ? messages.working : (ready ? messages.ready : messages.missing)
        fileStatus.textColor = ready && !importing ? .systemGreen : .secondaryLabelColor
        importButton.isEnabled = !importing
        filesButton.isEnabled = ready && !importing
        play.isEnabled = ready && !importing
        cancel.isEnabled = !importing
    }

    @objc private func openFiles() { NSWorkspace.shared.open(installation.data) }

    @objc private func chooseGame() {
        guard !importing else { return }
        let panel = NSOpenPanel()
        panel.title = messages.choose
        panel.message = messages.prompt
        panel.canChooseDirectories = true
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = false
        panel.treatsFilePackagesAsDirectories = false
        guard panel.runModal() == .OK, let input = panel.url else { return }
        importing = true
        updateFiles()
        let installation = self.installation
        let support = self.support
        let busy = strings.alreadyRunning
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Result {
                let lock = try GameLock(support: support, busy: busy)
                try withExtendedLifetime(lock) { try installation.importGame(input) }
            }
            DispatchQueue.main.async {
                self.importing = false
                self.updateFiles()
                if case .failure(let error) = result { NSAlert(error: error).runModal() }
            }
        }
    }

    @objc private func quit() { app.terminate(nil) }

    @objc private func start() {
        guard child == nil, !importing, installation.ready else { return }
        do {
            try launch()
            if !options.diagnostic {
                defaults.set(language.folder, forKey: "CueLanguage")
                defaults.set(metalHUD.state == .on, forKey: "MetalHUD")
                defaults.set(hideLauncher.state == .on, forKey: "HideLauncher")
            }
            window.orderOut(nil)
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    private func launch() throws {
        lock = try GameLock(support: support, busy: strings.alreadyRunning)
        defer { if child == nil { lock = nil } }
        try installation.prepareRuntime()
        for directory in ["AppData/Local", "Cue Club 2", "Cache", "Logs"] {
            try fm.createDirectory(at: support.appendingPathComponent(directory, isDirectory: true),
                                   withIntermediateDirectories: true,
                                   attributes: [.posixPermissions: 0o700])
        }
        let framework = installation.frameworks
        let data = installation.data
        let process = Process()
        process.executableURL = installation.host
        process.currentDirectoryURL = data
        process.arguments = [
            data.appendingPathComponent("cueclub2.exe").path,
            "--cue-state", support.path, "--permissive", "--d3d9-window",
            "--d3d9-library", framework.appendingPathComponent("libdxvk_d3d9.0.dylib").path,
            "--cue-language", language.folder
        ]
        if let limit = options.seconds { process.arguments?.append(contentsOf: ["--seconds", String(limit)]) }
        let prefixes = ["CNC_", "DXVK_", "DYLD_", "LD_", "SDL_", "VK_", "MVK_", "MTL_", "STEAM"]
        var environment = ProcessInfo.processInfo.environment.filter { key, _ in
            !prefixes.contains { key.uppercased().hasPrefix($0) }
        }
        environment["VK_DRIVER_FILES"] = installation.resources.appendingPathComponent("MoltenVK_icd.json").path
        environment["SDL_VULKAN_LIBRARY"] = framework.appendingPathComponent("libvulkan.1.dylib").path
        environment["MTL_HUD_ENABLED"] = metalHUD.state == .on ? "1" : "0"
        if options.diagnostic {
            environment["MTL_HUD_ENABLED"] = "1"
            environment["SDL_AUDIODRIVER"] = "dummy"
            environment["SDL_AUDIO_DRIVER"] = "dummy"
        }
        process.environment = environment
        let logPath = support.appendingPathComponent("Logs/CueClub2.log")
        let fd = open(logPath.path, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let output = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        process.standardOutput = output
        process.standardError = output
        process.terminationHandler = { [weak self] finished in
            DispatchQueue.main.async { self?.didExit(finished.terminationStatus, log: logPath) }
        }
        try process.run()
        child = process
        log = output
    }

    private func didExit(_ status: Int32, log path: URL) {
        child = nil
        log = nil
        lock = nil
        if options.direct { exit(status) }
        if status != 0 {
            let alert = NSAlert()
            alert.messageText = strings.exited
            alert.informativeText = strings.log + "\n" + path.path
            alert.runModal()
        }
        app.terminate(nil)
    }
}

do {
    let options = try Options()
    if let language = options.language, !Language.available.contains(where: { $0.folder == language }) {
        throw ImportFailure("Unsupported game language")
    }
    guard let resources = bundle.resourceURL else { throw CocoaError(.fileNoSuchFile) }
    let base = fm.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/PCNative/Cue Club 2", isDirectory: true)
    let support = options.diagnostic ? base.appendingPathComponent("Diagnostics", isDirectory: true) : base
    let language = Language.preferred()
    let installation = Installation(root: (options.home ?? support).standardizedFileURL, resources: resources,
                                    messages: ImportText.localized[language.locale] ?? .english)
    if options.prepare {
        let lock = try GameLock(support: support, busy: language.strings.alreadyRunning)
        try withExtendedLifetime(lock) {
            if let game = options.game { try installation.importGame(game) }
            try installation.verify()
        }
        print(installation.data.path)
    } else {
        let app = NSApplication.shared
        let launcher = Launcher(options: options, support: support, installation: installation)
        app.setActivationPolicy(.regular)
        app.delegate = launcher
        withExtendedLifetime(launcher) { app.run() }
    }
} catch {
    fputs(error.localizedDescription + "\n", stderr)
    exit(20)
}
