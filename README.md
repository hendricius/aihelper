# AIHelper

A macOS menu-bar app for fast voice transcription and AI text formatting. Record with a
global hotkey, get an instant transcription, and optionally reformat it into a clean email
or casual message — all from the menu bar. It also ships with a **built-in Hyper Key**
(Caps Lock → ⌃⌥⌘⇧), so you don't need a separate Hyperkey app. Bring your own API key.

**Open source · MIT licensed · created by Hendrik Kleinwächter.**

<p align="center">
  <img src="docs/screenshots/hero.png" width="840" alt="AIHelper on macOS: the menu-bar popover with recording controls and your development machines, next to the Settings window, on a macOS desktop">
</p>

## Download

Grab the latest pre-built app from the [Releases page](https://github.com/hendricius/aihelper/releases),
unzip it, and drag `AIHelper.app` into `/Applications`.

It's signed with a Developer ID and notarized by Apple, so it opens normally — no Gatekeeper
workaround needed.

Prefer to build it yourself? See [Setup](#setup).

## Recording shortcut · built-in Hyper Key

Every global shortcut uses **⌃⌥⌘⇧** (Control-Option-Command-Shift) plus a letter — for example
**⌃⌥⌘⇧R** to record. That five-finger chord is awkward on its own, so AIHelper has a built-in
**Hyper Key** that's **on by default**: it remaps **Caps Lock** to act as ⌃⌥⌘⇧. With it enabled
you just press:

- **Caps Lock + R** — start / stop recording
- **Caps Lock + E** — reformat your dictation into an email reply
- **Caps Lock + T** — reformat into a casual message to a friend
- **Caps Lock + C** — open clipboard history
- **Caps Lock + N** — start / stop recording a meeting

This replaces the separate [Hyperkey](https://hyperkey.app) app — no extra tool needed. While the
Hyper Key is on, Caps Lock no longer toggles caps (hold Shift to type capitals), and normal Caps
Lock behavior is restored automatically when you quit AIHelper. You can turn it off any time in
**Settings → Hyper Key**.

One thing macOS decides for every app: while a **password field** is focused, Secure Input hides
the keyboard from everything else, so Caps Lock shortcuts pause until you leave the field. AIHelper
says so in its menu bar popover and under **Settings → Hyper Key** instead of going quiet.

## Features

- ⌨️ Built-in **Hyper Key** (on by default): Caps Lock becomes ⌃⌥⌘⇧, so **Caps Lock + R** records — no separate Hyperkey app needed
- 🎙️ One-click / global-hotkey audio recording (`⌃⌥⌘⇧R`)
- ✍️ AI transcription — **OpenAI by default**; just add your OpenAI API key and you're set (AI Coordinator is also supported)
- 📧 Reformat dictation into a professional email reply, with your **own custom email formatting prompt**
- 💬 **Informal mode** — turn dictation into a casual message to a friend (`⌃⌥⌘⇧T`)
- 🛑 **Stop word**: say a word like *"over"* and recording stops automatically, then the text is inserted right at your cursor
- 🗣️ Hands-free recording: start with a wake word too (speech recognition runs locally)
- 👥 **[Meeting transcription](#meeting-transcription)** (`⌃⌥⌘⇧N`) — records your microphone and whatever your Mac plays, so it works in Zoom, Meet, Teams, Slack or FaceTime without a bot joining the call; stop it and you get a transcript that says who said what
- 🖥️ **Development Machines** overview — every host from your `~/.ssh/config`, with one-click copy / Terminal / browser
- 🧠 Custom vocabulary to improve spelling of names and technical terms
- 📋 Clipboard history manager (`⌃⌥⌘⇧C`)
- 📸 **[Screenshot Notes](#screenshot-notes)** — grab the front window (`⌃⌥⌘⇧A`), drag boxes on the frozen image and dictate a note per box; `⌃⌥⌘⇧D` turns the whole session into a PDF on your clipboard, ready to paste into Claude, ChatGPT or an agent. Keeps a history of recent sessions so you can export one again
- ☕ **Keep Awake** — a built-in [Caffeine](https://www.caffeine-app.net/): keep your Mac awake so the screen won't lock, for a chosen 1–5 hours or until you turn it off, so you don't need the separate Caffeine app. It carries on after the app restarts. The menu-bar mic fills in while it's active, like Caffeine's full cup
- 📜 Transcription history with audio playback and full API debug logging — a growing archive of your own voice and phrasing (handy for, say, training a voice clone of yourself later)

## Screenshots

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/settings-api.png" alt="API settings with provider picker and masked keys"><br>
      <b>Bring your own key</b> — OpenAI by default, AI Coordinator also supported. Pick the active provider and paste the matching key.
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/history-debug.png" alt="Transcription history entry expanded to show the raw text, formatted output, and API call log"><br>
      <b>History + full API debug logging</b> — raw dictation, formatted output, timings, and every API call (endpoint, status, response) for each transcription.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/development-machines.png" alt="Development Machines list parsed from ~/.ssh/config"><br>
      <b>Development Machines</b> — every host from your <code>~/.ssh/config</code>, with one-click copy <code>ssh</code>, open in Terminal, or open in the browser.
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/wake-word.png" alt="Wake word settings for hands-free recording"><br>
      <b>Hands-free wake word</b> — say a word to start recording. Speech recognition runs locally on your Mac.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/hyper-key.png" alt="Hyper Key settings remapping Caps Lock to Control-Option-Command-Shift"><br>
      <b>Built-in Hyper Key</b> — Caps Lock becomes ⌃⌥⌘⇧, so <b>Caps Lock + R</b> records — no separate Hyperkey app needed.
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/clipboard-history.png" alt="Clipboard history window"><br>
      <b>Clipboard history</b> — a searchable history of what you copied, opened with <code>⌃⌥⌘⇧C</code>.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/keep-awake.png" alt="Keep Awake settings with the keep-awake toggle, live countdown, and 1–5 hour duration picker"><br>
      <b>Keep Awake (built-in Caffeine)</b> — replaces the classic <a href="https://www.caffeine-app.net/">Caffeine</a> app: keep your Mac awake so the screen won't lock, for a chosen 1–5 hours (then it sleeps normally again) or until you turn it off.
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/keep-awake-menubar.png" alt="The menu-bar microphone changes from outline to filled when Keep Awake is on"><br>
      <b>Glanceable menu-bar icon</b> — the mic fills in while Keep Awake is on, like Caffeine's full cup.
    </td>
  </tr>
</table>

### Screenshot Notes

Grab the window in front of you with `⌃⌥⌘⇧A`, drag a box around whatever needs explaining and
type or dictate a note per box. `⌃⌥⌘⇧D` hands the whole session to an agent as a PDF.

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/screenshot-notes-quick.png" alt="A frozen browser page with a marked area and a small note popup beside it"><br>
      <b>Mark it, say what is wrong</b> — the page freezes, you drag a box, the popup takes the note. <code>↩</code> saves it and drops you back in the browser.
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/screenshot-notes-editor.png" alt="The Screenshot Notes editor showing a captured page with two numbered areas and their notes"><br>
      <b>The editor</b> (<code>⌃⌥⌘⇧M</code>) — every capture in the session, its numbered areas, the note for each, and one task for the agent.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/screenshot-notes-review.png" alt="The Review and Export tab rendering the notes file the agent receives"><br>
      <b>See what the agent gets</b> — the review tab renders the notes file before you hand it over, as Markdown or PDF.
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/screenshot-notes-history.png" alt="The Screenshot Notes History window listing recent sessions with Copy PDF buttons"><br>
      <b>Sessions stay around</b> — copy an older session's PDF again, send it to an agent, or reopen it to add more.
    </td>
  </tr>
</table>

### Meeting transcription

Press `⌃⌥⌘⇧N` (Caps Lock + N) when a call starts and again when it ends — or use **Record** in the
menu-bar popover. Nothing joins the call: AIHelper records two tracks, your microphone and the audio
your Mac plays, so every call app works the same, as do videos and in-person meetings.

When you stop, AIHelper finds the speech in each track, works out who is speaking, sends each turn
to your transcription provider (AI Coordinator when it has a key, otherwise the active provider) and
puts the parts back together in order. Your microphone is *Me*; the people on the call become
*Speaker 1*, *Speaker 2*, … (in person, everyone around the microphone does). Rename a speaker once
and the whole transcript follows. If the microphone also picked up the call through your speakers,
those duplicate lines are dropped.

Telling speakers apart runs on your Mac with [FluidAudio](https://github.com/FluidInference/FluidAudio)
(pyannote and WeSpeaker models on the Neural Engine); no audio is sent anywhere for it. The models
download once from Hugging Face on your first meeting. It needs macOS 15 or later, and can be switched
off in the Meetings window; without it the transcript says *Me* and *Them*. Transcripts live in **Meetings** (from the popover), one folder each
under `~/Library/Application Support/AIHelper/Meetings` with a `transcript.md` you can hand to an
agent. The audio is deleted once every part is transcribed, unless you choose to keep it.

Tell people when you record them: in many countries, Germany included, recording a conversation
without consent is against the law.

## Requirements

- macOS 14.0 (Sonoma) or later
- An API key for at least one provider:
  - **OpenAI** — get a key at <https://platform.openai.com/api-keys>
  - **AI Coordinator** — get a key at <https://aicoordinator.spacebread.dev>
- To build from source: Xcode 15.0 or later

## Choosing a provider (bring your own key)

By default AIHelper uses **OpenAI** — just open **Settings → API**, paste in your OpenAI API key,
and transcription works. If you'd rather use **AI Coordinator**, enter that key instead and switch
the **Active Provider**. The active provider is used for both transcription and formatting. Both
providers speak the same OpenAI-compatible API shape; only the endpoint, key, and model differ.

## Development Machines

If you SSH into dev boxes or VMs, **Settings → Development Machines** lists every host from your
`~/.ssh/config`. Each row gives you one-click actions to copy the `ssh` command, open it in a new
Terminal tab, or open it in your browser — and you can mark one as the default target for screenshot
transfer. Nothing is sent anywhere; it just reads your local SSH config.

## Customizing transcription

- **Custom vocabulary** (`Settings → Vocabulary`) — add names and technical terms so they're spelled correctly.
- **Stop word** (`Settings → Stop Word`) — pick a word like *"over"*; when you say it, recording stops and the text is inserted at your cursor (optionally pressing Enter for you).
- **Email & message prompts** (`Settings → Email`) — write your own formatting prompt with `{{selected_text}}` and `{{transcription}}` placeholders.
- **History** (`Settings → History`) — every transcription is kept with its audio and full API logs: a personal archive of how you speak and write.

## Setup (build from source)

1. Clone the repository:
   ```bash
   git clone https://github.com/hendricius/aihelper.git
   cd aihelper
   ```

2. (Optional) Preload an API key from a `.env` file:
   ```bash
   cp .env.example .env
   ```
   Edit `.env` and fill in the key(s) for the provider(s) you use:
   ```
   OPENAI_API_KEY=sk-your-openai-key-here
   AIC_API_KEY=your-aicoordinator-key-here
   ```
   `make load-env` (run automatically by `make build`) writes these into the app's settings.
   You can also just type the key(s) into the app: **Settings → API**.

3. Build and run:
   ```bash
   make open
   ```

## Available commands

| Command | Description |
|---------|-------------|
| `make build` | Build the debug version |
| `make open` | Build and launch the app |
| `make clean` | Clean build artifacts |
| `make install` | Install to /Applications |
| `make load-env` | Load API key(s) from `.env` into the app's settings |

## Permissions

- **Microphone** — required for audio recording (System Settings → Privacy & Security → Microphone)
- **Accessibility** — required for the global keyboard shortcuts (System Settings → Privacy & Security → Accessibility)
- **Input Monitoring** — required for the built-in Hyper Key (Caps Lock → ⌃⌥⌘⇧)
- **Speech Recognition** — required for the wake-word / stop-word hands-free mode (runs locally)
- **Screen Recording** — required for Screenshot Notes (System Settings → Privacy & Security → Screen Recording)
- **System Audio Recording** — required for meeting transcription to hear the other people on the call; macOS asks on your first meeting (System Settings → Privacy & Security → Screen & System Audio Recording). Needs macOS 14.2 or later; on older systems only your microphone is recorded

## Project structure

```
AIHelper/
├── AIHelperApp.swift                  # Entry point, menu bar setup
├── AppDelegate.swift                  # App lifecycle, global hotkeys
├── ContentView.swift                  # Menu-bar popover UI
├── SettingsView.swift                 # Settings (API, vocabulary, wake/stop word, hyper key, dev machines, history, about)
├── HyperKeyManager.swift              # Built-in Caps Lock → ⌃⌥⌘⇧ hyper key
├── SecureInputMonitor.swift           # Notices when a password field (Secure Input) silences the hyper key
├── CaffeineManager.swift              # Keep Awake (IOKit power assertion, 1–5h or until turned off)
├── APIProvider.swift                  # OpenAI / AI Coordinator provider abstraction
├── WhisperService.swift               # Audio transcription (provider-routed)
├── FormattingService.swift            # Email / message formatting (provider-routed)
├── TranscriptionServiceRouter.swift   # Transcription routing + timeout
├── RecordingManager.swift             # Orchestrates recording + transcription
├── WakeWordDetector.swift / StopWordDetector.swift  # Hands-free recording
├── SSHConfigParser.swift              # Parses ~/.ssh/config for Development Machines
├── DevelopmentMachines*.swift         # Development Machines list (from ~/.ssh/config)
├── ClipboardHistory*.swift            # Clipboard history manager
├── ScreenCaptureService.swift         # Captures the frontmost window (+ browser tab URL)
├── QuickCapture*.swift / QuickNoteHUD.swift  # Freeze, drag an area, small note popup
├── ScreenshotAnnotation*.swift        # Full editor for screenshots and notes
├── ScreenshotNotesStore.swift         # The session being collected (folder + session.json)
├── ScreenshotHistory*.swift           # Recent sessions: export again, reopen, delete
├── ScreenshotSessionExporter.swift    # notes.md / PDF / ZIP for any session folder
├── ScreenshotPDFExporter.swift / ScreenshotMarkdownExporter.swift
├── AgentHandoffService.swift          # Hands a session to Claude Code locally or on a VM
├── DictationController.swift          # Push-to-talk dictation for note fields
└── Models/                            # Data models
```

## License

MIT — see [LICENSE](./LICENSE).
