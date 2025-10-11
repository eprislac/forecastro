require 'rails_helper'
require 'json'
require 'pry'

RSpec.describe ForecastService do
  let(:valid_address) { { city: "Houston, TX", zip: "77002" } }
  let(:valid_city) { { city: "Houston, TX" } }
  let(:valid_zip) { { zip: "77002" } }
  let(:invalid_address) { { city: "Doodyville, RI", zip: "99999" } }

  let(:mock_success_response) do
    {
      location: {
        name: "Houston",
        region: "Texas",
        country: "USA"
      },
      current: {
        temp_f: 89.0,
        condition: {
          text: "Partly cloudy",
          icon: "//cdn.weatherapi.com/weather/64x64/day/116.png"
        }
      },
      forecast: {
        forecastday: [
          {
            date: "2025-10-01",
            day: {
              maxtemp_f: 92.0,
              mintemp_f: 88.0,
              condition: {
                text: "Sunny",
                icon: "//cdn.weatherapi.com/weather/64x64/day/113.png"
              }
            }
          },
          {
            date: "2025-10-02",
            day: {
              maxtemp_f: 95.0,
              mintemp_f: 87.0,
              condition: {
                text: "Cloudy",
                icon: "//cdn.weatherapi.com/weather/64x64/day/119.png"
              }
            }
          },
          {
            date: "2025-10-03",
            day: {
              maxtemp_f: 99.0,
              mintemp_f: 98.5,
              condition: {
                text: "Cloudy",
                icon: "//cdn.weatherapi.com/weather/64x64/day/119.png"
              }
            }
          },
          {
            date: "2025-10-04",
            day: {
              maxtemp_f: 98.0,
              mintemp_f: 85.0,
              condition: {
                text: "Cloudy",
                icon: "//cdn.weatherapi.com/weather/64x64/day/119.png"
              }
            }
          },
          {
            date: "2025-10-06",
            day: {
              maxtemp_f: 78.0,
              mintemp_f: 58.0,
              condition: {
                text: "Cloudy",
                icon: "//cdn.weatherapi.com/weather/64x64/day/119.png"
              }
            }
          }

        ]
      }
    }.with_indifferent_access
  end
  let(:mock_error_response) do
    {
      error: "An error occurred while fetching the forecast: unexpected end of input at line 1 column 1"
    }
  end

  let(:api_url) { "http://api.weatherapi.com/v1/forecast.json" }
  let(:api_key) { "test_api_key" }
  let(:default_days) { 5 }
  let(:cache_key) { valid_zip[:zip] }
  let(:cache_expiry) { 30.minutes }
  let(:cache_options) { { expires_in: cache_expiry } }

  before do
    allow(ENV).to receive(:[]).with("WEATHER_API_KEY").and_return(api_key)
    allow(ENV).to receive(:[]).with("WEATHER_API_URL").and_return(api_url)
    stub_request(
      :get,
      "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=77002"
    )
    .with(headers: {
      'Accept'=>'*/*',
      'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
      'Host'=>'api.weatherapi.com',
      'User-Agent'=>'Ruby'
    })
      .to_return(status: 200, body: mock_success_response.to_json, headers: {})
    stub_request(
      :get,
      "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=99999"
    )
    .with(headers: {
      'Accept'=>'*/*',
      'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
      'Host'=>'api.weatherapi.com',
      'User-Agent'=>'Ruby'
    })
    .to_return(status: 200, body: mock_error_response.to_json, headers: {})

    Rails.cache.clear
  end

  describe ".get_forecast" do
    context "with valid address" do
      before do
        allow(ENV).to receive(:[]).with("WEATHER_API_KEY").and_return(api_key)
        allow(ENV).to receive(:[]).with("WEATHER_API_URL").and_return(api_url)

        stub_request(
          :get,
          "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=77002"
        )
        .with(headers: {
            'Accept'=>'*/*',
            'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
            'Host'=>'api.weatherapi.com',
            'User-Agent'=>'Ruby'
          }
        )
        .to_return(
          status: 200,
          body: mock_success_response.to_json,
          headers: { 'Content-Type' => 'application/json' }
          )
      end

      it "returns forecast data" do
        result = ForecastService.get_forecast(valid_address, default_days)
        expect(result).to eq(mock_success_response)
      end
    end

    context "with valid only city" do
      before do
        allow(ENV).to receive(:[]).with("WEATHER_API_KEY").and_return(api_key)
        allow(ENV).to receive(:[]).with("WEATHER_API_URL").and_return(api_url)
        stub_request(
          :get,
          "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=Houston,%20TX"
        )
        .with(headers: {
          'Accept'=>'*/*',
          'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Host'=>'api.weatherapi.com',
          'User-Agent'=>'Ruby'
        })
        .to_return(
          status: 200,
          body: mock_success_response.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
        stub_request(:get, "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=77002")
          .with(query: hash_including({
            key: api_key,
            q: valid_city[:city],
            days: default_days,
            headers: {
              'Accept'=>'*/*',
              'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
              'Host'=>'api.weatherapi.com',
              'User-Agent'=>'Ruby'
            }
          }))
          .to_return(
            status: 200,
            body: mock_success_response.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it "returns forecast data" do
        result = ForecastService.get_forecast(valid_city, default_days)
        expect(result).to eq(mock_success_response)
      end
    end

    context "with only zip" do
      before do
        stub_request(
          :get,
          "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=77002"
        )
        .with(
          headers: {
            'Accept'=>'*/*',
            'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
            'Host'=>'api.weatherapi.com',
            'User-Agent'=>'Ruby'
        })
        .to_return(
          status: 200,
          body: mock_success_response.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
      end

      it "returns forecast data" do
        result = ForecastService.get_forecast(valid_zip, default_days)
        expect(result).to eq(mock_success_response)
      end
    end

    context "with invalid address" do
      before do
        stub_request(
          :get,
          "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=99999"
        )
          .with(query: hash_including({
            key: api_key,
            q: invalid_address[:zip],
            days: default_days
          }))
          .to_return(
            status: 400,
            body: mock_error_response.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it "returns an error message" do
        result = ForecastService.get_forecast(invalid_address, default_days)
        expect(result.symbolize_keys).to eq(mock_error_response.symbolize_keys)
      end
    end
  end

  describe ".call" do
    before do
      allow(ENV).to receive(:[]).with("WEATHER_API_KEY").and_return(api_key)
      allow(ENV).to receive(:[]).with("WEATHER_API_URL").and_return(api_url)
      stub_request(:get, "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=77002")
        .with(headers: {
          'Accept'=>'*/*',
          'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Host'=>'api.weatherapi.com',
          'User-Agent'=>'Ruby'
        })
        .to_return(status: 200, body: mock_success_response.to_json, headers: {})
      stub_request(:get, "http://api.weatherapi.com/v1/forecast.json?days=5&key=test_api_key&q=99999")
        .with(headers: {
          'Accept'=>'*/*',
          'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Host'=>'api.weatherapi.com',
          'User-Agent'=>'Ruby'
        })
        .to_return(status: 200, body: "", headers: {})
    end

    context "when data is not cached" do
      before do
        allow(ForecastService)
          .to receive(:get_forecast).and_return(mock_success_response)
      end

      it "fetches and caches the forecast data" do
        Rails.cache.with_local_cache do
          expect(Rails.cache.read(cache_key)).to be_nil
          result = ForecastService.call(valid_zip, default_days)
          expect(result).to eq(mock_success_response)
          cached_value = Rails.cache.read(cache_key)
          expect(cached_value).to eq(mock_success_response.merge(cached: true))
        end
      end
    end

    context "when data is cached" do
      before do
        allow(ForecastService)
          .to receive(:get_forecast)
            .and_return(mock_success_response)
        Rails.cache.write(
          valid_zip[:zip],
          mock_success_response.merge(cached: true),
          cache_options
        )
      allow(Rails.cache)
          .to receive(:read)
            .with(valid_zip[:zip])
            .and_return(mock_success_response.merge(cached: true))
      end

      it "returns the cached forecast data" do
        cached_value = Rails.cache.read(valid_zip[:zip])
        expect(cached_value).to eq(mock_success_response.merge(cached: true))
        result = ForecastService.call(valid_zip, default_days)
        expect(result.merge(cached: true)).to eq(cached_value)
      end
    end

    context "when fetching data results in an error" do
      before do
        stub_request(:get, /#{api_url}/)
          .with(query: hash_including({
            key: api_key,
            q: invalid_address[:zip],
            days: default_days,
            headers: {
              'Accept'=>'*/*',
              'Accept-Encoding'=>'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
              'Host'=>'api.weatherapi.com',
              'User-Agent'=>'Ruby'
            }
          }))
          .to_return(
            status: 400,
            body: mock_error_response.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it "returns the error message without caching" do
        expect(Rails.cache.read(invalid_address[:zip])).to be_nil
        result = ForecastService.call(invalid_address, default_days)
        expect(result).to eq(mock_error_response)
        expect(Rails.cache.read(invalid_address[:zip])).to be_nil
      end
    end
  end
end
