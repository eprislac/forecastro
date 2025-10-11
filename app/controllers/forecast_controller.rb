class ForecastController < ApplicationController
  def index
  end

  # GET /forecast.json
  def get_forecast
    Rails.logger.debug("Forecast params: #{forecast_params.inspect}")
    if forecast[:error].present?
      raise StandardError, forecast[:error]
    else
      @forecast = forecast
      Rails.logger.debug("Forecast result: #{@forecast.inspect}")
      respond_to do |format|
        format.turbo_stream {
          Rails.logger.debug("Rendering turbo stream response")
          render turbo_stream: turbo_stream
            .replace(
              "get_forecast",
              partial: "forecast/results",
              locals: { forecast: forecast.with_indifferent_access  }
            )
        }
        format.html {
          Rails.logger.debug("Rendering html response")
          render turbo_stream: turbo_stream
            .replace(
              "get_forecast",
              partial: "forecast/results",
              locals: { forecast: forecast.with_indifferent_access  }
            ), headers: { "Turbo-Frame" => "get_forecast", content_type: "text/vnd.turbo-stream.html" }
        }
        format.json { render json: forecast, status: :ok, layout: false }
      end
    end
  rescue StandardError => e
    Rails.logger.debug("Error fetching forecast: #{e.message}")
    render json: {
      error: e.message
    }, status: :unprocessable_entity, layout: false
  end

  private

  def forecast_params
    params.permit(:city, :zip, :authenticity_token)
  end

  def forecast
    @forecast ||= ForecastService.call(forecast_params.to_h.symbolize_keys)
  end
end
