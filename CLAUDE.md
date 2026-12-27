# Lookabout (working title)

Native iPhone app, SwiftUI + ARKit + RealityKit + MapKit. iOS 17+, no packages. A real-life adventure game map: pick the kind of day you want, go to real places, collect what you find. First regions we wrote up: Assynt, the Scottish Borders, and the road between them. Everywhere else in Scotland works from what is looked up. **The app is for whoever is holding it.** Never build in one person's home, route or trip: it goes by where they are and where they say they are going. Castles cover all of Scotland.

## How it ships
Run `./ship.sh` on the Mac. It pulls `main`, builds, and uploads to TestFlight (internal testers only) with the Apple account signed in to Xcode. `main` must always compile. If a change could not be compiled first, say so.
This repository is public. Never commit keys, passwords, personal details or anyone's location.

## Shape of the app
- **Map** (`MapScreen.swift`, `GameMap.swift`, `Mist.swift`): an `MKMapView`, not the SwiftUI map, because it has to stay smooth. The ground is under mist until you go there. It is cut into patches about 1.2 km across (`Patches`); entering one clears all of it. Reaching a place clears further, by how far you would see from it (`Place.sight`). `Height` decides what shows at each zoom. `shade.bin` is our own hill shading.
- **Who is out** (`Party`): two of us, me and my camera, with the kids. It changes what comes first, never what you can do.
- **Around** (`Around.swift`): the one idea of where we are talking about. It follows the phone in steps of about 2 km, or stays on a town somebody looked up. Today, the stories and "round here" all sort by it. Never default to one region.
  - On the move, "Coming up" shows what is ahead. Going past in a car never counts as a visit.
  - `World.loadNearby` asks Wikipedia about a square about 11 km across, never the exact spot. `Near` decides what is worth showing. These are `Region.nearby`, and do not count in the collection (`Region.known` does).
  - "Where are you going?" (`Around.go`) asks Apple for the road, looks up the squares along it, and picks the best stop in each stretch (`pickStops`).
- **Road** (`Road.swift`): places written up in the Highlands and Perthshire.
- **Today** is the front door (`Outings.swift`): days out with stops in order, nearest first. A day out is an `Adventure` with a `Trip`. Its stops are numbered on the map. Families first.
- **Log** (`LogScreen.swift`): one entry per day, made from visits, finds, notes and steps. It stores nothing of its own.
- **Stories shelf** (`StoriesRow.swift`): one line per story, opening straight into it. Also holds `ThrustView` and `DotsView`, the moving illustrations.
- **Borders** (`Borders.swift`): Melrose, the Eildons, Manor, Traquair, Grey Mare's Tail, Siccar Point.
- **Peebles** (`Peebles.swift`): the second place we have written up. `Region.local` is everything written by us. Valley outlines come from `tools/mountains/valleys.py`.
- **Adventures** (kinds of day): castles, mountains, beaches, birds, flowers, animals, people, rocks. One at a time on the map.
- **Collection**: 131 things to find, numbered. First by place (`RegionsRow`, `RegionPage`), then by kind. Secrets are one of a kind, each in one place, and have no photo rather than a wrong one. Photos are always in full colour; a yellow tick means found. Your own photo goes on the map where you took it.
- **Search**: finds and saves any place, even in the mist. Beaches come from Apple Maps as you look around (`BeachFinder`); only ones you save or reach are kept. Castles, bird places and gardens are looked up on Wikipedia by name (`Castles.swift`, `Wider.swift`).
- **A landmark** opens on a full page, then its story (`TellScreen.swift`, `Tell.swift`).
- In a debug build, press and hold the map to pretend you are there.

## Design
- Black, white and grey, plus one colour: gorse yellow (`Paper.gorse`). It means "go here next" or "you found this", and nothing else. One yellow button to a screen (`GoButton`). No blue in the interface.
- Never drain a photo of colour. The map itself stays grey, and `MapColour` draws the few coloured things over it.
- System fonts, big type, few words. No eye lists, no lists you cannot act on. Things to look for are collectables.
- The owner asked for no safety warnings (26 Dec 2026).

## Rules
- No invented stories, characters, scores, streaks or badges.
- Every fact, and every story, needs a source on its place. Legends and arguments are marked. The rebuilt castle and broch say that part is a guess.
- No accounts, analytics or uploads. Drawings, photos and trails stay on the phone. Only a rough area is sent, to look places up.
- Not branded as Scotland. Scotland is the first place, not the identity.
- Castle positions, photos and text are looked up (`World.swift`), never typed from memory. Always show photo and text credits.
- Clachtoll cemetery is left out on purpose.
- A Munro app with leaderboards and community is a separate, later app. Hills stay here as one kind of day.
- Do not submit to the App Store unless the owner asks.

## Models
- `ardvreck.usdz`, `broch.usdz`: real scale in metres, Y up, north is -Z. Made by `tools/model.py`.
- `calda.usdz`, `xcraft.usdz`: real scale in metres. Made by `tools/more.py`. `Pose` can set night and fire.
- Mountains: 2 units wide, Y up, north is -Z. Made by `tools/mountains/relief.py` (`pip install bpy numpy scipy pillow`), which also draws the `-face.jpg` pictures. `shade.py` makes `shade.bin` and `mist.png`, `shapes.py` makes `areas.json`. Heights from Terrain Tiles on AWS.

## Good to know
- Long map animations finish early. To turn slowly, set the camera a little at a time, as `TellScreen` does.
- The simulator cannot test AR, the camera or walking.
