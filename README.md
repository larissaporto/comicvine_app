# ComicVine Issue Viewer

A small full-stack example app that displays a **specific comic issue** using the
ComicVine API, built with:

- **Ruby on Rails** (backend)
- **Inertia.js**
- **React + TypeScript** (frontend)
- **Tailwind CSS**
- **RSpec + Vitest** (tests)

The app fetches an issue from ComicVine, sanitizes the HTML description on the
server, and renders the issue cover, description, characters, and data source
on the frontend.

---

## Features

- Fetch a specific ComicVine issue by resource ID
- Display:
  - Issue title & cover
  - Sanitized description (HTML)
  - Characters (name + image)
  - Source attribution
- Server-side caching to avoid API rate limits
- Fully tested backend (RSpec)
- Fully tested frontend (Vitest + Testing Library)

---

## Example URL

The page for a specific issue is available at:

```
/issues/:resource_id
```

### Example

```
http://localhost:3100/issues/4000-36430
http://localhost:3100/issues/4000-796
http://localhost:3100/issues/4000-36544
```

This will display:

- Issue cover
- Issue description
- Characters such as Superman, Lois Lane, etc.
- A link attributing the data source to the ComicVine API

---

## ComicVine API Setup

1. Create an account at https://comicvine.gamespot.com/
2. Generate an API key in your account settings
3. Store the key securely using Rails credentials:

```bash
bin/rails credentials:edit
```

```yaml
comicvine:
  api_key: YOUR_API_KEY_HERE
```

---

## Local Development

### Requirements

- Ruby 3.4+
- Rails 8.1.1
- Node 18+
- npm

---

### Backend setup

```bash
bundle install
bin/rails db:create db:migrate
```

---

### Frontend setup

```bash
npm install
```

---

### Start the app

```bash
bin/dev
```

---

## Running Tests

### Backend (RSpec)

```bash
bundle exec rspec
```

### Frontend (Vitest)

```bash
npm run test
# or
npm run test:run
```
---

## Notes

- ComicVine descriptions contain HTML; this app sanitizes content **server-side**
  before sending it to the frontend.
- Character images require additional API calls and are cached to prevent
  excessive requests.
- This project is intended as a **reference implementation**, not a production-ready app.

---

## License

This project is for educational/demo purposes.
Comic data © ComicVine / GameSpot.