# PINTLY

A URL Shortening service built with Ruby on Rails. Have a long ass URL to share? Use me to shorten them.
Doing affiliate? Use me to monitor your engaments.

**Live Demo** [pintly]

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