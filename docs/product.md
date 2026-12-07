# Mixtape product direction

## Purpose

Help a listener describe a feeling, artists, or tracks in natural language, review a proposed playlist, and save it to Apple Music or export it for Playlisty.

## First release goals

- Use authorized Apple Music library and listening information where the APIs actually allow it; let the listener control its use.
- Interpret prompts with Apple Intelligence on supported devices, then resolve suggestions against real music catalog records.
- Let the listener review and change tracks before saving a playlist.
- Export a Playlisty-compatible text file after verifying its supported format.
- Keep personal context and model processing local when practical; Apple Music catalog and synchronization require network access.

## Design principles

Make the prompt the focus and keep every flow as simple as possible. Show only the information and choices listeners need to make a playlist. Use plain, approachable language and avoid explaining internal implementation in the interface. Present a clear review state with track and artist; offer useful context only where it helps. Explain access requests, unavailable features, missing history, and unmatched tracks simply. Support accessibility, Dynamic Type, keyboard navigation, and native platform layouts. Keep the README focused on listeners; developer details belong in contributor and internal documentation.

## Boundaries and open questions

Full listening history is not assumed to be available through MusicKit. Confirm entitlements, availability, catalog access, Apple Intelligence model capabilities, privacy behavior, and Playlisty syntax against current platform documentation before implementation. Spotify is a future provider. The present app is a shell and does not implement these features yet.
