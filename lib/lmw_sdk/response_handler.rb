# frozen_string_literal: true

require 'json'
require_relative 'error'

module LmwSdk
  module ResponseHandler
    module_function

    def handle_body(response_body, http_code)
      body = response_body.to_s
      body = '{}' if body.strip.empty?

      decoded = JSON.parse(body)
    rescue JSON::ParserError
      preview = body.length > 100 ? body[0, 100] : body
      raise LicenseManagerError.new(
        "Invalid response from API (Status #{http_code}). Expected JSON, received: #{preview}",
        api_error_code: 'invalid_json',
        http_status_code: http_code
      )
    else
      handle_decoded(decoded, http_code)
    end

    def handle_decoded(decoded, http_code)
      unless http_code >= 200 && http_code < 300
        code, message = extract_error_fields(decoded)
        raise LicenseManagerError.new(
          "API request failed with HTTP #{http_code}.",
          api_error_code: code || 'http_error',
          api_error_message: message || 'Unknown HTTP error.',
          response_data: decoded,
          http_status_code: http_code
        )
      end

      if decoded.is_a?(Hash) && decoded['success'] == false
        data = decoded['data']
        inner_code = 'api_error'
        inner_message = 'Unknown API error.'
        if data.is_a?(Hash)
          inner_code = data['code'].to_s if data['code']
          inner_message = data['message'].to_s if data['message']
        end
        raise LicenseManagerError.new(
          'API returned success=false.',
          api_error_code: inner_code,
          api_error_message: inner_message,
          response_data: decoded,
          http_status_code: http_code
        )
      end

      return decoded['data'] if decoded.is_a?(Hash) && decoded.key?('data')

      decoded
    end

    def extract_error_fields(decoded)
      return ['http_error', 'Unknown HTTP error.'] unless decoded.is_a?(Hash)

      [decoded['code']&.to_s, decoded['message']&.to_s]
    end
  end
end
