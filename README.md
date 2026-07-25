# Friendship Hall — Event Reviews (قاعة الصداقة)

A small Django **web app** for collecting visitor reviews at the
**قاعة الصداقة** event complex in Khartoum.

A guest opens the site, types the **ticket number** printed on their ticket,
and fills a short review form (stars, yes/no, and a comment box). No login —
anyone with a ticket number can review, once per ticket.

Staff use the built-in **Django admin** to create events, add tickets, edit the
questions, and read the submitted reviews.

This is a **local prototype**. It uses Django's built-in **SQLite** database and
loads **Tailwind CSS from a CDN**, so there is nothing to install or build
besides Django itself.

---

## Requirements

- Python 3.12+ (works on 3.14 too)

No PostgreSQL, no Docker, no Node/npm.

---

## Setup & run (5 steps)

```bash
# 1. Create and activate a virtual environment
python -m venv .venv
# Windows:
.venv\Scripts\activate
# macOS / Linux:
source .venv/bin/activate

# 2. Install the packages
pip install -r requirements.txt

# 3. Create the database tables (this also adds the default questions)
python manage.py migrate

# 4. Add demo data (one event, 20 tickets, an admin login, a few reviews)
python manage.py seed_demo

# 5. Run the server
python manage.py runserver
```

Now open:

- **http://localhost:8000/** — the public review site
  (try ticket numbers **1001**–**1020**)
- **http://localhost:8000/admin/** — the admin site
  (login **admin** / **admin12345**)

---

## The three apps

| App | What it holds |
|---|---|
| `events`  | **Hall** (name + capacity, from the venue's Wikipedia data) and **Event** — a wedding/conference/… with a date, a hall, and a "reviews open" switch. |
| `tickets` | **Ticket** — belongs to one event, has a unique `ticket_number`, and can have one review. |
| `reviews` | **Question**, **Review** (one per ticket), **Answer**, and the public review web pages. |
| `api`     | The **admin mobile app** JSON API (token login + dashboard summary). |

The relationship you asked for: **one ticket → one event, one ticket → one review.**

---

## The pages (in `reviews/`)

| URL | Page |
|---|---|
| `/` | Type your ticket number. |
| `/review/<ticket_number>/` | The review form for that ticket (or a friendly message if the ticket was already reviewed / the event is closed). |
| `/review/<ticket_number>/thanks/` | "Thank you" after submitting. |

The templates live in [`templates/`](templates/) and are styled with Tailwind
(RTL Arabic). The star rating is a few lines of plain JavaScript in
[`review_form.html`](templates/reviews/review_form.html).

---

## Admin mobile app API

A separate **native/Flutter app** (not built here) is the admin dashboard. It
talks to these JSON endpoints. Log in once to get a token, then send it on every
request as `Authorization: Token <the-token>`. Only **staff** users can log in.

| Method & path | What it does |
|---|---|
| `POST /api/login/` | `{username, password}` → `{token, user}` (staff only) |
| `GET  /api/me/` | Who is logged in |
| `GET  /api/dashboard/summary/` | Overall dashboard numbers (see below) |
| `GET  /api/halls/` | List halls with their capacities (read-only) |
| `GET/POST/PUT/PATCH/DELETE /api/events/` | Full CRUD for events |
| `GET/POST/PUT/PATCH/DELETE /api/tickets/` | Full CRUD for tickets (`?event=<id>` to filter) |
| `POST /api/tickets/bulk/` | Generate a whole number range at once: `{event, start, end}` |

**Halls & capacity.** Every event is assigned a **hall**, and every hall has a
maximum capacity taken from the venue's
[Wikipedia page](https://ar.wikipedia.org/wiki/قاعة_الصداقة)
(القاعة الرئاسية 2000, القاعة الدولية 1200, صالة المآدب 1000, …). The app can
never create more tickets for an event than its hall seats — the API returns a
`400` with an Arabic message when the hall is full. Halls are seeded by a
migration and editable in the Django admin.

`GET /api/dashboard/summary/` returns totals (events / tickets / reviews),
the overall average rating, the response rate, the recommend rate, a 1–5 star
distribution (for a chart), and a per-event list — each event with its own
ticket/review counts, response rate, and average rating.

```bash
# 1. Log in (the seeded admin)
curl -X POST http://localhost:8000/api/login/ \
  -d "username=admin&password=admin12345"

# 2. Use the returned token
curl http://localhost:8000/api/dashboard/summary/ \
  -H "Authorization: Token PASTE_TOKEN_HERE"
```

The aggregation lives in [`api/aggregations.py`](api/aggregations.py) and is done
entirely in the database (Count/Avg grouped), so there are no N+1 queries.

---

## How a few things work

- **One review per ticket** — enforced by a one-to-one link in the database. A
  second attempt shows an "already reviewed" page.
- **Anonymous** — no accounts for guests; the ticket number is the only key.
- **Questions are editable** — add or reorder them in the admin. Three types:
  stars (1–5), yes/no, and free text. Required questions are validated on submit.
- **Close reviews per event** — untick "reviews_open" on an event to stop
  collecting.

---

## Running the tests

```bash
pytest
```

The tests cover the public review flow (landing page, unknown/known ticket,
showing all questions, creating a review, rejecting a second review of the same
ticket, required-answer and invalid-star validation, closed events) and the
admin API (staff-only token login, auth required on the dashboard, and correct
summary numbers). They run on a temporary SQLite database — no setup needed.

---

## Project layout

```
sadaqa_reviews/   project settings & top-level URLs
events/           Event model + admin
tickets/          Ticket model + admin + seed_demo command
reviews/          Question / Review / Answer, the public views, admin
api/              admin mobile app API (login + dashboard summary)
templates/        base.html + the reviews/ pages (Tailwind, RTL Arabic)
tests/            pytest test suite
```
