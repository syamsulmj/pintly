class GeolocationService
  PRIVATE_RANGES = [
    IPAddr.new("127.0.0.0/8"),
    IPAddr.new("10.0.0.0/8"),
    IPAddr.new("172.16.0.0/12"),
    IPAddr.new("192.168.0.0/16"),
    IPAddr.new("::1"),
  ].freeze

  def initialize(ip_address)
    @ip_address = ip_address.to_s
  end

  def call
    return nil if private_ip?(@ip_address)

    response = Geocoder.search(@ip_address).first
    return nil if response.nil? || response.country.nil?

    {
      country: response.country,
      city: response.city,
      latitude: response.latitude,
      longitude: response.longitude,
    }
  rescue Geocoder::Error, SocketError, Timeout::Error
    nil
  end

  private

  def private_ip?(ip)
    ip_addr = IPAddr.new(ip)
    PRIVATE_RANGES.any? { |range| range.include?(ip_addr) }
  rescue IPAddr::InvalidAddressError
    true # Treat invalid IPs as private to avoid unnecessary geolocation attempts
  end
end
