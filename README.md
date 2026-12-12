# Overheard

**Keeps the conversations you have with other players, and lets you mark the good moments while you record or stream.**

You're doing a long quest with a stranger, nothing happens for twenty minutes, and then they start telling you about their job, their city, the weirdest night of their life. Overheard keeps that conversation, cleaned up, so you can read it again later, copy it, or find the exact moment in your recording.

Made by a streamer, for people who record or stream WoW.

## What it does

- **Keeps your conversations.** Say, party, raid and whispers are grouped into conversations: five minutes of silence ends one. Only the ones where you actually talked are kept, and in /say only the people who talked with you, not the whole city.
- **Mark the moment.** Press a key (Key Bindings > AddOns > Overheard) or type `/overheard mark` when the conversation gets good. The mark goes into the conversation with the exact time, so you can find it in your VOD in seconds. Add a note: `/overheard mark the night shift story`.
- **Copy it clean.** Open the window with `/overheard`, pick a conversation and copy the transcript with Ctrl+A, Ctrl+C. Turn on *Hide other players' names* and everyone else becomes Player 1, Player 2…, ready for a video.
- **Chat log always on.** WoW's own chat log (`/chatlog`, saved to `Logs\WoWChatLog.txt`) is turned on every time you log in, so nothing is lost. You can switch that off in the window.

## Commands

| Command | What it does |
|---|---|
| `/overheard` or `/heard` | Open or close the window |
| `/overheard mark [note]` | Mark this moment |
| `/overheard log on` / `off` | Turn the chat log on or off now |
| `/overheard anon on` / `off` | Hide or show other players' names in the window |

## For your editing tools

Marks are also kept in a flat list in `WTF\Account\<account>\SavedVariables\Overheard.lua` (`OverheardDB.marks`), each with the date and time to the second, the zone, your character and the note. WoW writes that file when you log out or `/reload`.

## Privacy

Everything stays on your computer, in your SavedVariables. Nothing is sent anywhere. If you publish a conversation, ask the other player first and hide their name.

---

## En español

Overheard guarda las conversaciones que tienes con otros jugadores y te deja marcar los buenos momentos mientras grabas o haces directo.

- **Guarda tus conversaciones** de decir, grupo, banda y susurros. Cinco minutos de silencio cierran una. Solo se quedan las que tú también hablaste, y en /decir solo la gente que habló contigo.
- **Marca el momento** con una tecla (Atajos > Accesorios > Overheard) o con `/overheard mark [nota]`. La marca queda con la hora exacta para encontrarla en la grabación.
- **Cópiala limpia** desde la ventana (`/overheard`) con Ctrl+A y Ctrl+C. Con *Ocultar los nombres de los demás* salen como Jugador 1, Jugador 2…
- **El registro del chat de WoW** (`Logs\WoWChatLog.txt`) se activa solo cada vez que entras.

Todo se queda en tu ordenador. Si publicas una conversación, pregunta antes al otro jugador y oculta su nombre.
