require 'rails_helper'

RSpec.describe "Forecasts", type: :request do
  describe "GET /index" do
    it "renders a successful response" do
      get forecast_url
      expect(response).to be_successful
    end
  end

  describe "POST /get_forecast" do
    let(:valid_headers) do
      { "Content-Type" => "application/json" }
    end
    before do
      allow_any_instance_of(ForecastController)
        .to receive(:forecast).and_return({
          location: { name: "Springfield", region: "IL", country: "USA" },
          current: { temp_f: 75.0, condition: { text: "Sunny" } },
          forecast: { forecastday: [] }
        })
    end
    it "renders a successful response" do
      post "/get_forecast?zip=62701", headers: valid_headers, as: :json
      expect(response).to be_successful
    end
  end
end
