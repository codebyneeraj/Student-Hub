# 🎓 StudentHub: Core Architecture & Backend Integration Guide

Welcome to the **StudentHub** Engineering Blueprint. This comprehensive documentation outlines the current app architecture, dependencies (kits), assets, database schemas, and core business logic. 

> [!NOTE]
> Although your previous design plans mention Firebase, the active codebase is fully powered by **Supabase** (PostgreSQL database + Supabase Auth + GoTrue session management + Supabase Edge Functions). This document captures the exact implementation of the backend and logic currently running in the code so you can redesign the UI while keeping the backend and data flows intact!

---

## Table of Contents
1. [Technical Stack & Packages (The "Kits")](#1-technical-stack--packages-the-kits)
2. [Assets, Fonts & Custom Graphics (The "Assets")](#2-assets-fonts--custom-graphics-the-assets)
3. [Database Architecture & Schema](#3-database-architecture--schema)
4. [Row-Level Security (RLS) Policies](#4-row-level-security-rls-policies)
5. [Core Business Logic & Logic Flows](#5-core-business-logic--logic-flows)
   * [A. User Registration & Automated Onboarding](#a-user-registration--automated-onboarding)
   * [B. Intelligent Roll Number Decoding](#b-intelligent-roll-number-decoding)
   * [C. Real-time Grade Sync from Portal (Headless Scraping)](#c-real-time-grade-sync-from-portal-headless-scraping)
   * [D. Dual-Course Consolidating (Theory + Practical Pairing)](#d-dual-course-consolidating-theory--practical-pairing)
   * [E. Dynamically Computed CGPA Logic](#e-dynamically-computed-cgpa-logic)
   * [F. Folder-Based Notes System](#f-folder-based-notes-system)
   * [G. Tasks Management Flow](#g-tasks-management-flow)
6. [Ready-to-Use Core Logic Code Snippets](#6-ready-to-use-core-logic-code-snippets)

---

## 1. Technical Stack & Packages (The "Kits")

The current project uses a lean, production-ready stack designed for performance, fluid styling, and seamless backend synchronization:

| Kit / Package Name | Version | Purpose in Project |
| :--- | :--- | :--- |
| **`flutter`** | *Built-in* | Core framework for UI and runtime. |
| **`supabase_flutter`** | `^2.12.4` | Connects directly to Supabase. Handles authentication, database queries (PostgreSQL), and triggers cloud Edge Functions. |
| **`google_fonts`** | `^6.2.1` | Loads modern typography profiles dynamically. Configured to prevent raw fetching over network at runtime for faster initial renders. |
| **`flutter_staggered_grid_view`** | `^0.7.0` | Creates beautiful bento-style layouts for note folders and notes masonry grids. |
| **`shared_preferences`** | `^2.3.0` | Local disk key-value cache. Saves user preferences and onboarding state. |

---

## 2. Assets, Fonts & Custom Graphics (The "Assets")

Instead of bloating the app bundle size with raster images and standard SVG rendering packages, the project uses high-performance local assets and vector pipelines:

### 🅰️ Typography & Fonts
* **Playfair Display**: Custom serif font family used for high-fidelity headlines and editorial branding.
  * Filename: `assets/fonts/PlayfairDisplay-Bold.ttf` (Weight: 700)
  * Filename: `assets/fonts/PlayfairDisplay-BoldItalic.ttf` (Weight: 700, style: italic)
* **Google Fonts (Inter/Outfit)**: Utilized dynamically across pages. In `main.dart`, network requests are disabled to enforce offline-first loading:
  ```dart
  GoogleFonts.config.allowRuntimeFetching = false;
  ```

### 🎨 High-Performance Vector SVGs (`app_svg_icons.dart`)
Instead of loading external SVG files, the app compiles vector graphics directly into native canvas drawing calls. These are located in [app_svg_icons.dart](file:///e:/Student-Hub/student_hub_app/lib/core/widgets/app_svg_icons.dart):
* **`GoogleSvgIcon`**: Painstakingly maps out the official 4-colored Google "G" logo vector paths using standard Canvas `Path` objects.
* **`AppleSvgIcon`**: Renders a vector path of the official Apple logo.
* **`AppLogoSvgIcon`**: Renders the custom **StudentHub brand logo** (a modern graduation cap overlaid on a stylized open book).

---

## 3. Database Architecture & Schema

The relational database is built on PostgreSQL inside Supabase. The relations are structured as follows:

```mermaid
erDiagram
    profiles ||--o{ semesters : "has 8"
    profiles ||--o{ tasks : "manages"
    profiles ||--o{ notes_folders : "owns"
    profiles ||--o{ schedule_events : "subscribes"
    semesters ||--o{ subjects : "contains"
    subjects ||--|| subject_score_breakdown : "explains"
    notes_folders ||--o{ notes : "holds"
    branch_subjects ||--o{ subjects : "populates"
```

### Table Specifications

#### 1. `profiles`
Extends Supabase's internal auth users. Contains student metadata.
* `id` (`uuid`, Primary Key): References `auth.users(id)` with cascade delete.
* `full_name` (`text`): Student's name.
* `roll_number` (`text`): Unique identifier (e.g., `CO22301`).
* `branch` (`text`): Academic department (`Computer`, `Electronics`, `Mechanical`, `Civil`).
* `current_semester` (`int`): Active semester (1 to 8).
* `year` (`int`): Year of study (1 to 4). Calculated from the roll number.
* `cgpa` (`numeric`): Calculated CGPA value stored asynchronously.

#### 2. `motivation_quotes`
Serves academic inspiration directly onto the Dashboard.
* `id` (`uuid`, Primary Key, default `gen_random_uuid()`).
* `quote` (`text`): The message text.
* `author` (`text`): Author name.
* `category` (`text`): Filtering category (`study`, `exam`, `motivation`, `general`).

#### 3. `semesters`
Represents the 8 semesters of an undergraduate curriculum.
* `id` (`uuid`, Primary Key).
* `user_id` (`uuid`): References `profiles.id` with cascade delete.
* `number` (`int`): Semester number (1 to 8).
* `label` (`text`): Display label (e.g., `Semester 1`).
* `gpa` (`numeric`): Calculated GPA for the semester.
* `rank` (`text`): Optional descriptive field (e.g., `Top 5%`).
* `is_current` (`boolean`): Flags the student's active semester.

#### 4. `branch_subjects` (Canonical Catalog)
The lookup catalog mapping standard courses to their respective branches and semesters.
* `id` (`uuid`, Primary Key).
* `branch` (`text`): Target branch (e.g., `Computer`).
* `semester_number` (`int`): Targeted semester.
* `name` (`text`): Full name of the subject (e.g., `Object Oriented Programming`).
* `code` (`text`): Course code (e.g., `CS-301`).
* `credits` (`numeric`): Number of credits (e.g., `4`).
* `icon_name` (`text`): Designated icon identifier.
* `sort_order` (`int`): Layout position order.

#### 5. `subjects`
Instantiated student-specific subjects loaded during onboarding/on-the-fly.
* `id` (`uuid`, Primary Key).
* `user_id` (`uuid`): References `profiles.id`.
* `semester_id` (`uuid`): References `semesters.id`.
* `name` (`text`): Course name.
* `code` (`text`): Course code.
* `instructor` (`text`): Professor name.
* `icon_name` (`text`): Accent icon.
* `total_score` (`numeric`): Final score.
* `max_total` (`numeric`, default `100`).
* `credits` (`numeric`): Subject credit weight.
* `letter_grade` (`text`): Letter grade attained (e.g., `A+`, `B`, `F`).
* `sort_order` (`int`).

#### 6. `subject_score_breakdown`
Underlying scores explaining how the final grade was achieved.
* `id` (`uuid`, Primary Key).
* `subject_id` (`uuid`): References `subjects.id`.
* `component` (`text`): Evaluation segment (e.g., `Sessional 1`, `Quiz`, `Practical`, `End Semester`).
* `score` (`numeric`): Achieved score.
* `max_score` (`numeric`): Maximum possible score.

#### 7. `notes_folders`
Notebook bins for organizing student notes.
* `id` (`uuid`, Primary Key).
* `user_id` (`uuid`): References `profiles.id`.
* `subject_id` (`uuid`, nullable): Links folders to academic subjects.
* `name` (`text`): Folder name (e.g., `Data Structures`).
* `code` (`text`): Combined metadata line (e.g., `CS-201 • Dr. Aris`).
* `icon_name` (`text`, default `folder_rounded`).
* `color_style` (`text`): Styling accent (`primary`, `secondary`, `tertiary`).
* `sort_order` (`int`).

#### 8. `notes`
* `id` (`uuid`, Primary Key).
* `user_id` (`uuid`): References `profiles.id`.
* `folder_id` (`uuid`): References `notes_folders.id`.
* `title` (`text`): Title.
* `body` (`text`): Markdown or raw textual content.
* `preview` (`text`): Truncated preview text.
* `tag` (`text`): Hashtag metadata (e.g., `#Algorithms`).
* `tag_style` (`text`, default `primary`): Accent styling.
* `is_pinned` (`boolean`, default `false`).
* `image_url` (`text`, nullable).
* `created_at` / `updated_at` (`timestamptz`).

#### 9. `tasks`
* `id` (`uuid`, Primary Key).
* `user_id` (`uuid`): References `profiles.id`.
* `title` (`text`).
* `badge` (`text`): Tag pill text (e.g., `Due Today`, `Tomorrow`).
* `badge_style` (`text`): Color style (`error` for Today, `primary` for High, `neutral`).
* `is_checked` (`boolean`, default `false`).

#### 10. `schedule_events`
* `id` (`uuid`, Primary Key).
* `user_id` (`uuid`): References `profiles.id`.
* `title` (`text`): Subject or activity.
* `schedule_kind` (`text`): `daily` (for regular lecture schedules) or `exam` (for mid/final tests).
* `type` (`text`): Styling accent indicator (`lecture`, `lab`, `seminar`, `free`).
* `time` (`text`): Hour display (e.g., `09:00`, `May 28`).
* `location` (`text`).
* `sort_order` (`int`).

---

## 4. Row-Level Security (RLS) Policies

Every data table in the Supabase instance is secured with PostgreSQL Row-Level Security. This isolates information per student so that users can only read or modify their own data.

```sql
-- Profiles: Users can read and update their own profiles
alter table public.profiles enable row level security;
create policy "Users can read own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile" on public.profiles for update using (auth.uid() = id);

-- Data isolation policies: Row validation via authenticated user UID matching
alter table public.tasks enable row level security;
create policy "Users can CRUD own tasks" on public.tasks for all 
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

alter table public.notes_folders enable row level security;
create policy "Users can CRUD own folders" on public.notes_folders for all 
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

alter table public.notes enable row level security;
create policy "Users can CRUD own notes" on public.notes for all 
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
```

---

## 5. Core Business Logic & Logic Flows

When redesigning the UI, it is critical that you preserve the following core data models and operations.

### A. User Registration & Automated Onboarding
The onboarding sequence is structured in an atomic workflow to ensure that the student's database workspace is fully set up upon entering the dashboard:

```
  [User Signs Up / Logins] 
            │
            ▼
  [DB Trigger: handle_new_user()]  ──► Creates record in public.profiles instantly
            │
            ▼
  [ProfileOnboardingScreen]        ──► Prompts for Roll Number, Branch & Active Semester
            │
            ▼
  [completeOnboarding() Service]
            ├─► 1. Update Profile (Name, Roll No, Branch, Semester, Year)
            ├─► 2. bootstrapSemesters() ──► Instantiates rows for semesters 1 through 8
            ├─► 3. bootstrapSubjectsForSemester() ──► Queries catalog and seeds active courses
            └─► 4. _syncAllGradesInBackground() ──► Async fires scraper Edge Function
```

---

### B. Intelligent Roll Number Decoding
The app automatically extracts study details directly from the student's Roll Number without manual entry:

* **Enrollment Year**: Decodes the year digits (index 2-3 of the roll number) and offsets them against the current date to determine the current academic year (bound between 1 and 4).
* **Branch**: Checks the 5th character (index 4) of the roll number:
  * `1` ──► Civil Engineering (`Civil`)
  * `2` ──► Mechanical Engineering (`Mechanical`)
  * `3` ──► Computer Science & Engineering (`Computer`)
  * `4` ──► Electronics & Communication Engineering (`Electronics`)
  * *Other* ──► Computer Science & Engineering (`Computer`)

---

### C. Real-time Grade Sync from Portal (Headless Scraping)
Instead of forcing students to manually input grades, the app uses automated backend scrapers:

> [!IMPORTANT]
> **Credential Matching**: Under the hood, the college portal (`eAkadamik`) defaults the account's password to match the student's Roll Number. Therefore, the sync script utilizes `rollNumber` both as the username and password parameters.

#### Sync Constraints ("Bounded Sync")
To preserve bandwidth and prevent issues with the scraping engine, the app implements two structural guards:
1. **Historical Semesters Only**: The scraper is **only** allowed to sync grades for semesters that are strictly *completed* (less than the student's active semester). It is forbidden from fetching grades for current or future semesters since they aren't published.
2. **First-Time / Explicit Scrape**: Triggers automatically on the first onboarding for past semesters. Subsequent refreshes only fetch from local database tables. Explicit portal syncs are exclusively triggered via direct manual interaction.

---

### D. Dual-Course Consolidating (Theory + Practical Pairing)
The official college syllabus structure maps Theory and Practical elements as distinct courses (e.g., *Advanced Algorithmics* vs. *Advanced Algorithmics (Practical)*). 

The app includes logic to combine these two entries into a single, beautiful unified subject card on the UI:

```dart
// Consolidates Theory and Practical nodes
String getBaseName(String fullName) {
  return fullName
      .replaceAll(RegExp(r'\s*\(P\)$'), '')
      .replaceAll(RegExp(r'\s*\(Practical\)$'), '')
      .trim();
}
```

* It aggregates credit weights into a single cumulative total credit pool for the course.
* It sorts components dynamically so that Theory is always presented first, followed by Practical elements.

---

### E. Dynamically Computed CGPA Logic
Rather than hardcoding academic results, the application dynamically computes GPA grades on-the-fly and syncs them to the backend:

1. **Letter Grade Mapping**: Grades are scaled using standard academic points:
   * `O` or `A+` ──► `10` points
   * `A` ──► `9` points
   * `B+` ──► `8` points
   * `B` ──► `7` points
   * `C+` ──► `6` points
   * `C` ──► `5` points
   * `D` ──► `4` points
   * `F` or other ──► `0` points
2. **Audit Exemptions**: Audit courses (`-`, `S`, `Z`, `X` etc.) are filtered out of calculations.
3. **Calculation Formula**:
   $$\text{CGPA} = \frac{\sum (\text{Course Grade Points} \times \text{Course Credits})}{\sum \text{Total Course Credits}}$$

---

### F. Folder-Based Notes System
* **Automatic Bootstrap**: On first access, the app automatically pre-populates three note folders matching the subjects the student is taking in their current semester.
* **Layout**: Notes are rendered using a Masonry grid layout with metadata (like pins and hashtags).

---

### G. Tasks Management Flow
* Tasks reside in a dedicated collection.
* Support swipe-to-delete dismissible animations.
* Priorities are grouped into:
  * **Today**: Triggers high-priority `error` styling (red accent color).
  * **High**: Triggers `primary` styling.
  * **Tomorrow**: Triggers `neutral` fallback styling.

---

## 6. Ready-to-Use Core Logic Code Snippets

Here is the exact code for the core logic running in your current database controller [supabase_service.dart](file:///e:/Student-Hub/student_hub_app/lib/core/services/supabase_service.dart) that you can reference directly:

### 1. Roll Number Decoder
```dart
Map<String, dynamic> decodeRollNumber(String rollNumber) {
  final cleanRoll = rollNumber.trim().toUpperCase();
  String branch = 'Computer';
  int year = 1;

  if (cleanRoll.length >= 5) {
    // Decode Enrollment Year
    try {
      final yearDigits = int.parse(cleanRoll.substring(2, 4));
      final now = DateTime.now();
      int currentYearDigits = now.year % 100;
      if (now.month >= 7) {
        currentYearDigits += 1;
      }
      final diff = currentYearDigits - yearDigits;
      
      if (diff <= 0) {
        year = 1;
      } else if (diff >= 4) {
        year = 4;
      } else {
        year = diff;
      }
    } catch (_) {}

    // Decode Branch
    final branchDigit = cleanRoll.substring(4, 5);
    switch (branchDigit) {
      case '1':
        branch = 'Civil';
        break;
      case '2':
        branch = 'Mechanical';
        break;
      case '3':
        branch = 'Computer';
        break;
      case '4':
        branch = 'Electronics';
        break;
      default:
        branch = 'Computer';
        break;
    }
  }
  return {'branch': branch, 'year': year};
}
```

### 2. CGPA Computation Engine
```dart
int _getPointsForGrade(String grade) {
  switch (grade.toUpperCase().trim()) {
    case 'O': return 10;
    case 'A+': return 10;
    case 'A': return 9;
    case 'B+': return 8;
    case 'B': return 7;
    case 'C+': return 6;
    case 'C': return 5;
    case 'D': return 4;
    default: return 0;
  }
}

double _calculateCgpa(List<Map<String, dynamic>> subjects) {
  double totalWeightedPoints = 0.0;
  double totalCredits = 0.0;

  for (var sub in subjects) {
    final grade = sub['letter_grade']?.toString().toUpperCase().trim();
    if (grade == null || grade.isEmpty || grade == '-' || grade == 'S' || grade == 'Z' || grade == 'X') {
      // Exclude audit, non-credit, and blank/uncompleted courses
      continue;
    }

    final double credits = double.tryParse(sub['credits']?.toString() ?? '0') ?? 0.0;
    final int points = _getPointsForGrade(grade);

    // F grade has 0 points, but credits are still included in the total pool
    totalWeightedPoints += points * credits;
    totalCredits += credits;
  }

  if (totalCredits == 0.0) return 0.0;
  return totalWeightedPoints / totalCredits;
}
```

---

## Redesign Recommendations

When building your new frontend, keep these tips in mind:
1. **Keep the Service Intact**: Keep `SupabaseService` as the source of truth for business logic. This makes your UI completely decoupled from the data layer, allowing you to rewrite your UI without touching database queries.
2. **State Management**: If you upgrade the state management from inline `setState` calls, consider introducing simple controllers (e.g., via `ChangeNotifier`, `Riverpod`, or `Bloc`) to maintain reactive bindings between database updates and the interface.
3. **Keep Custom SVG Painters**: Use the existing Custom Painters inside [app_svg_icons.dart](file:///e:/Student-Hub/student_hub_app/lib/core/widgets/app_svg_icons.dart) to preserve the logo animations and zero-weight vector rendering!
