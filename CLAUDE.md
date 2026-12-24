# Lookabout (working title)

Native iPhone app, SwiftUI + ARKit + RealityKit + MapKit. iOS 17+, no packages. Families explore real places. First region: Assynt.

## How it ships
Run `./ship.sh` on the Mac. It pulls `main`, builds, and uploads to TestFlight (internal testers only) with the Apple account signed in to Xcode. `main` must always compile. If a change could not be compiled first, say so.
This repository is public. Never commit keys, passwords, personal details or anyone's location.

## Then check on the phone
- Map: pins sit on the real places; hills are 3D.
- Look around: hill names sit on the right hills. North is `.gravityAndHeading` (-Z north, +X east).
- Ardvreck and broch: 3D view loads, numbers sit on the right parts, small and full size both place in AR, stair tower is at the south-east.
- Notebook: a drawing survives closing the app.

## Rules
- No invented stories, characters, scores, streaks or badges. Kind, plain and calm.
- Every fact, and every story in `Stories.swift`, needs a source in `Content.swift`. Say what is known and what is a guess.
- System fonts and standard controls. No decoration for its own sake.
- No accounts, analytics or uploads. Drawings and location stay on the phone.
- Not branded as Scotland. Scotland is the first place, not the identity.
- Castles are listed by name in `Castles.swift`. Positions, photos and introductions are looked up (`World.swift`), never typed from memory. Always show photo credits.
- Do not submit to the App Store unless the owner asks.

## Models
`ardvreck.usdz` and `broch.usdz` are at real scale in metres, Y up, north is -Z. Made by `tools/model.py` (Blender's Python module, `pip install bpy`; edit the output paths at the top of its save calls first).
