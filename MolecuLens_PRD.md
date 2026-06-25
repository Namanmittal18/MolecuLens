# MolecuLens — Product Requirements Document
### Swift Student Challenge 2026 Submission

---

## Executive Summary

**MolecuLens** is an AR-powered chemistry learning app for kids aged 8–14 that transforms any chemical formula into a living, breathing 3D molecule — floating right in front of them, in the real world. Children type (or speak) a formula, and the molecule appears in their space: correctly bonded, beautifully rendered, and deeply educational. It is not a textbook. It is not a video. It is the first time a child sees a water molecule hovering above a glass of water and genuinely understands why water is water.

---

## The Problem

Chemistry is one of the most visual sciences in existence, yet it is taught almost entirely through flat diagrams in textbooks. For kids, this creates a fundamental disconnect: they memorize symbols and structures they cannot see, touch, or relate to the real world. The result is a subject that feels abstract, intimidating, and irrelevant. MolecuLens closes that gap.

---

## Target Audience

- **Primary:** Children aged 8–14 discovering chemistry for the first time
- **Secondary:** Middle and high school students studying molecular geometry
- **Context:** Home learning, classroom use, science fairs, and curious exploration

---

## Core Design Philosophy

> **One tap. One molecule. One "wow" moment.**

Every design decision in MolecuLens flows from this principle. The app should feel like magic the first time and like a trusted learning companion every time after. Complexity hides beneath the surface. Delight is always on top.

---

## Feature Specification

### 1. Molecule Visualizer — *The Core*

**What it does:**
The user enters any valid chemical formula (H₂O, CO₂, NaCl, C₆H₁₂O₆, etc.) via a clean text input or voice. MolecuLens parses the formula, constructs the correct 3D molecular geometry using VSEPR theory data, and renders it in AR using RealityKit — anchored to a flat surface in the real world.

**What makes it exceptional:**
- Atoms rendered with accurate CPK color coding and realistic sphere-and-stick geometry
- Bond types visualized distinctly: single bonds as solid rods, double bonds as parallel rods, triple bonds as triple rods
- Smooth entrance animation: atoms fly in from space and snap into formation
- The molecule gently rotates and breathes (subtle idle animation) so it feels alive
- Pinch to scale, drag to reposition, two-finger rotate — full spatial manipulation

**Technical stack:** ARKit (world tracking) + RealityKit (rendering) + SceneKit geometry generation + custom VSEPR geometry database

---

### 2. Real-World Context Mode — *The "Wow" Feature*

**What it does:**
The user points their camera at an everyday object. MolecuLens uses Vision framework to recognize the object and surfaces the dominant molecules within it. A glass of water → H₂O appears floating above it. A lit candle → CO₂ and H₂O drift upward like real exhaust. A banana → C₆H₁₂O₆ (glucose) glows around it.

**Why this wins:**
This is the feature judges will remember. It makes the abstract viscerally concrete. A child pointing their phone at tap water and watching H₂O materialize above it will never forget what water is made of. It demonstrates ARKit, Vision, and RealityKit working in concert — exactly the kind of technical showcase the SSC rewards.

**Object-to-molecule mapping:** A curated library of ~40 everyday objects paired with their primary molecule(s), rendered contextually with a brief animated label.

---

### 3. Atom Explorer — *The Educational Depth*

**What it does:**
In AR, the user taps any atom within the floating molecule. The atom pulses, zooms slightly, and a beautiful card slides in showing:
- Element name, symbol, and atomic number
- A one-sentence "what this element does in real life" fact written for kids
- Where else this element appears (e.g., "Carbon is also in diamonds, pencils, and you")
- A color-coded periodic table tile highlighting the element's family

**Design note:** Language is always written at a Grade 4–6 reading level. No jargon. No intimidation.

---

### 4. Reaction Theater — *The Narrative Hook*

**What it does:**
A curated set of 8 iconic chemical reactions, illustrated as AR animations. The user places two molecules in their space, taps a "React" button, and watches:
- The molecules orbit each other
- Bonds break with a satisfying crack animation
- New bonds form with a bright flash
- The product molecule assembles and stabilizes

**Included reactions:**
`2H₂ + O₂ → 2H₂O` · `CO₂ + H₂O → H₂CO₃` · `Na + Cl → NaCl` · `C + O₂ → CO₂` · and four more

**Why this matters:** Reactions transform chemistry from a collection of facts into a story. Cause and effect. This feature teaches more chemistry than a textbook chapter.

---

### 5. Molecule of the Day — *The Retention Hook*

**What it does:**
Every day, MolecuLens surfaces one molecule with a story. Not just a structure — a narrative. "Today: Caffeine (C₈H₁₀N₄O₂). This is what wakes your parents up every morning. Here's how it talks to your brain." The user can view it in AR, explore its atoms, and share it.

**Design purpose:** Creates a daily return habit and reinforces that chemistry is everywhere, not just in classrooms.

---

### 6. Voice Input — *Accessibility & Delight*

**What it does:**
A microphone button lets kids speak the molecule name or formula. "Water", "carbon dioxide", "table salt" — all recognized and resolved to the correct formula automatically using a local name-to-formula dictionary supplemented by on-device NLP.

**Why it matters:** Many kids aged 8–10 struggle with spelling chemical names. Voice input removes friction and makes the app feel futuristic.

---

### 7. Molecule Library — *The Scaffolding*

**What it does:**
A browsable grid of ~60 pre-loaded molecules organized into themed collections:
- 🌊 **In Your Kitchen** — H₂O, NaCl, C₁₂H₂₂O₁₁, CH₃COOH (vinegar)
- 🌬️ **In the Air** — N₂, O₂, CO₂, Ar, O₃
- 🧬 **In Your Body** — C₆H₁₂O₆, ATP, hemoglobin (simplified)
- 🌍 **In Nature** — CH₄, SO₂, HNO₃

Each tile shows a miniature 3D render. Tapping any molecule launches it directly into AR.

**Why it matters:** A blank input field is intimidating. A curated library with real-world categories tells kids "chemistry is already all around you" before they've typed a single letter.

---

## User Experience & Interface Design

### Onboarding
A three-screen animated onboarding — no walls of text. Each screen shows a single molecule appearing in AR with one sentence of context. The final screen invites the child to try their first molecule with a pre-filled suggestion: "Try H₂O — it's water!"

### Visual Language
- Dark space-like background in AR views — molecules pop against it like stars
- Atom colors follow the universal CPK standard so the learning transfers outside the app
- Typography: SF Rounded for all UI — warm, approachable, age-appropriate
- No ads. No in-app purchases. No accounts required.

### Navigation
Three tabs only: **Explore** (free input + AR), **Discover** (library + Molecule of the Day), **React** (Reaction Theater). Clean, minimal, impossible to get lost.

---

## Technical Architecture

| Layer | Technology |
|---|---|
| AR Rendering | RealityKit 4 + ARKit 6 |
| Object Recognition | Vision framework (VNRecognizeObjectsRequest) |
| 3D Geometry | SceneKit + custom VSEPR geometry engine |
| Voice Input | Speech framework (on-device) |
| Molecular Data | Local JSON database — fully offline |
| UI | SwiftUI with custom transitions |
| Minimum Deployment | iOS 17 / iPadOS 17 |

**Fully offline.** No network calls. No API keys. No privacy concerns. Works on an airplane.

---

## What the Judges Will See

When a judge opens MolecuLens, within 30 seconds they will:

1. Type or speak "H2O"
2. Watch a water molecule materialize in front of them, rotating gently in AR
3. Point the camera at a water bottle and see H₂O appear above it automatically
4. Tap the oxygen atom and learn something they didn't know in 10 seconds
5. Put the phone down and remember this app

That is the experience the entire product is designed to produce.

---

## Why This Wins

| Criterion | MolecuLens Response |
|---|---|
| **Technical Sophistication** | ARKit + RealityKit + Vision + Speech + custom geometry engine — all Apple-native, all working in concert |
| **Originality** | No existing app does AR molecule visualization for kids at this level of polish and educational depth |
| **Real-World Impact** | Directly addresses a proven pain point in STEM education for children |
| **Design Quality** | Every interaction is age-appropriate, intuitive, and delightful — UX is a first-class citizen |
| **Apple Platform Showcase** | Showcases what is only possible on Apple hardware: on-device ML, world-class AR, SF Rounded, haptics, and voice — all offline |
| **Personal Narrative** | Chemistry is the language of everything around us. This app gives kids the dictionary. |

---

## Out of Scope (Deliberately)

The following features were considered and intentionally excluded to preserve focus and polish:

- **3D object scanning** — Photogrammetry is a different product. It dilutes the chemistry identity and adds instability.
- **Alphabet/number AR** — Generic education apps already exist. Specificity is a competitive advantage.
- **Multiplayer/SharePlay** — Impressive, but risks instability in a judged demo. Could be a v2 feature.
- **Backend or cloud sync** — Offline-first is a feature, not a limitation. It also removes all privacy risk.

---

## Success Metrics (Post-Challenge)

If MolecuLens were to ship on the App Store, success would be defined by:
- Average session length > 8 minutes (indicates genuine exploration, not one-and-done)
- Day-7 retention > 30% (Molecule of the Day driving return visits)
- "Shared a molecule" event triggered in > 40% of sessions (social proof of delight)

---

## Submission Narrative (Elevator Pitch)

> I built MolecuLens because I believe the moment a child first *sees* a molecule — not drawn in a textbook, but floating in front of them in the real world — is the moment chemistry stops being a subject and starts being a superpower. MolecuLens gives every curious kid that moment, in their bedroom, at their kitchen table, or pointing their phone at a glass of water and watching it reveal its secrets.

---

*Document version 1.0 — Swift Student Challenge 2026*
