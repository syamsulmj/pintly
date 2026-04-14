class Rack::Attack
  # Throttle URL creation: 30 requests per hour per user session
  throttle("url_creation/session", limit: 30, period: 1.hour) do |req|
    if req.path == "/shortened_urls" && req.post?
      req.env["rack.session"]["session_id"]
    end
  end

  # Throttle redirects: 100 requests per minute per IP
  throttle("redirects/ip", limit: 100, period: 1.minute) do |req|
    # Match single path segment (short codes) but not known paths
    if req.path.match?(%r{\A/[a-zA-Z0-9]{1,15}\z}) && req.get?
      req.ip
    end
  end

  # Throttle login attempts: 10 per minute per IP
  throttle("logins/ip", limit: 10, period: 1.minute) do |req|
    if req.path == "/login" && req.post?
      req.ip
    end
  end

  # Return 429 with a helpful message
  self.throttled_responder = lambda do |matched, period, limit, request|
    now = Time.now.utc
    retry_after = (period - (now.to_i % period)).to_s

    [
      429,
      { "Content-Type" => "text/plain", "Retry-After" => retry_after },
      [ "Rate limit exceeded. Please try again later.\n" ]
    ]
  end
end
