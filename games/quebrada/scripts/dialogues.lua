-- Guiones de dialogo como datos (issue #50, #51). Clave = valor de la propiedad `npc` del TMX.
-- Linea: { speaker, text, voice?, choices?, set_flag?, when?, mission_offer? }
-- Opcion: strings o { text, set_flag?, next?, when?, mission_accept?, mission_reject?, call? }
--   when: condicion (function o texto "a,!b"); si es falsa la linea/opcion se salta.
local m = require("missions")

-- Se puede empezar el chequelo (de dia, sin mision en curso): ver chequelo_day.can_start
local function CAN() return require("chequelo_day").can_start() end

return {
  -- Tres silbidos mal: te encontro (chequelo_day.on_caught)
  chequelo_fallo = {
    { speaker = "", text = "El silbido te encontró. La luz se apagó para siempre y el monte se cerró a tu alrededor...",
      choices = {
        { text = "Volver a la iglesia e intentarlo de nuevo", call = function() require("chequelo_day").restart_night() end },
        { text = "Rendirme", call = function() require("chequelo_day").give_up() end },
      } },
  },
  -- Al llegar a casa tras la noche (chequelo_day.go_home): mama lo recibe
  mama_regreso = {
    { when = m.mission_failed("chequelo"), speaker = "Mamá",
      text = "Ay, mijo, ¡qué susto! Gracias a Dios que llegó. Venga, venga, siéntese un momento." },
    { speaker = "Mamá", text = "¿La viste, verdad? ¿O por qué esa cara?",
      choices = {
        { text = "Sí, la vi", next = {
          { speaker = "Mamá", text = "Ay, mijo... ya lo sabía yo. No se lo contés a cualquiera. Andá, acostate." } } },
        { text = "No vi nada, mamá", next = {
          { speaker = "Mamá", text = "Mm. Esa cara dice otra cosa. Andá, acostate, mijo." } } },
      } },
  },
  -- Apertura de la partida (chequelo_day.on_start) y manana siguiente: el mandado de las papas
  mama_papas = {
    { when = m.not_(m.mission_is("chequelo", "done", "failed")), speaker = "Mamá",
      text = "Buenos días, mijo. Ya se levantó, qué bueno." },
    { when = m.mission_is("chequelo", "done", "failed"), speaker = "Mamá", text = "Buenos días, mijo. ¿Dormiste algo?" },
    { speaker = "Mamá", text = "Hoy hago olla de carne para el almuerzo y me faltan las papas." },
    { speaker = "Mamá", text = "Andá al abastecedor El Jardín y traeme unas papas, ¿sí? Apurate, que la olla no espera." },
  },
  -- Camino al abastecedor (day_npcs.lua): salta solo al acercarse; la segunda linea es un pensamiento
  come_mono = {
    { speaker = "Vecino", text = "¡Hey, come monooooo!" },
    { speaker = "", text = "(¿Come mono? Nunca entendí por qué nos dicen así...)" },
  },
  -- Abastecedor El Jardin (maps/house_abastecedor.tmx): la compra de las papas y la pregunta por "come mono".
  -- papas.compradas lo pone mandados.after_maria al terminar (si no, las lineas de despues saldrian en la misma charla)
  maria = {
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Doña María",
      text = "¡Buenas, mijo! ¿Qué se le ofrece?" },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Yo",
      text = "Buenas, Doña María. Mi mamá manda a pedirle unas papas para la olla de carne del almuerzo." },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Doña María",
      text = "Ay, qué rico, olla de carne. Mire, justo me llegaron frescas. ¿Le pongo dos kilos?" },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Yo", text = "Sí, por favor." },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Doña María",
      text = "Aquí tiene, mijo. Dígale a su mamá que me las pasa a pagar luego.", set_flag = "maria.vendio" },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Yo",
      text = "Doña María, ¿sabe por qué nos dicen come mono?" },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Doña María",
      text = "¡JAJA! No tengo ni idea. El que puede saber es Lito, vaya búsquelo a la casa y le pregunta.",
      set_flag = "lito.pista" },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "",
      text = "(Tengo las papas. Mamá espera, pero la curiosidad... ¿voy donde Lito o vuelvo a casa?)" },
    -- De noche, a pagar las papas (mision pagar_maria; mandados.after_maria la cierra al terminar)
    { when = m.mission_is("pagar_maria", "accepted"), speaker = "Yo",
      text = "Buenas noches, Doña María. Disculpe la hora, vengo a pagarle lo de las papas." },
    { when = m.mission_is("pagar_maria", "accepted"), speaker = "Doña María",
      text = "Ay, mijo, a esta hora y con la noche como está. No era para tanto, pero se lo agradezco. Son tres mil colones." },
    { when = m.mission_is("pagar_maria", "accepted"), speaker = "Yo", text = "Aquí tiene.", set_flag = "maria.pagado" },
    { when = m.mission_is("pagar_maria", "accepted"), speaker = "Doña María",
      text = "Gracias, mijo. Váyase con cuidado y dígale a su papá que aquí tiene su cuenta al día." },
    { when = m.mission_is("pagar_maria", "accepted"), speaker = "Doña María",
      text = "Y tome, llévese este machete de mi difunto. Por los Caliles de noche anda algo, mijo. Mejor no ir con las manos vacías." },
    { when = m.mission_is("pagar_maria", "accepted"), speaker = "",
      text = "(Me dio un machete. Lo saco con el clic cuando haga falta.)" },
    { when = m.all(m.mission_is("papas", "accepted"), m.flag("papas.compradas")), speaker = "Doña María",
      text = "¿Todavía por aquí, mijo? Si busca a Lito, vaya a su casa. Y no se tarde, que su mamá espera las papas." },
    { when = m.all(m.not_(m.mission_is("papas", "accepted")), m.not_(m.mission_is("pagar_maria", "accepted"))),
      speaker = "Doña María", text = "¡Buenas, mijo! Mire lo que necesite." },
  },
  -- Papa en el patio (day_npcs.lua): salta solo al acercarse con la mision `papa`; mandados.after_papa abre la de la escalera
  papa_patio = {
    { speaker = "Yo", text = "Pa, ya va a estar la comida." },
    { speaker = "Papá", text = "Mmmm ya casi voy, que tengo que apear unos limones. ¿Por qué no vas donde tu tío Enrique y le pedís prestada la escalera?" },
  },
  -- Vuelve con la escalera (day_npcs.lua): salta solo; mandados.after_papa_escalera cierra la mision y abre la de pagar
  papa_mono = {
    { speaker = "Yo", text = "Pa, aquí está la escalera." },
    { speaker = "Papá", text = "Gracias, mijo. Ahora sí puedo apear esos limones." },
    { speaker = "Yo", text = "Pa', vieras lo que me contó el tío... la historia del hombre de camisa blanca." },
    { speaker = "Papá", text = "Ah sí, acá a veces pasan cosas raras, como cuando me encontré un mono. ¿La querés escuchar?",
      choices = {
        { text = "Sí, cuéntemela", call = function() require("mandados").want_mono() end },
        { text = "Ahora no, pa" },
      } },
  },
  -- Despues de la historia del mono (o si no la quiso oir): la excusa para mandarlo al pueblo de noche
  papa_pagar = {
    { speaker = "Papá", text = "Antes de que se me olvide, mijo: ándese a pagarle a Doña María lo de las papas, que quedamos debiendo." },
    { speaker = "Papá", text = "Vaya ahora, que se hace tarde. Y ojo: el pueblo de noche no es el mismo." },
  },
  -- Hablarle de nuevo
  papa = {
    { when = m.mission_is("escalera", "accepted"), speaker = "Papá",
      text = "¿Ya fuiste donde tu tío Enrique por la escalera? Los limones no se apean solos." },
  },
  -- Volver a casa de noche (walkback.lua / simio.lua)
  simio_aparece = {
    { speaker = "", text = "(¿Qué es eso... en la entrada de los Caliles?)" },
    { speaker = "", text = "(Camina en cuatro patas... y ahora se pone de pie. Es alto. Es como lo que contó papá.)" },
    { speaker = "", text = "(Viene derecho hacia mí. No hay para dónde correr: ¡el machete, con el clic!)" },
  },
  simio_huye = {
    { speaker = "", text = "(Pegó un chillido y se fue en cuatro patas, calle de los Caliles abajo...)" },
    { speaker = "", text = "(Me tiemblan las manos. Mejor me voy rápido para la casa.)" },
  },
  -- Duelos con leyendas (duelos.lua / duelo.lua): lo que se ve al aparecer la figura y al vencerla
  enfermera_aparece = {
    { speaker = "", text = "(La puerta del Ebais está cerrada... pero hay una mujer de blanco bajando la rampa.)" },
    { speaker = "", text = "(Lleva cofia y una cruz roja en el pecho. Camina muy derecha, sin hacer ruido. Dicen que atiende a quien nadie más ve.)" },
    { speaker = "", text = "(Me mira y levanta las manos... no para curarme. ¡El machete, con el clic!)" },
  },
  enfermera_huye = {
    { speaker = "", text = "(Se deshizo como niebla, y quedó un olor a alcohol y a manzanilla.)" },
    { speaker = "", text = "(Al otro lado de la reja del Ebais, las luces se apagaron solas.)" },
  },
  sombra_aparece = {
    { speaker = "", text = "(En el patio de la escuela... esa sombra no es de nadie. Se despegó de la pared.)" },
    { speaker = "", text = "(Tiene los ojos rojos y no hace ruido al caminar. Dicen que es un alumno que se quedó después del último timbre.)" },
    { speaker = "", text = "(¡Viene! ¡El machete, con el clic!)" },
  },
  sombra_huye = {
    { speaker = "", text = "(Se estiró hasta la pared y se la tragó el corredor. Otra vez es solo un patio vacío.)" },
    { speaker = "", text = "(De lejos, el timbre de la escuela sonó solo una vez.)" },
  },
  tulevieja_aparece = {
    { speaker = "", text = "(Ese llanto no es de ningún chiquillo. Viene de entre los árboles, de arriba.)" },
    { speaker = "", text = "(Una mujer flaca, con el pelo blanco hasta el suelo y un vestido negro, se descuelga de una rama. Es la Tulevieja.)" },
    { speaker = "", text = "(Cuentan que se lleva a los que se meten solos al monte. ¡No me dejo! ¡El machete, con el clic!)" },
  },
  tulevieja_huye = {
    { speaker = "", text = "(Pegó un grito que se oyó hasta el cafetal y se subió a los árboles, a saltos.)" },
    { speaker = "", text = "(El monte quedó callado. Hasta los pájaros volvieron a cantar.)" },
  },
  llorona_aparece = {
    { speaker = "", text = "(Ese llanto sale del agua... y ahora hay una mujer de blanco parada en la orilla, con el pelo negro hasta los pies.)" },
    { speaker = "", text = "(«¡Ay, mis hijos!» Se vuelve hacia mí. No tiene miedo del río. Yo sí tengo miedo de ella. Es la Llorona.)" },
    { speaker = "", text = "(Dicen que no se le puede mirar a la cara. ¡El machete, con el clic!)" },
  },
  llorona_huye = {
    { speaker = "", text = "(Soltó un alarido que hizo callar a todos los grillos y se metió al río sin levantar una sola gota.)" },
    { speaker = "", text = "(Al rato solo quedó el agua, y un llanto muy lejos, que ya no es para mí.)" },
  },
  camisa_aparece = {
    { speaker = "", text = "(Alguien está parado en el potrero, junto a la yegua. Camisa blanca, sombrero... ¿De dónde salió, si la cerca está cerrada?)" },
    { speaker = "", text = "(Es el hombre que contó tío Enrique. Me ve y viene hacia mí, sin prisa pero sin parar.)" },
    { speaker = "", text = "(¡El machete, con el clic!)" },
  },
  camisa_huye = {
    { speaker = "", text = "(Se fue caminando hacia el fondo del potrero, y a mitad de camino ya no estaba.)" },
    { speaker = "", text = "(La yegua resopló y se echó a comer zacate. Tío Enrique tenía razón: no se supo por dónde llegó... ni por dónde se fue.)" },
  },
  -- Al llegar a casa tras vencer al simio (chequelo_day.on_start con volver.pendiente)
  mama_simio = {
    { speaker = "Mamá", text = "¡Mijo! ¿Qué te pasó? Venís blanco como un papel... ¿y ese machete?",
      choices = {
        { text = "Me salió algo en los Caliles", next = {
          { speaker = "Mamá", text = "¿En los Caliles? Ay, Dios santo... lo mismo que le pasó a tu papá." },
          { speaker = "Mamá", text = "No le digás nada a nadie todavía. Mañana hablamos con él. Andá, acostate." } } },
        { text = "Nada, mamá. Solo vine corriendo", next = {
          { speaker = "Mamá", text = "Mm. Esa cara no es de correr, mijo. Andá, acostate, que mañana hablamos." } } },
      } },
  },
  -- Vecinos del camino que apuran al jugador antes de que aparezca la luz (night_npcs.lua)
  vecino_prisa_1 = {
    { speaker = "Ño Lencho", text = "¡Mijo, apurate! Ya casi se va la luz y el monte no perdona." },
    { speaker = "Ño Lencho", text = "Seguí derecho por la calle hasta la casa de tu mamá y no te pares a hablar con nadie." },
  },
  vecino_prisa_2 = {
    { speaker = "Ña Tina", text = "Ay, mijo, ¿todavía andás por aquí? Se va a ir la luz de un momento a otro." },
    { speaker = "Ña Tina", text = "Apurate, que cuando se apague todo no vas a ver ni la mano." },
  },
  -- Despues de aceptada (mama ya no ofrece nada)
  mama = {
    -- Entrega de las papas (al entrar a la casa con las papas: mandados.on_enter_home; cierra el mandado y abre el aviso a papa)
    { when = m.all(m.mission_is("papas", "accepted"), m.flag("papas.compradas"), m.not_flag("lito.visitado")),
      speaker = "Mamá", text = "¡Las papas! Gracias, mijo. Ya mismo las echo a la olla de carne." },
    { when = m.all(m.mission_is("papas", "accepted"), m.flag("papas.compradas"), m.flag("lito.visitado")),
      speaker = "Mamá", text = "¿¡Hasta ahora llegás con las papas!? Son las tantas y el almuerzo se arruinó por andar de vago." },
    { when = m.all(m.mission_is("papas", "accepted"), m.flag("papas.compradas"), m.flag("lito.visitado")),
      speaker = "Mamá", text = "¡Estás castigado, mijo! Hoy no sales más... bueno, solo una cosa más." },
    { when = m.all(m.mission_is("papas", "accepted"), m.flag("papas.compradas")),
      speaker = "Mamá", text = "Andá a decirle a tu papá, que está en el patio, que ya casi va a estar la comida." },
    { when = m.all(m.mission_is("papas", "accepted"), m.not_flag("papas.compradas")), speaker = "Mamá",
      text = "¿Ya fuiste a El Jardín por las papas, mijo? La olla de carne no espera." },
    { when = m.mission_is("papa", "accepted"), speaker = "Mamá",
      text = "¿Ya le avisaste a tu papá? Está en el patio. Que ya casi está la comida." },
    { when = m.all(m.mission_is("papas", "done"), m.mission_is("papa", "none")), speaker = "Mamá",
      text = "Ya está la olla de carne en el fogón. Gracias por las papas, mijo." },
    { when = m.mission_is("chequelo", "accepted"), speaker = "Mamá",
      text = "Andá a la iglesia, mijo. Llevate el abrigo y que Dios te cuide." },
    { when = m.mission_is("chequelo", "night_active", "failed"), speaker = "Mamá",
      text = "Cuidate, mijo. La noche es larga." },
    { when = m.all(m.mission_is("chequelo", "none"), m.mission_is("papas", "done")), speaker = "Mamá",
      text = "Su abuela Ana preguntó por usted. Dice que tiene una historia que contarle." },
  },
  -- Casa de Abuela Ana (maps/house_ana.tmx): cuenta el chequelo y, si el jugador quiere, empieza la noche
  -- (chequelo_day.ana_wants + dialogue.on_end.abuela_ana = chequelo_day.after_ana)
  abuela_ana = {
    { when = m.mission_is("chequelo", "night_active"), speaker = "Abuela Ana",
      text = "¿Y usted qué hace aquí? ¡Váyase derechito pa' la casa de su mamá y no siga ninguna luz!" },
    { when = m.mission_is("chequelo", "done"), speaker = "Abuela Ana",
      text = "¿Vio que no era cuento, mijo? El chequelo anda. Dele gracias a Dios que llegó." },
    { when = m.all(m.not_(CAN), m.not_(m.mission_is("chequelo", "done", "night_active"))), speaker = "Abuela Ana",
      text = "Venga otro día de día, mijo, que ahorita no es hora de cuentos." },
    { when = CAN, speaker = "Abuela Ana",
      text = "Siéntese, mijo. Esta se la contaba mi mamá a mí, y ahora se la cuento yo." },
    { when = CAN, speaker = "Abuela Ana",
      text = "Una vez al año se va la luz en la quebrada. Y cuando se va, el chequelo empieza a silbar." },
    { when = CAN, speaker = "Abuela Ana",
      text = "Dicen que es un alma en pena que anda por el monte con una lucecita, buscando a quien se la siga." },
    { when = CAN, speaker = "Abuela Ana",
      text = "El que sigue esa luz no vuelve por el camino. Se lo lleva pa'l cafetal, o pa' una puerta que nunca se cierra del todo." },
    { when = CAN, speaker = "Abuela Ana",
      text = "Si oye el silbido, se queda quieto como una piedra y apaga el foco hasta que pase." },
    { when = CAN, speaker = "Abuela Ana", set_flag = "story.chequelo.heard",
      text = "Esta noche se va la luz, mijo. Si se atreve, vaya a la iglesia y vuélvase a pie a la casa de su mamá." },
    { when = CAN, speaker = "Abuela Ana", text = "¿Va a ir esta noche?",
      choices = {
        { text = "Sí, abuela, voy", call = function() require("chequelo_day").ana_wants() end, next = {
          { speaker = "Abuela Ana",
            text = "Que Dios lo acompañe. Llévese el foco y no le conteste a nadie que lo llame." } } },
        { text = "Otro día, abuela", next = {
          { speaker = "Abuela Ana", text = "Está bien, mijo. Aquí estoy cuando quiera oírla otra vez." } } },
      } },
  },
  -- Casa de Abuela Paula y Abuelo Pepe (maps/house_paula.tmx)
  abuela_paula = {
    { when = m.mission_is("chequelo", "night_active"), speaker = "Abuela Paula",
      text = "Después de las ocho no se anda por el monte, mijo. Lléveselo bien tapado y no le conteste a nadie que lo llame." },
    { speaker = "Abuela Paula", text = "Siéntese un ratito, mijo, que ya está el café. Lo colé hace nada." },
    { speaker = "Abuela Paula", text = "Estoy tejiendo la cobija nueva para su mamá. Le faltan dos cuadros todavía." },
  },
  abuelo_pepe = {
    { speaker = "Abuelo Pepe", text = "Ya no se oye el monte como antes. Cuando yo era chiquillo, de aquí se oían hasta los monos." },
    { speaker = "Abuelo Pepe", text = "El cafetal de la esquina lo sembró mi papá, y yo le acarreaba el abono en carreta. Qué tiempos." },
  },
}
