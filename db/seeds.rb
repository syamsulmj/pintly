# Seed data for Pintly — one demo user with a handful of shortened URLs and a
# rich spread of visits across countries and cities so the dashboard's map
# and analytics features look realistic.
#
# Idempotent: safe to run multiple times via `bin/rails db:seed`.
# Creates nothing new if the demo user already has seeded links.

puts "Seeding demo data..."

# ─── Demo user ────────────────────────────────────────────────────────────────
user = User.find_or_create_by!(email: "demo@pintly.com") do |u|
  u.name                  = "Demo User"
  u.password              = "demo1234"
  u.password_confirmation = "demo1234"
end
puts "  → user: #{user.email} (password: demo1234)"

# ─── Shortened URLs ───────────────────────────────────────────────────────────
# short_code is stable so re-runs find and update the same record instead of
# piling up duplicates. title is intentionally pre-filled to skip the async
# TitleFetcherWorker in seed runs.
LINKS = [
  { short_code: "gh-octo", title: "GitHub · Build software together",
    target_url: "https://github.com" },
  { short_code: "rails-g", title: "Ruby on Rails Guides",
    target_url: "https://guides.rubyonrails.org" },
  { short_code: "twcss-x", title: "Tailwind CSS Documentation",
    target_url: "https://tailwindcss.com/docs" },
  { short_code: "hn-news", title: "Hacker News",
    target_url: "https://news.ycombinator.com" },
  { short_code: "chartjs", title: "Chart.js — Simple yet flexible charts",
    target_url: "https://www.chartjs.org" },
].freeze

# ─── Visit distribution ───────────────────────────────────────────────────────
# Each entry: [country_code, [cities], weight]. Weight controls how many visits
# that country gets — higher weight = denser map shading.
GEO_DISTRIBUTION = [
  [ "US", %w[Seattle Austin NewYork SanFrancisco Chicago Boston Denver Miami], 28 ],
  [ "GB", %w[London Manchester Edinburgh Bristol],                              14 ],
  [ "DE", %w[Berlin Munich Hamburg Frankfurt],                                  12 ],
  [ "IN", %w[Bengaluru Mumbai Delhi Hyderabad Pune],                            11 ],
  [ "CA", %w[Toronto Vancouver Montreal Ottawa],                                 9 ],
  [ "MY", %w[KualaLumpur PetalingJaya Penang JohorBahru],                        8 ],
  [ "JP", %w[Tokyo Osaka Kyoto Fukuoka],                                         7 ],
  [ "SG", %w[Singapore],                                                         6 ],
  [ "BR", %w[SaoPaulo Rio Curitiba],                                             6 ],
  [ "AU", %w[Sydney Melbourne Brisbane],                                         5 ],
  [ "FR", %w[Paris Lyon Marseille],                                              5 ],
  [ "NL", %w[Amsterdam Rotterdam],                                               4 ],
  [ "SE", %w[Stockholm Gothenburg],                                              3 ],
  [ "ID", %w[Jakarta Surabaya],                                                  3 ],
  [ "MX", %w[MexicoCity Guadalajara],                                            2 ],
].freeze

# Deterministic pseudo-random so reruns produce stable data.
rng = Random.new(42)

ActiveRecord::Base.transaction do
  LINKS.each do |link_attrs|
    link = user.shortened_urls.find_or_initialize_by(short_code: link_attrs[:short_code])
    link.assign_attributes(title: link_attrs[:title], target_url: link_attrs[:target_url])
    link.save!
    puts "  → link: /#{link.short_code} (#{link.title.truncate(40)})"

    # Fresh visits each run — wipe and rebuild so the distribution stays intentional.
    link.visits.delete_all

    # Each link gets a slightly different visit volume for variety.
    volume_multiplier = 0.6 + (rng.rand * 0.8) # 0.6x to 1.4x

    visit_rows = []
    GEO_DISTRIBUTION.each do |country, cities, base_weight|
      count = (base_weight * volume_multiplier).round
      count.times do
        city = cities.sample(random: rng)
        # Spread timestamps over the past 30 days
        days_ago = rng.rand(0..30)
        hours_ago = rng.rand(0..23)
        timestamp = Time.current - days_ago.days - hours_ago.hours

        visit_rows << {
          shortened_url_id: link.id,
          ip_address: "#{rng.rand(1..254)}.#{rng.rand(0..254)}.#{rng.rand(0..254)}.#{rng.rand(1..254)}",
          country: country,
          city: city,
          created_at: timestamp,
          updated_at: timestamp,
        }
      end
    end

    Visit.insert_all(visit_rows) if visit_rows.any?

    # insert_all bypasses the counter_cache callbacks — reset it manually so
    # the link's clicks_count stays in sync.
    ShortenedUrl.reset_counters(link.id, :visits)
  end
end

puts ""
puts "Done. Sign in with demo@pintly.com / demo1234"
