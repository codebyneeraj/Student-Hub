# StudentHub — Pending Application Work & Roadmap

This document outlines the current feature completion status of the **StudentHub** mobile application and details all the remaining work, feature stubs, and pending integrations. It serves as a guide for the next phases of development.

---

## 📊 Application Status at a Glance

| Feature Module | Core UI Status | Supabase Integration | Offline/Local Assets | Overall Completion |
| :--- | :---: | :---: | :---: | :---: |
| **Authentication & Onboarding** | 🟢 Complete | 🟢 Complete | 🟢 N/A | **90%** |
| **Dashboard (Bento Hub)** | 🟢 Complete | 🟡 Partial (Tasks only) | 🟢 Complete (Playfair Display) | **75%** |
| **Grades & GPA Tracker** | 🟢 Complete | 🟢 Complete (Edge Function Sync) | 🟢 Complete | **85%** |
| **Notes & Folders** | 🟢 Complete | 🟢 Complete | 🟢 Complete | **80%** |
| **Schedule & Timeline** | 🟢 Complete | 🔴 Missing (Mock data) | 🟢 Complete | **50%** |
| **Profile & Customization** | 🟢 Complete | 🟡 Partial (Read-only) | 🟢 Complete | **60%** |
| **Settings & Support** | 🟢 Complete | 🔴 Missing (Mock triggers) | 🟢 Complete | **40%** |

---

## 🔍 Module-by-Module Breakdown

### 1. 🔐 Authentication & Onboarding
*Currently handles robust email/password auth and auto-bootstraps 8 semesters + subjects for new students.*

* **Pending Tasks:**
  * [ ] **Social Authentication:** Wire up actual OAuth triggers for Google (`GoogleSvgIcon`) and Apple (`AppleSvgIcon`) inside `social_login_row.dart`. Buttons are fully styled but currently do not invoke credentials.
  * [ ] **Forgot Password Flow:** Implement actual trigger inside `forgot_password_screen.dart` to dispatch the Supabase reset-password email (currently a static dialog mock).
  * [ ] **MFA Integration:** Provide Multi-Factor Authentication toggles for highly secure account lock-in.

---

### 2. 🎛️ Dashboard & Bento Hub
*Features a premium Bento grid design with a custom-font Motivation Card and an auto-adjusting Next Up Class card.*

* **Pending Tasks:**
  * [ ] **Live Bento Feeds:** Wire up remaining cards to read live database info. Currently, cards like attendance statistics, GPA quick indicators, and upcoming exam dates rely on beautiful mock configurations.
  * [ ] **Attendance Tracker Integration:** Allow real-time attendance calculation and check-ins directly from the bento widget.

---

### 3. 🎓 Academics & Grades Tracking
*Boasts a premium animated GPA ring and a headless-browser crawler sync with eAkadamik university portal via Supabase Edge Functions.*

* **Pending Tasks:**
  * [ ] **Manual Score Modification:** Add UI inside `subject_accordion.dart` to let students customize or predict marks for unfinished courses (what-if scenarios).
  * [ ] **CGPA Projection Tool:** Build a calculator screen allowing students to plan required grades in future semesters to reach a target CGPA.
  * [ ] **Refine Class Rank Algorithms:** Ensure the class percentile rank (`class_rank_pct`) updates dynamically as more students sync their records.

---

### 4. 📝 Notes & Folders Hub
*A robust note-taking station featuring subject-based folders, search, pinning, and a custom Markdown-compatible note editor.*

* **Pending Tasks:**
  * [ ] **Attachment Support (Supabase Storage):** Integrate camera, gallery, and file pickers inside `note_editor_screen.dart` to upload PDF slides, documents, or homework pages directly to Supabase storage buckets.
  * [ ] **Rich-Text Formatting:** Swap out standard text fields for a WYSIWYG rich text editor or full Markdown renderer in note display mode.
  * [ ] **Category Tags Customizer:** Allow students to edit existing tag lists (`#NOTE`, `#IMPORTANT`) and choose custom accent colors.

---

### 5. 📅 Schedule & Timeline
*A scrollable class-guide with day-strips and indicators showing daily class blocks and examination rooms.*

* **Pending Tasks:**
  * [ ] **Supabase Integration:** Migrate `ScheduleScreen` from static lists (`_dailyEvents` and `_examEvents`) to fetch actual real-time university timetables using `SupabaseService.instance.getScheduleEvents()`.
  * [ ] **Schedule Customizer:** Build a creator dialog allowing students to insert their own schedule entries (e.g., extracurricular study groups, office hours, reminders).
  * [ ] **Calendar Exporter:** Integrate an exporter tool to save StudentHub class events into the phone's native Google Calendar or Apple Calendar.

---

### 6. 👤 Profile & Customization
*Displays real-time GPA progress bars, active year/semester descriptions, and enrollment metadata.*

* **Pending Tasks:**
  * [ ] **Interactive Avatar Upload:** Make the avatar camera icon active by integrating `image_picker` and uploading cropped student profile pictures to Supabase Storage.
  * [ ] **Major & Year Editor:** Provide a modal to let students update their branch engineering focus or manually set their active semester in case of curriculum shifts.

---

### 7. ⚙️ Settings & Support FAQ
*Allows real-time light/dark theme switching and displays application metadata.*

* **Pending Tasks:**
  * [ ] **Contact Support Endpoints:** Wire up email and phone icons inside `help_support_screen.dart` via `url_launcher` to initiate support emails or customer service calls directly.
  * [ ] **Interactive FAQ Search:** Filter and search FAQ accordion menus in real-time as the user types inside the help search bar.
  * [ ] **Reset & Account Deletion:** Implement a GDPR-compliant "Delete Account" flow that completely purges Supabase user profiles and associated database records upon request.
