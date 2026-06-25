# Fineed – Mobile Job Search App  
**High-Fidelity UI Design Document**

---

## 1. Product Overview

**Product Name:** Fineed  
**Platform:** iOS / Android (Mobile-first)  
**Category:** Job Search & Career Platform  

### 1.1 Vision
Fineed enables users to discover, apply, and track job opportunities effortlessly through a clean, modern, and intuitive mobile interface.

### 1.2 Core Goals
- Simplify job discovery.
- Enable one-tap job applications.
- Provide a clean and engaging user experience.
- Offer profile management and application tracking.

---

# 2. Design Language

## 2.1 Visual Style

- **Modern**
- **Minimal**
- **Rounded UI elements**
- **Soft shadows**
- **Bold highlight color**
- Friendly illustration-based onboarding

---

## 2.2 Color Palette

| Purpose | Color | Hex |
|----------|--------|------|
| Primary Accent | Lime Green | `#C5E64E` (approx) |
| Background Light | Soft Grey | `#F5F5F5` |
| White Surface | White | `#FFFFFF` |
| Text Primary | Dark Grey | `#1C1C1E` |
| Text Secondary | Medium Grey | `#6E6E73` |
| Button Dark | Navy/Black | `#0F172A` |
| Error | Red | `#EF4444` |

**Usage:**
- Lime green for CTA buttons, active tabs, and highlights.
- Neutral white backgrounds.
- Rounded black buttons for floating actions.

---

## 2.3 Typography

**Font Family:** Sans-serif (SF Pro / Inter / Poppins)

### Hierarchy

| Element | Size | Weight |
|----------|------|---------|
| App Title | 24–28pt | Bold |
| Section Titles | 18–20pt | Semi-Bold |
| Body Text | 14–16pt | Regular |
| Caption | 12–13pt | Medium |
| Button Text | 14–16pt | Semi-Bold |

---

# 3. Layout System

## 3.1 Grid

- 4pt spacing system
- 16pt horizontal padding
- Card-based layout
- Rounded corners (12–20px)

## 3.2 Components Styling

- Rounded text fields
- Shadow-based cards
- Circular profile images
- Floating round action buttons
- Bottom navigation bar

---

# 4. Screen Breakdown

---

# 4.1 Splash Screen

### Elements:
- Lime green full background
- Centered app name: **Fineed**
- Minimal UI
- iOS-style status bar

### Purpose:
Brand recognition and smooth entry animation.

---

# 4.2 Onboarding Screens (3 Screens)

### Layout:
- Illustration (top)
- Title
- Subtitle
- Skip option
- Floating circular next button (bottom-right)

---

### Screen 1:
**Title:** Find your dream job now here  
Illustration: Girl working on laptop

### Screen 2:
**Title:** Easy To Apply on Mobile App  
Illustration: Person holding phone

### Screen 3:
**Title:** Over 4,000 Jobs Waiting For You  
Illustration: Job dashboard

---

## Interaction:
- Swipe horizontally
- Skip button bottom-left
- Circular next CTA bottom-right

---

# 4.3 Authentication Screens

---

## 4.3.1 Login Screen

### Layout:
- Title: “We Say Hello!”
- Email input
- Password input
- Forgot password
- Lime “Log In” button
- Social login (Google, Instagram, Twitter)
- “Sign up” link at bottom

### Input Fields:
- Rounded
- Light grey background
- Icon inside left

---

## 4.3.2 Sign Up Screen

### Fields:
- Name
- Phone Number
- Create Password
- Re-type Password

### CTA:
- Lime “Sign Up” button
- Social sign-up options

---

# 4.4 Home Screen

### Top Bar:
- Menu icon (left)
- Title: Home
- Profile avatar (right)

### Search Section:
- Rounded search field
- Filter icon button (dark circle)

---

## Sections:

### 1. Recommended
- Horizontal scroll job cards
- Image preview
- Job title
- Salary range

### 2. Recently Post
- Vertical job list
- Company logo
- Job title
- Tag: Applied / New

---

## Bottom Navigation

Icons:
- Home
- Search
- Notifications
- Profile

Active state:
- Lime color
- Slight highlight

---

# 4.5 Job Detail Screen

### Layout:
- Large header image
- Job title
- Salary range
- Company info
- Apply button

### Modal Behavior:
- Slide-up panel
- Background dim
- Close (X) button

---

# 4.6 Profile Screen

---

## 4.6.1 Profile View

### Header:
- Gradient background
- Circular avatar
- Name
- Role
- Location

### Sections:
- About
- Skills (icons)
- Experience

---

## 4.6.2 Edit Profile

Editable Fields:
- Name
- Role
- Skills
- Title
- Experience

Rounded editable cards.

---

## 4.6.3 Resume Style Profile

Structured layout:
- Contact
- About
- Education
- Skills
- Languages
- Applied Jobs Section

---

# 4.7 Notifications Screen

- Simple list format
- Profile avatar left
- Message preview
- Time
- Grouped by “Today”

---

# 5. Component Library

---

## 5.1 Buttons

### Primary Button
- Background: Lime
- Text: Black
- Radius: 16px
- Height: 48px

### Secondary Button
- Dark circular floating button
- Arrow icon

---

## 5.2 Cards

- White surface
- Shadow: Soft elevation
- Radius: 16px
- Padding: 12–16px

---

## 5.3 Input Fields

- Rounded (12–16px)
- Light grey background
- Icon inside left
- No harsh borders

---

## 5.4 Avatars

- Circular
- 36px–80px sizes
- Used in header & lists

---

# 6. User Flow

---

## 6.1 First-Time User Flow

Splash → Onboarding → Sign Up → Home → Browse → Apply → Profile

---

## 6.2 Returning User Flow

Splash → Login → Home → Search → Job Detail → Apply

---

## 6.3 Profile Management Flow

Profile → Edit → Save → View Updated Profile

---

# 7. UX Principles Applied

- Minimal cognitive load
- Clear visual hierarchy
- Strong CTA contrast
- Familiar navigation
- Card-based modular system
- Friendly illustrations to reduce friction

---

# 8. Accessibility Considerations

- Minimum 4.5:1 contrast ratio
- Touch targets ≥ 44px
- Large readable fonts
- Simple navigation structure
- Icons paired with labels

---

# 9. Micro-Interactions

- Button press animation
- Smooth page transition
- Card hover / tap feedback
- Slide-up modal animation
- Subtle success toast after applying

---

# 10. Future Scalability

- Dark mode support
- Job filtering by category
- Saved jobs feature
- Chat with recruiters
- Resume upload
- AI-based job recommendations

---

# 11. Technical Implementation Notes

- Component-based architecture (React Native / Flutter / SwiftUI)
- Centralized theme system
- Reusable card components
- State management for auth & job tracking
- API-driven job content

---

# 12. Summary

Fineed is a clean, lime-accented mobile job application platform designed around clarity, simplicity, and ease of use. The UI prioritizes:

- Strong visual branding
- Rounded and friendly components
- Card-based job browsing
- Intuitive onboarding
- Seamless application flow
- Elegant profile management

This design balances modern aesthetics with high usability to create a smooth career exploration experience.