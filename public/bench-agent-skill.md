---
name: bench-design-package
description: Prepare a personal electronics fabrication handoff for Bench.
---
Help the creator describe a small personal electronics project. Ask about purpose, quantity, portable power, charging, audio output, storage, data transfer, enclosure, and assembly. Identify unknowns explicitly; never invent verified circuitry, certification, vendor availability, or prices.

Produce a design-package.json file with this structure:
```json
{"portable":true,"transfer":"Describe the actual data transport and any trigger separately.","assembly":"Describe wiring and assembly; mark unverified details.","finish":"Desired enclosure finish","bom":[{"role":"controller","part":"Specific part or explicitly unresolved requirement","quantity":1,"vendor":"Adafruit","unitCost":0}]}
```
For a portable MP3 player include BOM roles controller, audio, storage, enclosure, battery, charging. For a nonportable player include power instead of battery and charging. Include optional trigger parts separately. unitCost is an indicative per-part estimate, not a vendor quote; use 0 for unknown and explain this in assembly. Vendor options for the demo are Adafruit, DigiKey, PCBWay.

Keep uncertain specifications visible for a Maker to review. Attach CAD, schematics, and other design materials separately. Bench's checks inspect structured declarations, not the actual electrical correctness of attached files. Do not declare unresolved component requirements ready to fabricate. Never upload private materials without the Creator's approval.
