-- Leyenda "La carrera de caballos" (Freddy y la poza de Dos Ríos): la cuenta Tío Henry en el parque, sin mision.
-- Grabacion: sounds/stories/carrera-caballos.mp3 (recortada, 91 s; original en carrera-caballos-completo.mp3).
-- NPC en day_npcs.lua (M.LENCHO). Campos: games/quebrada/docs/stories.md
return {
  id = "carrera_caballos",
  teller = "lencho",
  teller_name = "Tío Henry",
  sound = "story_carrera_caballos",   -- assetId (declarar en la escena con stream = true)
  animation = "cut_carrera_caballos",  -- cinematica animada (scripts/cutscenes/, docs/cutscenes.md)
  kind = "real",
  title = "La carrera de caballos",
  summary = "Lo que le pasó a Freddy, un muchacho de Buenos Aires que venía a tomar a Dos Ríos y echaba carreras a caballo: en el puente, el caballo se encandiló y cayó al río. Dicen que él sale en la poza.",
  heard_at = 0.8,
  repeatable = true,
  final = true,
  greeting = {
    { speaker = "Yo", text = "Buenas, Tío Henry. ¿Qué cuenta de nuevo?" },
    { speaker = "Tío Henry", text = "Siéntese, mijo. Le cuento una que sí es real, de un muchacho que venía a Dos Ríos." },
  },
  closing = {
    { speaker = "Tío Henry", text = "Desde entonces, los güilas no se arrimaban a esa poza. Ni de día." },
    { speaker = "Yo", text = "Qué cosa, Tío Henry. Gracias por contármela." },
  },
}
