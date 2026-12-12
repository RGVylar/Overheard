# Overheard

A WoW Forever addon that saves the conversations you have with other players and lets you mark moments with a key, so you can find them later in your recording or stream.

## What it does

- **Keeps your conversations.** Say, party, raid and whispers are grouped into conversations: five minutes of silence ends one. Only the ones where you actually talked are kept, and in /say only the people who talked with you, not the whole city.
- **Mark the moment.** Press a key (Key Bindings > AddOns > Overheard) or type `/ohf mark` when the conversation gets good. The mark goes into the conversation with the exact time, so you can find it in your VOD in seconds. Add a note: `/overheard mark the night shift story`.
- **Copy it clean.** Open the window with `/ohf` (or `/overheard`), pick a conversation and copy the transcript with Ctrl+A, Ctrl+C. Turn on *Hide other players' names* and everyone else becomes Player 1, Player 2…, ready for a video.
- **Chat log always on.** WoW's own chat log (`/chatlog`, saved to `Logs\WoWChatLog.txt`) is turned on every time you log in, so nothing is lost. You can switch that off in the window.

## Commands

| Command | What it does |
|---|---|
| `/overheard`, `/ohf` or `/heard` | Open or close the window |
| `/overheard mark [note]` (or `/ohf mark`) | Mark this moment |
| `/overheard log on` / `off` | Turn the chat log on or off now |
| `/overheard anon on` / `off` | Hide or show other players' names in the window |

## For your editing tools

Marks are also kept in a flat list in `WTF\Account\<account>\SavedVariables\Overheard.lua` (`OverheardDB.marks`), each with the date and time to the second, the zone, your character and the note. WoW writes that file when you log out or `/reload`.

## Privacy

Everything stays on your computer, in your SavedVariables. Nothing is sent anywhere. If you publish a conversation, ask the other player first and hide their name.
