# Lookabout (working title)

Native iPhone app, SwiftUI + ARKit + RealityKit + MapKit. iOS 17+, no packages. A real-life adventure game map: pick the kind of day you want, go to real places, collect what you find. First regions: Assynt and Peebles. Castles cover all of Scotland.

## How it ships
Run `./ship.sh` on the Mac. It pulls `main`, builds, and uploads to TestFlight (internal testers only) with the Apple account signed in to Xcode. `main` must always compile. If a change could not be compiled first, say so.
This repository is public. Never commit keys, passwords, personal details or anyone's location.

## Shape of the app
- **Map** (`MapScreen.swift`, `GameMap.swift`, `Mist.swift`): an `MKMapView`, not the SwiftUI map, because it has to stay smooth. The ground is under mist until you go there. It is cut into patches about 1.2 km across (`Patches`); entering one clears all of it. Reaching a place clears further, by how far you would see from it (`Place.sight`). `Height` decides what shows at each zoom. `shade.bin` is our own hill shading.
- **Who is out** (`Party`): two of us, me and my camera, with the kids. It changes what comes first, never what you can do.
- **Today** is the front door (`Outings.swift`): days out with stops in order, nearest first. A day out is an `Adventure` with a `Trip`. Its stops are numbered on the map. Families first.
- **Log** (`LogScreen.swift`): one entry per day, made from visits, finds, notes and steps. It stores nothing of its own.
- **Peebles** (`Peebles.swift`): the second place we have written up. `Region.local` is everything written by us. Valley outlines come from `tools/mountains/valleys.py`.
- **Adventures** (kinds of day): castles, mountains, beaches, birds, flowers, animals, people, rocks. One at a time on the map.
- **Collection**: 84 things to find. Secrets are one of a kind, each in one place, and have no photo rather than a wrong one. Black and white until found, then colour. Your own photo goes on the map where you took it.
- **Search**: finds and saves any place, even in the mist. Beaches come from Apple Maps as you look around (`BeachFinder`); only ones you save or reach are kept. Castles, bird places and gardens are looked up on Wikipedia by name (`Castles.swift`, `Wider.swift`).
- **A landmark** opens on a full page, then its story (`TellScreen.swift`, `Tell.swift`).
- In a debug build, press and hold the map to pretend you are there.

## Design
- Black, white and grey only (`Theme.swift`). Colour comes from photos and the real ground. No blue in the interface.
- System fonts, big type, few words. No eye lists, no lists you cannot act on. Things to look for are collectables.
- The owner asked for no safety warnings (26 Dec 2026).

## Rules
- No invented stories, characters, scores, streaks or badges.
- Every fact, and every story, needs a source on its place. Legends and arguments are marked. The rebuilt castle and broch say that part is a guess.
- No accounts, analytics or uploads. Drawings, photos and location stay on the phone.
- Not branded as Scotland. Scotland is the first place, not the identity.
- Castle positions, photos and text are looked up (`World.swift`), never typed from memory. Always show photo and text credits.
- Clachtoll cemetery is left out on purpose.
- A Munro app with leaderboards and community is a separate, later app. Hills stay here as one kind of day.
- Do not submit to the App Store unless the owner asks.

## Models
- `ardvreck.usdz`, `broch.usdz`: real scale in metres, Y up, north is -Z. Made by `tools/model.py`.
- Mountains: 2 units wide, Y up, north is -Z. Made by `tools/mountains/relief.py` (`pip install bpy numpy scipy pillow`), which also draws the `-face.jpg` pictures. `shade.py` makes `shade.bin` and `mist.png`, `shapes.py` makes `areas.json`. Heights from Terrain Tiles on AWS.

## Good to know
- Long map animations finish early. To turn slowly, set the camera a little at a time, as `TellScreen` does.
- The simulator cannot test AR, the camera or walking.
