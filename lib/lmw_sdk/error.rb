# frozen_string_literal: true

module LmwSdk
  # Mirrors LicenseManagerSDK\LicenseManagerException from the PHP SDK.
  class LicenseManagerError < StandardError
    attr_reader :api_error_code, :api_error_message, :response_data, :http_status_code

    def initialize(
      message = '',
      api_error_code: nil,
      api_error_message: nil,
      response_data: nil,
      http_status_code: 0
    )
      super(message)
      @api_error_code = api_error_code
      @api_error_message = api_error_message
      @response_data = response_data
      @http_status_code = http_status_code
    end

    def to_s
      "#{self.class}: #{message} (Http=#{@http_status_code}, Code=#{@api_error_code}, ApiMessage=#{@api_error_message})"
    end
  end
end
