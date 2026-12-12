local _, ns = ...

local L = setmetatable({}, { __index = function(_, k) return k end })
ns.L = L

-- English is the default: every key is its own text.
L.BIND_MARK = "Mark this moment"
L.BIND_TOGGLE = "Open or close Overheard"
L.TITLE_TIME = "%Y-%m-%d %H:%M"
L.ME = "Me"
L.PLAYER_N = "Player %d"
L.MARK = "MARK"
L.MARKED = "Moment marked at %s."
L.MARKED_NOTE = "Moment marked at %s: %s"
L.LOG_ON = "Chat log on: everything said is saved to Logs\\WoWChatLog.txt."
L.LOG_OFF = "Chat log off."
L.AUTO_LOG = "Turn on the chat log when I log in"
L.ANON = "Hide other players' names"
L.COPY_HINT = "Ctrl+A and Ctrl+C to copy"
L.EMPTY = "No conversations yet. Talk to someone!"
L.PICK = "Pick a conversation on the left."
L.DELETE = "Delete"
L.MARK_BUTTON = "Mark moment"
L.MESSAGES = "%d msgs"
L.HELP = {
  "/overheard or /ohf  open or close the window",
  "/overheard mark [note]  mark this moment (there's also a key for it in Key Bindings > AddOns)",
  "/overheard log on|off  chat log on or off now",
  "/overheard anon on|off  hide other players' names in the window",
}

local loc = GetLocale()
if loc == "esES" or loc == "esMX" then
  L.BIND_MARK = "Marcar este momento"
  L.BIND_TOGGLE = "Abrir o cerrar Overheard"
  L.TITLE_TIME = "%d/%m/%Y %H:%M"
  L.ME = "Yo"
  L.PLAYER_N = "Jugador %d"
  L.MARK = "MARCA"
  L.MARKED = "Momento marcado a las %s."
  L.MARKED_NOTE = "Momento marcado a las %s: %s"
  L.LOG_ON = "Registro del chat activado: todo lo que se dice se guarda en Logs\\WoWChatLog.txt."
  L.LOG_OFF = "Registro del chat desactivado."
  L.AUTO_LOG = "Activar el registro del chat al entrar"
  L.ANON = "Ocultar los nombres de los demás"
  L.COPY_HINT = "Ctrl+A y Ctrl+C para copiar"
  L.EMPTY = "Aún no hay conversaciones. ¡Habla con alguien!"
  L.PICK = "Elige una conversación a la izquierda."
  L.DELETE = "Borrar"
  L.MARK_BUTTON = "Marcar momento"
  L.MESSAGES = "%d mensajes"
  L.HELP = {
    "/overheard u /ohf  abre o cierra la ventana",
    "/overheard mark [nota]  marca este momento (también tiene tecla en Atajos > Accesorios)",
    "/overheard log on|off  activa o desactiva ahora el registro del chat",
    "/overheard anon on|off  oculta los nombres de los demás en la ventana",
  }
end

BINDING_HEADER_OVERHEARD = "Overheard"
BINDING_NAME_OVERHEARD_MARK = L.BIND_MARK
BINDING_NAME_OVERHEARD_TOGGLE = L.BIND_TOGGLE
