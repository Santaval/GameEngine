#pragma once

#include <cstdint>
#include <random>
#include <string>
#include <tuple>
#include <sol/sol.hpp>

#include "../Game/Game.hpp"

// Flujo del juego: cambio de escena y salida. load_scene es diferido: la
// escena nueva se carga al inicio del proximo frame, asi que el script que
// lo llama termina su update() normalmente.
inline void loadScene(const std::string& scenePath) {
  Game::getInstance().requestScene(scenePath);
}

inline void quitGame() {
  Game::getInstance().quit();
}

inline std::tuple<int, int> getWindowSize() {
  auto& game = Game::getInstance();
  return { game.getWindowWidth(), game.getWindowHeight() };
}

// Entero aleatorio de 31 bits, para semillas (el host elige la del mapa). Lua no
// tiene os ni io, y math.random no sirve: es rand() de C y comparte el flujo.
inline int randomSeed() {
  static std::random_device device;
  return static_cast<int>(device() & 0x7FFFFFFFu);
}

// Grabacion offline (--record): el reloj es el frame, no el audio. Fuera de ese modo
// record_legend() y record_time() devuelven nil y record_finish() no hace nada.
inline sol::optional<std::string> recordLegend() {
  auto& game = Game::getInstance();
  if (!game.isRecording()) return sol::nullopt;
  return game.getRecordLegend();
}

inline sol::optional<double> recordTime() {
  auto& game = Game::getInstance();
  if (!game.isRecording()) return sol::nullopt;
  return game.getRecordTime();
}

inline void recordFinish(sol::optional<std::string> audioPath) {
  Game::getInstance().finishRecord(audioPath.value_or(""));
}

inline void registerGameBindings(sol::state& lua) {
  lua.set_function("record_legend", recordLegend);
  lua.set_function("record_time", recordTime);
  lua.set_function("record_finish", recordFinish);
  lua.set_function("load_scene", loadScene);
  lua.set_function("quit_game", quitGame);
  lua.set_function("get_window_size", getWindowSize);
  lua.set_function("random_seed", randomSeed);
}
