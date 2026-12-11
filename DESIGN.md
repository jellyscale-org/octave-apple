# Design

Octave's design language is **Immersive**. Its root is `octave-docs: docs/design/`, which holds the foundations, the components, each platform's rules, the reference screens (viewable offline) and the decision log. This file adapts that root to the apps in this repository.

- **The sections "Immersive", "One family" and "Voice"** are shared. They are identical in every Octave repository and change only together with the root.
- **"This repository"** is this app's own adaptation. It may change on its own, as long as it stays within the shared rules. Record each such change in the root's decision log.

## Immersive: the picture is the room

Octave shows someone's own library of films and shows, mostly in the evening with the lights down. The artwork leads, and Octave's own interface steps back until it's needed.

- **The picture is the room.** A title's picture fills the screen behind its page and behind Home's lead. Around it, the ground takes a deep tone of that title's color. Words always sit on a scrim that keeps them readable.
- **Dark only.** There is no light appearance.
- **Fewer, larger things.** Big posters and stills, little chrome, and one obvious next step on every screen.
- **Every poster is captioned.** Its title and year sit beneath it.
- **Rose means here and now:** focus, your place in a title, the play disc, and the selected tab or filter. On the TV a chosen filter takes the text tone instead. Nothing decorative is rose.
- **Focus is a rose ring with a slight lift.** Pictures grow a little (1.08) and buttons less (1.04). Nothing else moves.
- **Type:** Geist for everything, and Geist Serif only for a title set large.
- **Icons:** Phosphor, the regular weight at rest, and the fill weight for what is current or selected and for Play and Pause. Every icon has a name.
- **Calm.** Nothing moves, plays or reorders unless the viewer asked. Honor reduced motion.

## One family, native on each device

You can tell the apps are related, but they aren't the same app.

- **Shared:** the look above, the Resume button ("Resume Storm Signal", then "Season 2, episode 4 · 38 min left, ends at 10:20 PM"), captioned posters, the single-choice watch filter (All, Not watched yet, In progress), icon-only players, the voice, and the same name and icon for each thing.
- **Each device follows its own conventions for how things work:**
  - **TV:** a slim icon rail at the left edge.
  - **Phones:** a bottom tab bar, with Filter and sort in thumb reach.
  - **Web:** a light top bar over the picture.
- **Follow the device's settings** for text size, contrast, motion and captions. Every screen works at the default text size; larger sizes are best effort.

## Voice

Like a friend who runs the film club: knows the films, speaks plainly, never fusses.

- Sentence case, no exclamation marks, no "sorry".
- Say what happened, then what happens next. Never blame the viewer.
- Buttons are verbs that keep their name.
- No machinery in the main sentence: no error codes, HTTP, tokens or codecs.
- Words that come from the server (titles, names, notes) are shown as plain text and never interpreted.
- American English.

## This repository: Octave for Apple

- **Covers:** Apple TV now, and iPhone and iPad later in the same project.
- **Apple TV:** its own focus and navigation conventions are not designed yet. Until they are, follow the root's TV rules (the rail, ring plus lift, 96/54 px safe margins), and raise any conflict with tvOS conventions with the Product Designer.
- **iPhone and iPad:** a floating bottom tab bar, and Filter and sort in thumb reach. Targets are at least 44 pt. iPad may turn the tab bar into a sidebar.
- **Players:** icons only, on a scrim. Whether to use the system player is still open.
- **Icons:** Phosphor, as everywhere. Whether Apple apps use SF Symbols instead is still open.
- **Tokens:** this app keeps its own copy of the design values, which follows the root's foundations.
- **Reference screens:** the TV and phone screens in the root's `reference/`.
