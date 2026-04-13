class GeolocationWorker < ApplicationJob
  queue_as :geolocation_worker

  def perform(visit_id)
    visit = Visit.find_by(id: visit_id)
    return unless visit

    geolocation_data = GeolocationService.new(visit.ip_address).call
    return unless geolocation_data

    visit.update(
      country: geolocation_data[:country],
      city: geolocation_data[:city],
      latitude: geolocation_data[:latitude],
      longitude: geolocation_data[:longitude],
    )
  end
end
