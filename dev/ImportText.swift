import Foundation

struct ImportText {
    let ready: String
    let missing: String
    let choose: String
    let show: String
    let working: String
    let prompt: String
    let invalid: String
    let version: String

    init(_ ready: String, _ missing: String, _ choose: String, _ show: String,
         _ working: String, _ prompt: String, _ invalid: String, _ version: String) {
        self.ready = ready
        self.missing = missing
        self.choose = choose
        self.show = show
        self.working = working
        self.prompt = prompt
        self.invalid = invalid
        self.version = version
    }

    static let english = ImportText(
        "Game files ready", "Import your Cue Club 2 installation to play.",
        "Import game…", "Open game files", "Checking and copying game files…",
        "Choose the installed Cue Club 2 folder or the full Mac app.",
        "Missing or incompatible game files. Choose the complete installation.",
        "This wrapper requires the Cue Club 2 build from 23 January 2026.")

    static let localized: [String: ImportText] = [
        "de": .init("Spieldateien bereit", "Importiere deine Cue-Club-2-Installation, um zu spielen.",
                    "Spiel importieren…", "Spieldateien öffnen", "Spieldateien werden geprüft und kopiert…",
                    "Wähle den installierten Cue-Club-2-Ordner oder die vollständige Mac-App.",
                    "Spieldateien fehlen oder sind inkompatibel. Wähle die vollständige Installation.",
                    "Dieser Wrapper benötigt Cue Club 2 vom 23. Januar 2026."),
        "fr": .init("Fichiers du jeu prêts", "Importez votre installation de Cue Club 2 pour jouer.",
                    "Importer le jeu…", "Ouvrir les fichiers", "Vérification et copie des fichiers…",
                    "Choisissez le dossier d’installation de Cue Club 2 ou l’app Mac complète.",
                    "Fichiers manquants ou incompatibles. Choisissez l’installation complète.",
                    "Cette app nécessite la version de Cue Club 2 du 23 janvier 2026."),
        "es": .init("Archivos del juego listos", "Importa tu instalación de Cue Club 2 para jugar.",
                    "Importar juego…", "Abrir archivos", "Comprobando y copiando archivos…",
                    "Elige la carpeta de instalación de Cue Club 2 o la app completa para Mac.",
                    "Faltan archivos o son incompatibles. Elige la instalación completa.",
                    "Esta app requiere la versión de Cue Club 2 del 23 de enero de 2026."),
        "it": .init("File di gioco pronti", "Importa la tua installazione di Cue Club 2 per giocare.",
                    "Importa gioco…", "Apri file di gioco", "Verifica e copia dei file di gioco…",
                    "Scegli la cartella di installazione di Cue Club 2 o l’app Mac completa.",
                    "File mancanti o incompatibili. Scegli l’installazione completa.",
                    "Questa app richiede la versione di Cue Club 2 del 23 gennaio 2026."),
        "nl": .init("Spelbestanden gereed", "Importeer je installatie van Cue Club 2 om te spelen.",
                    "Spel importeren…", "Spelbestanden openen", "Spelbestanden controleren en kopiëren…",
                    "Kies de installatiemap van Cue Club 2 of de volledige Mac-app.",
                    "Bestanden ontbreken of zijn incompatibel. Kies de volledige installatie.",
                    "Deze app vereist de versie van Cue Club 2 van 23 januari 2026."),
        "pl": .init("Pliki gry są gotowe", "Zaimportuj instalację Cue Club 2, aby zagrać.",
                    "Importuj grę…", "Otwórz pliki gry", "Sprawdzanie i kopiowanie plików…",
                    "Wybierz folder instalacji Cue Club 2 lub pełną aplikację na Maca.",
                    "Brak plików lub pliki są niezgodne. Wybierz pełną instalację.",
                    "Ta aplikacja wymaga wersji Cue Club 2 z 23 stycznia 2026 r."),
        "pt-PT": .init("Ficheiros do jogo prontos", "Importe a instalação do Cue Club 2 para jogar.",
                       "Importar jogo…", "Abrir ficheiros", "A verificar e copiar ficheiros…",
                       "Escolha a pasta de instalação do Cue Club 2 ou a aplicação Mac completa.",
                       "Ficheiros em falta ou incompatíveis. Escolha a instalação completa.",
                       "Esta aplicação requer a versão do Cue Club 2 de 23 de janeiro de 2026."),
        "pt-BR": .init("Arquivos do jogo prontos", "Importe a instalação do Cue Club 2 para jogar.",
                       "Importar jogo…", "Abrir arquivos", "Verificando e copiando arquivos…",
                       "Escolha a pasta de instalação do Cue Club 2 ou o app completo para Mac.",
                       "Arquivos ausentes ou incompatíveis. Escolha a instalação completa.",
                       "Este app exige a versão do Cue Club 2 de 23 de janeiro de 2026."),
        "ru": .init("Файлы игры готовы", "Импортируйте установленную игру Cue Club 2.",
                    "Импорт игры…", "Открыть файлы игры", "Проверка и копирование файлов…",
                    "Выберите папку с игрой Cue Club 2 или полное приложение для Mac.",
                    "Файлы отсутствуют или несовместимы. Выберите полную установку.",
                    "Требуется версия Cue Club 2 от 23 января 2026 года."),
        "tr": .init("Oyun dosyaları hazır", "Oynamak için Cue Club 2 kurulumunu içe aktarın.",
                    "Oyunu içe aktar…", "Oyun dosyalarını aç", "Oyun dosyaları denetlenip kopyalanıyor…",
                    "Cue Club 2 kurulum klasörünü veya tam Mac uygulamasını seçin.",
                    "Dosyalar eksik veya uyumsuz. Tam kurulumu seçin.",
                    "Bu uygulama 23 Ocak 2026 tarihli Cue Club 2 sürümünü gerektirir.")
    ]
}
