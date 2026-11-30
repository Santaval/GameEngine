#pragma once

#include <sol/sol.hpp>
#include <tuple>

#include "../Game/Game.hpp"
#include "../Util/PixelPerfect.hpp"

// Coordenada de camara: en pixel-perfect se redondea al pixel mas cercano (sin temblor)
inline int cameraCoord(float v) {
  if (Game::getInstance().isPixelPerfect()) {
    return pixelperfect::snapCamera(v);
  }
  return static_cast<int>(v);
}

inline void setCameraPosition(float x, float y) {
  auto& camera = Game::getInstance().getCamera();
  camera.x = cameraCoord(x);
  camera.y = cameraCoord(y);
}

inline std::tuple<int, int> getCameraPosition() {
  auto& camera = Game::getInstance().getCamera();
  return { camera.x, camera.y };
}

// Deja el punto (x, y) del mundo en el centro de la pantalla
inline void centerCameraOn(float x, float y) {
  auto& camera = Game::getInstance().getCamera();
  camera.x = cameraCoord(x) - camera.w / 2;
  camera.y = cameraCoord(y) - camera.h / 2;
}

// Tamano de la pantalla para el HUD: la resolucion logica completa (no cambia con el zoom)
inline std::tuple<int, int> getScreenSize() {
  auto& game = Game::getInstance();
  if (game.isPixelPerfect()) return { game.getWindowWidth(), game.getWindowHeight() };
  auto& camera = game.getCamera();
  return { camera.w, camera.h };
}

// Tamano del mundo visible (logico / zoom): lo que ve la camara
inline std::tuple<int, int> getViewSize() {
  auto& camera = Game::getInstance().getCamera();
  return { camera.w, camera.h };
}

// Aumento entero del mundo (1 = normal). Solo en pixel-perfect; se reinicia al cargar una escena
inline void setCameraZoom(int z) { Game::getInstance().setZoom(z); }
inline int getCameraZoom() { return Game::getInstance().getZoom(); }

inline void registerCameraBindings(sol::state& lua) {
  lua.set_function("set_camera_position", setCameraPosition);
  lua.set_function("get_camera_position", getCameraPosition);
  lua.set_function("center_camera_on", centerCameraOn);
  lua.set_function("get_screen_size", getScreenSize);
  lua.set_function("get_view_size", getViewSize);
  lua.set_function("set_camera_zoom", setCameraZoom);
  lua.set_function("get_camera_zoom", getCameraZoom);
}
