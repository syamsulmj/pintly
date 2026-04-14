class AnalyticsQuery
  def initialize(shortened_url)
    @shortened_url = shortened_url
  end

  def total_clicks
    @shortened_url.visits.count
  end

  def clicks_by_country
    @shortened_url.visits.group(:country).count
  end

  # Shape suitable for Chart.js geo choropleth.
  #
  # Returns:
  #  [
  #   {
  #     iso_numeric: "840",
  #     country_name: "United States",
  #     total_visits: 28,
  #     cities: [
  #        { city_name: "Seattle", visits_count: 5 }
  #        , ...
  #     ]
  #    },
  #    ...
  #  ]
  def map_data
    @shortened_url.visits
      .group(:country, :city)
      .count
      .group_by { |(country, _city), _count| country }
      .map { |code, entries|
      country = ISO3166::Country[code]
      iso_numeric = country.nil? ? nil : country.number
      country_name = country.nil? ? code : country.common_name
      total_visits = entries.sum { |_, count| count }

      cities = entries.map { |(_country, city), count|
        { city_name: city, visits_count: count }
      }

      {
        iso_numeric: iso_numeric,
        country_name: country_name,
        total_visits: total_visits,
        cities: cities,
      }
    }
  end

  def top_country
    clicks_by_country.max_by { |_, count| count }&.first
  end

  def unique_countries
    @shortened_url.visits.distinct.count(:country)
  end

  def last_visit_at
    @shortened_url.visits.maximum(:created_at)
  end
end
