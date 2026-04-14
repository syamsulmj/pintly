import { Controller } from "@hotwired/stimulus"
import { Chart, registerables } from "chart.js"
import { ChoroplethController, ProjectionScale, ColorScale, GeoFeature } from "chartjs-chart-geo"
import { feature } from "topojson-client"

Chart.register(...registerables, ChoroplethController, ProjectionScale, ColorScale, GeoFeature)

// Renders a dark-themed world choropleth of visit counts.
// Hover tooltip shows country total + city breakdown.
//
// Expected data shape (via data-visits-map-countries-value):
//   [{ iso_numeric: "840", country_name: "United States", total_visits: 28,
//      cities: [{ city_name: "Seattle", visits_count: 5 }, ...] }]
export default class extends Controller {
  static targets = ["canvas", "empty"]
  static values = { countries: Array }

  async connect() {
    if (!this.hasCanvasTarget) return

    if (this.countriesValue.length === 0) {
      this.showEmpty()
      return
    }

    try {
      const world = await this.fetchWorldTopology()
      this.renderChart(world)
    } catch (err) {
      console.error("[visits-map] Failed to render", err)
      this.showEmpty()
    }
  }

  disconnect() {
    this.chart?.destroy()
  }

  // ─── private ──────────────────────────────────────────────────────────────

  async fetchWorldTopology() {
    const response = await fetch("https://cdn.jsdelivr.net/npm/world-atlas@2/countries-110m.json")
    if (!response.ok) throw new Error(`TopoJSON fetch failed: ${response.status}`)
    const world = await response.json()
    return feature(world, world.objects.countries).features
  }

  renderChart(countryFeatures) {
    // Match visits to map features by ISO 3166-1 numeric code (feature.id).
    const dataById = new Map()
    this.countriesValue.forEach((c) => {
      if (c.iso_numeric) dataById.set(String(c.iso_numeric), c)
    })
    const maxVisits = Math.max(...this.countriesValue.map((c) => c.total_visits), 1)

    const chartData = countryFeatures.map((f) => ({
      feature: f,
      value: dataById.get(String(f.id))?.total_visits || 0,
    }))

    this.chart = new Chart(this.canvasTarget.getContext("2d"), {
      type: "choropleth",
      data: {
        labels: countryFeatures.map((f) => f.properties.name),
        datasets: [{
          label: "Visits",
          data: chartData,
          borderColor: "#24252b",
          borderWidth: 0.5,
          hoverBorderColor: "#5b9fff",
          hoverBorderWidth: 1.25,
        }],
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        showOutline: false,
        showGraticule: false,
        plugins: {
          legend: { display: false },
          tooltip: {
            backgroundColor: "#101112",
            borderColor: "#2a2b30",
            borderWidth: 1,
            titleColor: "#f7f8f8",
            titleFont: { family: "Geist, ui-sans-serif, system-ui", size: 13, weight: "600" },
            bodyColor: "#9ca3af",
            bodyFont: { family: "Geist Mono, ui-monospace", size: 11 },
            padding: 12,
            cornerRadius: 6,
            displayColors: false,
            callbacks: {
              title: (items) => items[0]?.raw.feature.properties.name || "",
              label: (item) => {
                const entry = dataById.get(String(item.raw.feature.id))
                if (!entry) return "No visits"

                const lines = [`${entry.total_visits} ${entry.total_visits === 1 ? "visit" : "visits"}`]
                const topCities = entry.cities.slice(0, 5)
                if (topCities.length) lines.push("")
                topCities.forEach((c) => lines.push(`  ${c.city_name} · ${c.visits_count}`))
                if (entry.cities.length > 5) {
                  lines.push(`  +${entry.cities.length - 5} more`)
                }
                return lines
              },
            },
          },
        },
        scales: {
          projection: {
            axis: "x",
            projection: "equalEarth",
          },
          color: {
            axis: "x",
            min: 0,
            max: maxVisits,
            quantize: 6,
            legend: { display: false },
            interpolate: (value) => {
              if (value === 0) return "#18191c"
              const t = Math.min(value, 1)
              const lerp = (a, b) => Math.round(a + (b - a) * t)
              return `rgb(${lerp(0x20, 0x5b)}, ${lerp(0x22, 0x9f)}, ${lerp(0x28, 0xff)})`
            },
          },
        },
      },
    })
  }

  showEmpty() {
    if (this.hasCanvasTarget) this.canvasTarget.style.display = "none"
    if (this.hasEmptyTarget) {
      this.emptyTarget.classList.remove("hidden")
      this.emptyTarget.classList.add("flex")
    }
  }
}
