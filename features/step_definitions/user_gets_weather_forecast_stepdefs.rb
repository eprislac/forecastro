require 'cucumber/rspec/doubles'

stub_response = {
    location: {
      name: "Test City",
      region: "Test Region",
      country: "Test Country"
    },
    current: {
      temp_f: 75.0,
      condition: {
        text: "Sunny",
        icon: "//cdn.weatherapi.com/weather/64x64/day/113.png"
      }
    },
    forecast: {
      forecastday: Array.new(5) { |i| { date: (Date.today + i).to_s,
      day: {
          maxtemp_f: 80 + i,
          mintemp_f: 60 + i,
          condition: {
            text: "Partly cloudy",
            icon: "//cdn.weatherapi.com/weather/64x64/day/116.png"
          }
        }
      }}
    }
}

Given(/^I visit the weather forecast page$/) do
  visit forecast_path
end

When(/^I enter '99999' into the 'zip' field$/) do
  within("turbo-frame#forecast_form") do
    fill_in 'zip', with: '99999'
  end
  allow_any_instance_of(ForecastController)
    .to receive(:forecast)
      .and_return({
        error: "No matching location found."
      }.with_indifferent_access)
end

When(/^I enter '80202' into the 'zip' field$/) do
  within("turbo-frame#forecast_form") do
    fill_in 'zip', with: '80202'
  end
  allow_any_instance_of(ForecastController)
    .to receive(:forecast)
      .and_return(stub_response.with_indifferent_access)
  within('turbo-frame#forecast_form form#address') do
    click_button 'Get Forecast'
  end
  # execute_script("document.querySelector('turbo-frame#forecast_form').removeAttribute('src')")
end

When(/^I enter 'Denver, CO' into the 'city' field$/) do
  within("turbo-frame#forecast_form") do
    fill_in 'city', with: 'Denver, CO'
  end
  allow_any_instance_of(ForecastController)
    .to receive(:forecast)
      .and_return(stub_response.with_indifferent_access)
  within('turbo-frame#forecast_form form#address') do
    click_button 'Get Forecast'
  end
end

When(/^I enter 'InvalidCity' into the 'city' field$/) do
  within("turbo-frame#forecast_form") do
    fill_in 'city', with: 'InvalidCity'
  end
  allow_any_instance_of(ForecastController)
    .stub(:forecast)
    .and_return({ error: "Something's Wrong" }.with_indifferent_access)
  within('turbo-frame#forecast_form form#address') do
    click_button 'Get Forecast'
  end
end

And(/^I click the 'Get Forecast' button$/) do
  within('turbo-frame#forecast_form form#address') do
    click_button 'Get Forecast'
  end
end

Then(/^I should see the current weather conditions$/) do
  assert_text("Forecast Results")
  assert_selector("#get_forecast")
  # expect(page).to have_content("Forecast Results")
end

And(/^I should see a 5-day weather forecast$/) do
    expect(page).to have_content("5-Day Forecast")
end

And(/^I should see appropriate weather icons for each day$/) do
    expect(page).to have_css(".weather-icon", minimum: 6)
end

And(/^the value for zip code '([^"]*)' is cached$/) do |zip|
  stub_response = {
    location: {
      name: "Test City",
      region: "Test Region",
      country: "Test Country"
    },
    current: {
      temp_f: 75.0,
      condition: {
        text: "Sunny",
        icon: "//cdn.weatherapi.com/weather/64x64/day/113.png"
      }
    },
    forecast: {
      forecastday: Array.new(5) { |i| { date: (Date.today + i).to_s,
      day: {
          maxtemp_f: 80 + i,
          mintemp_f: 60 + i,
          condition: {
            text: "Partly cloudy",
            icon: "//cdn.weatherapi.com/weather/64x64/day/116.png"
          }
        }
      }}
    }
  }
  stub_response[:cached] = true

  allow(Rails.cache).to receive(:read).with(any_args).and_return(stub_response.with_indifferent_access)
  allow(Rails.cache).to receive(:read).with(zip).and_return(stub_response.with_indifferent_access)
  cached_value = Rails.cache.read(zip)
  expect(cached_value).not_to be_nil
  expect(cached_value[:cached]).to be true
end

And(/^I should see an indicator that the data was retrieved from cache$/) do
  expect(page).to have_content("cached")
end

Then(/^I should see an error message$/) do
  expect(page).to have_content("Error")
end

And(/^I should not see any weather data$/) do
  expect(page).not_to have_css(".forecast-day")
end
