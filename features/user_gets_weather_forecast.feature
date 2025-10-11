Feature: User gets weather forecast
  A user visits the site and looks up weather forecast data for their address

  Scenario: User provides valid city
    Given  I visit the weather forecast page
    When I enter 'Denver, CO' into the 'city' field
    # And I click the 'Get Forecast' button
    Then I should see the current weather conditions
    And I should see a 5-day weather forecast
    And I should see appropriate weather icons for each day
  
  Scenario: User provides invalid city name
    Given  I visit the weather forecast page
    When I enter 'InvalidCity' into the 'city' field
    # And I click the 'Get Forecast' button
    Then I should not see any weather data

  Scenario: User provides valid zip code
    Given  I visit the weather forecast page
    When I enter '80202' into the 'zip' field
    # And I click the 'Get Forecast' button
    Then I should see the current weather conditions
    And I should see a 5-day weather forecast
    And I should see appropriate weather icons for each day

  Scenario: User provides zip code for cached value
    Given  I visit the weather forecast page
    And the value for zip code '80202' is cached
    When I enter '80202' into the 'zip' field
    # And I click the 'Get Forecast' button
    Then I should see the current weather conditions
    And I should see a 5-day weather forecast
    And I should see appropriate weather icons for each day
    And I should see an indicator that the data was retrieved from cache

  Scenario: User provides invalid zip code
    Given  I visit the weather forecast page
    When I enter '99999' into the 'zip' field
    # And I click the 'Get Forecast' button
    Then I should not see any weather data
