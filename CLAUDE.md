# Lookabout (working title)

Native iPhone app, SwiftUI + ARKit + RealityKit + MapKit. iOS 17+, no packages. A real-life adventure game map: pick the kind of day you want, go to real places, collect what you find. First region: Assynt. Castles cover all of Scotland.

## How it ships
Run `./ship.sh` on the Mac. It pulls `main`, builds, and uploads to TestFlight (internal testers only) with the Apple account signed in to Xcode. `main` must always compile. If a change could not be compiled first, say so.
This repository is public. Never commit keys, passwords, personal details or anyone's location.

## Shape of the app
- **Map**: outlined areas that change with zoom, mountains drawn as their own outlines. One adventure at a time, or everything.
- **Adventures** (`Adventures.swift`): castles, mountains, sea, people, wildlife, rocks. Mountains are one of six, not the point of the app.
- **Collection**: rocks, birds, animals, plants, places. Black and white until found, then colour. Your own photo replaces ours.
- **A landmark** (`PlaceScreen.swift`, `Mountains.swift`) opens on a full page, then its story (`TellScreen.swift`). `Tell.swift` picks what is behind each part: real ground, a voyage, a photo, a 3D mountain, a 3D building, bars to scale, a lighthouse.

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
- Do not submit to the App Store unless the owner asks.

## Models
- `ardvreck.usdz`, `broch.usdz`: real scale in metres, Y up, north is -Z. Made by `tools/model.py`.
- Mountains: 2 units wide, Y up, north is -Z. Made by `tools/mountains/relief.py` (`pip install bpy numpy scipy pillow`), which also draws the `-face.jpg` pictures. Heights from Terrain Tiles on AWS.

## Good to know
- Long map animations finish early. To turn slowly, set the camera a little at a time, as `TellScreen` does.
- The simulator cannot test AR, the camera or walking.
