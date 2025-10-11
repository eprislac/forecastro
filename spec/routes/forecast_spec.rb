require 'rails_helper'

RSpec.describe ForecastController, type: :routing do
  describe "routing" do
    it "routes to #index" do
      expect(get: "/").to route_to("forecast#index")
    end

    it "routes to #get_forecast" do
      expect(post: "/get_forecast").to route_to("forecast#get_forecast")
    end
  end
end
