# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

require_relative 'response_handler'

module LmwSdk
  # Client for lmfwc/v1/public/* (no WooCommerce consumer query-string auth).
  # Body fields: public_key, license_key, domain (snake_case JSON).
  class LicenseManagerPublicClient
    V1_NAMESPACE = 'lmfwc/v1'

    def initialize(store_url:, timeout: 30)
      @store_url = store_url.to_s.chomp('/')
      @timeout = timeout
    end

    def activate(body)
      post('public/activate', body)
    end

    def reactivate(body)
      post('public/reactivate', body)
    end

    def deactivate(body)
      post('public/deactivate', body)
    end

    def validate(body)
      post('public/validate', body)
    end

    def installed(body)
      post('public/installed', body)
    end

    def build_url(path)
      "#{@store_url}/wp-json/#{V1_NAMESPACE}/#{path.to_s.delete_prefix('/')}"
    end

    private

    def post(path, body)
      uri = URI(build_url(path))
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.open_timeout = @timeout
      http.read_timeout = @timeout

      req = Net::HTTP::Post.new(uri)
      req['Accept'] = 'application/json'
      req['Content-Type'] = 'application/json'
      req.body = JSON.generate(body)

      response = http.request(req)
      ResponseHandler.handle_body(response.body, response.code.to_i)
    rescue LicenseManagerError
      raise
    rescue StandardError => e
      raise LicenseManagerError.new(
        "HTTP request failed: #{e.message}",
        api_error_code: 'http_error'
      )
    end
  end
end
