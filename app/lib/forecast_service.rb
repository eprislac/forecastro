module ForecastService
  require "net/http"
  require "json"

  # @param address [Hash] The location for which to get the weather forecast.
  # The address hash should include either :city or :zip key.
  # Example: { city: "San Francisco, CA" } or { zip: "94103" }
  # @param days [Integer] Number of days to forecast (default is 5).
  # @return [Hash] The weather forecast data or an error message.
  def self.get_forecast(address, days = 5)
    key = ENV["WEATHER_API_KEY"]
    raise ArgumentError, "WEATHER_API_KEY must be set in environment variables" if key.nil? || key.empty?
    uri = URI(ENV["WEATHER_API_URL"])
    Rails.logger.debug("Weather API URL: #{uri}")
    Rails.logger.debug("Weather API Key: #{ENV['WEATHER_API_KEY'] ? 'Present' : 'Missing'}")
    query = (address[:zip].nil? || address[:zip].empty?) ? address[:city] : address[:zip]
    params = { key: key, q: query, days: days }
    raise ArgumentError, "Address must be a Hash" unless address.is_a?(Hash)
    raise ArgumentError, "Address must include :city or :zip" unless address[:zip] || address[:city]
    raise ArgumentError, "Days must be a positive integer" unless days.is_a?(Integer) && days.positive?
    Raise ArgumentError, "WEATHER_API_URL must be set in environment variables" if ENV["WEATHER_API_URL"].nil? || ENV["WEATHER_API_URL"].empty?
    uri.query = URI.encode_www_form(params)

    response = Net::HTTP.get(uri)
    JSON.parse(response)
  rescue ArgumentError => e
    Rails.logger.debug("Argument error: #{e.message}")
    { error: e.message }
  rescue StandardError => e
    Rails.logger.debug("Error fetching forecast: #{e.message}")
    { error: "An error occurred while fetching the forecast: #{e.message}" }
  end

  # Convenience method to call the service.
  # Caches result if queried by zip code.
  # Returns a cached result if available.
  # @param address [Hash] The location for which to get the weather forecast.
  # @param days [Integer] Number of days to forecast (default is 5).
  # @return [Hash] The weather forecast data or an error message.
  def self.call(address, days = 5)
    query_val = address[:zip] || address[:city]
    # first, check cache if zip code is provided
    if address[:zip].present?
      Rails.logger.debug("Checking cache for: #{query_val}")
      cached_value = Rails.cache.read(query_val)
      return cached_value unless cached_value.nil?
    end
    Rails.logger.debug("Cache miss for: #{query_val}")
    Rails.logger.debug("Fetching forecast for address: #{address.inspect}, days: #{days}")
    # fetch forecast from Weather API
    result = get_forecast(address, days)

    if address[:zip].present? && result[:error].nil?
      Rails.cache.write(query_val, result.merge(cached: true), expires_in: 30.minutes)
    end

    result

  rescue StandardError => e
    Rails.logger.debug("Error in call method: #{e.message}")
    { error: e.message }
  end
end
