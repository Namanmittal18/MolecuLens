# MolecuLens
### Swift Student Challenge 2026 — Product Summary

---

## What Is MolecuLens?

**MolecuLens** is an augmented reality chemistry learning app for iOS built entirely with Swift and Apple's native frameworks. It transforms any chemical formula into a living, interactive 3D molecule — anchored in the real world through your camera, explorable with your hands, and explained in language a curious 10-year-old can understand.

Type `H₂O`. Watch water materialize in the air in front of you. Tap the oxygen atom. Learn why it matters.

---

## The Problem It Solves

Chemistry is one of the most visual sciences in existence, yet it is taught almost entirely through flat diagrams on paper. For students, this creates a fundamental disconnect: they memorize symbols they cannot see, shapes they cannot touch, and reactions they cannot witness. MolecuLens closes that gap by bringing molecules out of textbooks and into the room.

---

## Who It's For

| Audience | Use Case |
|---|---|
| Children aged 8–14 | First encounter with chemistry — curiosity-driven |
| Middle school students | Studying molecular geometry and bonding |
| Parents & educators | Hands-on science at home or in the classroom |

---

## Core Features

### 🔬 Molecule Visualizer — *The Foundation*
Enter any valid chemical formula (H₂O, CO₂, NaCl, C₆H₁₂O₆, caffeine…) and watch it materialize in AR. Molecules are rendered with:
- **CPK-accurate atom colors** — the same standard used in real chemistry labs
- **Correct 3D geometry** from a custom VSEPR (Valence Shell Electron Pair Repulsion) engine
- **Distinct bond types** — single, double, and triple bonds are visually differentiated
- **Entrance animation** — atoms fly in and snap into formation
- **Idle rotation** — the molecule breathes gently so it feels alive
- **Full spatial manipulation** — pinch to scale, drag to move, pan to rotate

### 👁️ Real-World Context Mode — *The "Wow" Feature*
Point the camera at an everyday object. MolecuLens uses Apple's **Vision framework** for on-device object recognition and overlays the dominant molecule found in that object — automatically:

- Point at a glass of water → **H₂O** appears above it
- Point at a candle → **CO₂** drifts upward like real exhaust
- Point at a banana → **C₆H₁₂O₆** (glucose) glows around it
- Point at salt → **NaCl** crystallizes in front of you

A curated library of ~40 everyday objects is mapped to their primary molecules. No internet required.

### ⚛️ Atom Explorer — *The Educational Depth*
Tap any atom in the floating molecule. The atom pulses, and a card slides in showing:
- Element name, symbol, and atomic number
- A "what this element does in real life" fact written for kids
- Where else this element appears (e.g. *"Carbon is also in diamonds, pencils, and you"*)

### 📚 Molecule Library — *The Scaffolding*
A browsable collection of ~60 pre-loaded molecules organized into real-world themed categories:
- 🌊 **In Your Kitchen** — Water, Salt, Sugar, Vinegar
- 🌬️ **In the Air** — O₂, N₂, CO₂, Ozone
- 🧬 **In Your Body** — Glucose, DNA bases, ATP
- 🌍 **In Nature** — Methane, Sulfur dioxide, Ammonia

Tapping any molecule launches it directly into AR.

### 📅 Molecule of the Day
Every day, a different molecule with a story. Not just a structure — a narrative. *"Today: Caffeine (C₈H₁₀N₄O₂). This is what wakes your parents up every morning. Here's why."*

---

## Technical Architecture

| Layer | Technology |
|---|---|
| AR Rendering | RealityKit + ARKit (World Tracking + Plane Detection) |
| Object Recognition | Vision framework (`VNClassifyImageRequest`) |
| 3D Geometry | Custom VSEPR geometry engine (procedural RealityKit meshes) |
| Molecular Data | Local JSON database — **fully offline**, no network calls |
| Concurrency | Swift 6 structured concurrency (`async/await`, `Task.detached`) |
| UI | SwiftUI + UIKit bridge (`UIViewRepresentable`) |
| Haptics | `UIImpactFeedbackGenerator` for tactile atom-tap feedback |
| Minimum Target | iOS 16 / iPadOS 16 |

**Everything runs on-device.** No API keys. No accounts. No privacy risk. Works on a plane.

---

## Engineering Highlights

- **Custom VSEPR 3D Engine** — Dynamically computes atom positions for any formula not in the pre-loaded database using valence electron counts, bond angles, and molecular geometry rules. The app can render molecules it has never seen before.

- **iOS 16-Compatible Cylinder Geometry** — `MeshResource.generateCylinder` is iOS 18+. A custom `MeshDescriptor`-based cylinder generator was built from scratch to produce correct bond geometry on any supported device.

- **ARFrame Retention Prevention** — A common pitfall in ARKit is retaining `ARFrame` objects in closures, which blocks the camera pipeline and causes severe frame drops. The architecture extracts only the raw `CVPixelBuffer` synchronously before any async dispatch, ensuring the camera never stalls.

- **Swift 6 Full Concurrency** — The entire codebase compiles at Swift 6 strict concurrency. Actor isolation is carefully managed: RealityKit entities are `@MainActor`, Vision processing runs via `Task.detached` with `@unchecked Sendable` pixel buffer wrappers, and no `@Published` mutations happen during SwiftUI render passes.

- **Callback-Closure AR Bridge** — The `UIViewRepresentable` bridge uses closure callbacks (`onPlaceRequested`, `onClearRequested`) wired in `makeUIView` rather than reactive state in `updateUIView`, completely eliminating the "Publishing changes from within view updates" feedback loop.

---

## User Experience Principles

- **One tap. One molecule. One "wow" moment.** — Every design decision serves this principle
- SF Rounded typography throughout — warm, approachable, age-appropriate
- No ads. No in-app purchases. No required accounts
- Onboarding in three screens, no walls of text
- Navigation: three tabs only — **Explore**, **Discover**, **React** — impossible to get lost
- AR Coaching Overlay helps users find a flat surface before placement
- Full gesture suite: tap (atom select), pinch (scale), pan (rotate), two-finger drag (reposition)

---

## What a Judge Experiences in the First 60 Seconds

1. Open the app → coaching overlay appears, prompting to find a flat surface
2. Type `H2O` → a water molecule materializes and begins slowly rotating
3. Tap the oxygen atom → card slides up: *"Oxygen: makes up 21% of the air you're breathing right now"*
4. Switch to Context Mode → point camera at a water bottle → H₂O appears above it automatically
5. Open the Discover tab → browse molecules by category, tap glucose → it launches into AR
6. Put the phone down and remember this app

---

## Personal Motivation

> I built MolecuLens because I believe the moment a child first *sees* a molecule — not drawn on paper, but floating in front of them in the real world — is the moment chemistry stops being a subject and starts being a superpower. Every kid deserves that moment. MolecuLens gives it to them wherever they are: in their bedroom, at the kitchen table, or just pointing their phone at a glass of water and watching it reveal its secrets.

---

## Why This Stands Out

| Criterion | MolecuLens |
|---|---|
| **Technical Depth** | ARKit + RealityKit + Vision + custom geometry engine + Swift 6 concurrency — all Apple-native, all working in concert |
| **Originality** | No existing app does AR molecule visualization for children at this level of polish and educational depth |
| **Real-World Impact** | Directly addresses a proven gap in STEM education for children |
| **Apple Platform Showcase** | On-device ML, world-class AR, haptics, SF Rounded — showcases what is only possible on Apple hardware |
| **Design Quality** | Every interaction is age-appropriate, intuitive, and delightful |
| **Offline First** | Fully self-contained — no network, no privacy concerns, works anywhere |

---

*MolecuLens — Swift Student Challenge 2026*
