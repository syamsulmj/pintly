# PINTLY

A URL Shortening service built with Ruby on Rails. Have a long ass URL to share? Use me to shorten them.
Doing affiliate? Use me to monitor your engaments.

**Live Demo** [PINTLY Live DEMO](https://pintly.up.railway.app)

## FEATURES

- Shorten URLs with randomly generated 6-characters alphanumeric codes
- Track clicks with timestamp, country, and city geolocation
- Per-User dashboard with fancy geomap analytics charts
- Secure authentications with bcrypt
- Rate limiting to prevent abuse
- Background processing for title fetching and for populating visitors geolocation

## TECH STACK

- Ruby on Rails
- PostgreSQL
- Tailwindcss, ChartJS Geo Map, Hero Icons
- Geocoder gem and country gem for geolocation
- Rack Attack for rate limiting
- Pagy for paginations
- Asdf for tool-version managers

## INSTALLATIONS

### Prerequisites

- [asdf](https://asdf-vm.com/) version manager
- PostgreSQL installed and running

## SETUP

### Local

```bash
git clone https://github.com/syamsulmj/pintly.git
cd pintly

# Install tool versions with asdf
asdf install

# Install deps
bundle install

# Create and migrate db
bin/rails db:create db:migrate

# Seed the database (optional)
bin/rails db:seed

# Run the app
bin/dev
```

### Docker

```bash
git clone https://github.com/syamsulmj/pintly.git
cd pintly

# Set your master key (find it in config/master.key)
export RAILS_MASTER_KEY=<your-master-key>

# Build and start
docker compose up --build

# Seed the database (optional, in a separate terminal)
docker compose exec web bin/rails db:seed
```

The app will be available at `http://localhost:3000`. PostgreSQL runs alongside it — no local install needed.

## DEMO ACCOUNT

If you run the seeders. You can use the demo account to checkout the seeded demo data at

- Email: `demo@pintly.com`
- Password: `demo1234`

## PROJECT ARCHITECTURE

```text
pintly/
├── app/
│   ├── controllers/
│   │   ├── concerns/
│   │   │   └── authentication.rb      # Custom session-based auth (no Devise)
│   │   ├── home_controller.rb         # Dashboard — lists user's shortened URLs
│   │   ├── shortened_urls_controller.rb # CRUD + per-link analytics page
│   │   ├── redirects_controller.rb    # Public /:short_code -> target_url (302)
│   │   └── sessions_controller.rb     # Login, signup, logout
│   ├── models/
│   │   ├── user.rb                    # has_secure_password, has_many :shortened_urls
│   │   ├── shortened_url.rb           # belongs_to :user, has_many :visits, soft-delete
│   │   └── visit.rb                   # belongs_to :shortened_url, counter_cache :clicks_count
│   ├── services/
│   │   ├── url_shortener_service.rb   # Generates 6-char code, creates ShortenedUrl
│   │   ├── visit_service.rb           # Records visit, queues geolocation lookup
│   │   ├── title_fetcher_service.rb   # HTTP fetch + <title> extraction (follows redirects)
│   │   └── geolocation_service.rb     # IP -> country/city/lat/lng via Geocoder (ipinfo.io)
│   ├── jobs/
│   │   ├── title_fetcher_worker.rb    # Async: fetches page title after URL creation
│   │   └── geolocation_worker.rb      # Async: populates visit location after redirect
│   ├── queries/
│   │   └── analytics_query.rb         # Clicks by country, map data, top country, etc.
│   └── views/
│       ├── layouts/
│       │   ├── auth.html.erb          # Pixel-art themed (Pixelify Sans font)
│       │   └── dashboard.html.erb     # Professional UI (Geist font, dark theme)
│       ├── home/index.html.erb        # Stats cards + shortened URL list
│       └── shortened_urls/show.html.erb # Analytics: geomap, visits table, stats
├── config/
│   ├── routes.rb                      # RESTful resources + /:short_code catch-all
│   └── initializers/
│       ├── rack_attack.rb             # Rate limits: 30/hr create, 100/min redirect, 10/min login
│       └── geocoder.rb                # ipinfo_io provider, 5s timeout
└── db/
    └── migrate/
        ├── create_users.rb            # email (unique), password_digest, name
        ├── create_shortened_urls.rb   # short_code (unique), target_url, title, clicks_count, deleted_at
        ├── create_visits.rb           # ip_address (inet), country, city
        └── add_lat_long_to_visits.rb  # latitude, longitude (decimal 9,6)
```

### Request Flow

```text
Browser -> GET /:short_code
        -> RedirectsController#show (skip auth)
           -> VisitService.call (creates Visit record)
              -> GeolocationWorker.perform_later (async IP lookup)
           -> 302 redirect to target_url

Browser -> POST /shortened_urls
        -> ShortenedUrlsController#create (auth required)
           -> UrlShortenerService.call (generates code, saves record)
              -> TitleFetcherWorker.perform_later (async title fetch)
           -> redirect to dashboard
```

### Authentication

Custom session-based auth via `Authentication` concern — no Devise. `has_secure_password` handles bcrypt hashing. All controllers require login by default; `SessionsController` and `RedirectsController` skip it.

### Key Design Decisions

- **Soft deletes** on shortened URLs (deleted_at column) — short codes stay reserved, existing visits preserved
- **Counter cache** (`clicks_count`) on shortened_urls — avoids COUNT queries on the dashboard
- **Service objects** for business logic — controllers stay thin
- **Background workers** for network I/O (title fetching, geolocation) — keeps redirects fast
- **Partial unique index** on short_code (`WHERE deleted_at IS NULL`) — allows code reuse after soft delete
