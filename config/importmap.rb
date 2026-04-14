# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"

pin "chart.js", to: "https://esm.sh/chart.js@4.4.4"
pin "chart.js/helpers", to: "https://esm.sh/chart.js@4.4.4/helpers"
pin "chartjs-chart-geo", to: "https://esm.sh/chartjs-chart-geo@4.3.3?external=chart.js,chart.js/helpers,topojson-client"
pin "topojson-client", to: "https://esm.sh/topojson-client@3.1.0"
