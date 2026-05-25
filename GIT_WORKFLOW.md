# Student-Hub Git Workflow Guide

## Branch Structure

```
main          → stable, production-ready code
dev           → team's combined work-in-progress
feature/xyz   → one person's current task (temporary)
```

---

## One-Time Setup

Run this inside your Flutter project folder:

```bash
git init
git add .
git commit -m "initial UI commit"
git branch -M main
git remote add origin https://github.com/yourusername/student-hub.git
git push -u origin main

# Create and push dev branch
git checkout -b dev
git push -u origin dev
```

> Create the repo on GitHub first — empty, no README.

---

## Team Roles

| Person | Role | Branch Prefix |
|---|---|---|
| Admin (You) | Backend + Supabase + project management | `feature/supabase-*` |
| Person 2 | Data collection + scraper | `feature/scraper-*` |
| Person 3 | UI screens + testing | `feature/ui-*` |

---

## Daily Workflow (All Members)

### 1. Start a task
```bash
git checkout dev          # switch to dev
git pull                  # get latest changes
git checkout -b feature/task-name   # create your branch
```

### 2. During work
```bash
git add .
git commit -m "descriptive message"
git push origin feature/task-name
```

### 3. When task is done
- Go to GitHub
- Open a **Pull Request** from `feature/task-name` → `dev`
- Admin reviews and approves
- Merge into `dev`
- Delete the feature branch

---

## Example: Each Person's Flow

### You (Admin) — Supabase setup
```bash
git checkout dev
git pull
git checkout -b feature/supabase-setup
# work on Supabase tables and auth
git add .
git commit -m "add supabase auth config"
git push origin feature/supabase-setup
# open PR on GitHub → merge into dev
```

### Person 2 — Grades scraper
```bash
git checkout dev
git pull
git checkout -b feature/grades-scraper
# build the Node.js scraper
git add .
git commit -m "add grades scraping worker"
git push origin feature/grades-scraper
# open PR → admin reviews → merge into dev
```

### Person 3 — UI screens
```bash
git checkout dev
git pull
git checkout -b feature/ui-notes-screen
# build the notes UI screen
git add .
git commit -m "add notes list screen"
git push origin feature/ui-notes-screen
# open PR → admin reviews → merge into dev
```

---

## Merging dev into main

When `dev` is stable and tested, release to `main`:

```bash
git checkout main
git pull
git merge dev
git push origin main
```

> Professional approach: open a **PR from `dev` → `main`** on GitHub instead.
> Keeps a record of every release.

---

## Deleting Feature Branches

Feature branches are temporary. Delete after merging:

```bash
# Delete locally
git branch -d feature/task-name

# Delete from GitHub
git push origin --delete feature/task-name
```

> Enable **auto-delete** in GitHub:
> Repo → Settings → General → ✅ Automatically delete head branches

---

## Key Rules

1. Nobody pushes directly to `main` or `dev`
2. Always `git pull` on `dev` before creating a new branch
3. Admin reviews every PR before merging
4. Feature branches are created when work starts, deleted after merging
5. Never store passwords or secrets — add `.env` to `.gitignore` before first push

---

## Quick Reference

| Command | What it does |
|---|---|
| `git checkout branch` | Switch to a branch |
| `git checkout -b name` | Create and switch to new branch |
| `git add .` | Stage all changes |
| `git commit -m "msg"` | Save changes locally |
| `git push origin branch` | Send branch to GitHub |
| `git pull` | Get latest changes from GitHub |
| `git merge dev` | Merge dev into current branch |
| `git branch -d name` | Delete branch locally |
