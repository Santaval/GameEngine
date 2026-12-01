#include <cctype>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <iostream>
#include <string>
#include "Game/Game.hpp"

int main(int argc, char* argv[]) {
    std::cout << "Hello from Engine" << std::endl;

    // Multijugador opcional: --server <url>, --server=<url> o GAME_SERVER.
    // Sin ninguno de los tres el juego corre offline como siempre.
    std::string serverUrl;
    for (int i = 1; i < argc; i++) {
        if (std::strcmp(argv[i], "--server") == 0 && i + 1 < argc) {
            serverUrl = argv[++i];
        } else if (std::strncmp(argv[i], "--server=", 9) == 0) {
            serverUrl = argv[i] + 9;
        }
    }
    if (serverUrl.empty()) {
        const char* env = std::getenv("GAME_SERVER");
        if (env) {
            serverUrl = env;
        }
    }

    // Juego a cargar: --game <nombre>, --game=<nombre> o GAME.
    // Sin ninguno corre el juego por defecto (aval, en games/aval/).
    std::string gameName;
    for (int i = 1; i < argc; i++) {
        if (std::strcmp(argv[i], "--game") == 0 && i + 1 < argc) {
            gameName = argv[++i];
        } else if (std::strncmp(argv[i], "--game=", 7) == 0) {
            gameName = argv[i] + 7;
        }
    }
    if (gameName.empty()) {
        const char* env = std::getenv("GAME");
        if (env) {
            gameName = env;
        }
    }

    // Grabar una leyenda a PNG (modo offline, ver docs): --record <leyenda>,
    // --record-out <dir> (por defecto recordings/<leyenda>) y --record-fps <N> (30)
    std::string recordLegend;
    std::string recordOut;
    int recordFps = 30;
    for (int i = 1; i < argc; i++) {
        if (std::strcmp(argv[i], "--record") == 0 && i + 1 < argc) {
            recordLegend = argv[++i];
        } else if (std::strncmp(argv[i], "--record=", 9) == 0) {
            recordLegend = argv[i] + 9;
        } else if (std::strcmp(argv[i], "--record-out") == 0 && i + 1 < argc) {
            recordOut = argv[++i];
        } else if (std::strcmp(argv[i], "--record-fps") == 0 && i + 1 < argc) {
            recordFps = std::atoi(argv[++i]);
        }
    }

    Game& game = Game::getInstance();
    std::string gameError;
    if (!game.setGame(gameName, gameError)) {
        std::cerr << "[Game] " << gameError << std::endl;
        return 1;
    }
    game.setServerUrl(serverUrl);
    if (!recordLegend.empty()) {
        for (char c : recordLegend) {
            if (!std::isalnum(static_cast<unsigned char>(c)) && c != '_' && c != '-') {
                std::cerr << "[Record] invalid legend id '" << recordLegend << "'" << std::endl;
                return 1;
            }
        }
        if (recordOut.empty()) recordOut = "recordings/" + recordLegend;
        std::error_code ec;
        std::filesystem::create_directories(recordOut + "/frames", ec);
        if (ec) {
            std::cerr << "[Record] cannot create " << recordOut << "/frames: " << ec.message() << std::endl;
            return 1;
        }
        // El audio del juego no interesa (el video lleva la grabacion aparte): dispositivo mudo
        // y sin esperas, asi la grabacion no depende de la tarjeta de sonido
        setenv("SDL_AUDIODRIVER", "dummy", 1);
        game.setRecord(recordLegend, recordOut, recordFps);
    }
    game.init();
    game.run();
    game.destroy();
    return 0;
}
