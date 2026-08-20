# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

require_relative 'response_handler'

module LmwSdk
  # HTTP transport — same URL layout and JSON handling as the PHP HttpClient.
  class HttpClient
    DEFAULT_API_NAMESPACE = 'lmfwc/v2'

    def initialize(store_url:, consumer_key:, consumer_secret:, api_namespace: DEFAULT_API_NAMESPACE, timeout: 30)
      @store_url = store_url.to_s.chomp('/')
      @consumer_key = consumer_key
      @consumer_secret = consumer_secret
      @api_namespace = api_namespace.to_s.strip.delete_prefix('/').delete_suffix('/')
      @timeout = timeout
    end

    # Builds {store}/wp-json/{namespace}/{endpoint}?consumer_key=...&consumer_secret=...
    def build_url(endpoint, params = {})
      path = endpoint.to_s.delete_prefix('/')
      base = "#{@store_url}/wp-json/#{@api_namespace}/#{path}"

      query = {
        'consumer_key' => @consumer_key,
        'consumer_secret' => @consumer_secret
      }
      params.each do |key, value|
        next if value.nil?

        query[key.to_s] = value
      end

      "#{base}?#{URI.encode_www_form(query)}"
    end

    def get(endpoint, params = {})
      request('GET', endpoint, params: params)
    end

    def post(endpoint, body = {})
      request('POST', endpoint, body: body)
    end

    def put(endpoint, body = {})
      request('PUT', endpoint, body: body)
    end

    def delete(endpoint)
      request('DELETE', endpoint)
    end

    private

    def request(method, endpoint, params: {}, body: nil)
      uri = URI(build_url(endpoint, params))
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.open_timeout = @timeout
      http.read_timeout = @timeout

      request_class = {
        'GET' => Net::HTTP::Get,
        'POST' => Net::HTTP::Post,
        'PUT' => Net::HTTP::Put,
        'DELETE' => Net::HTTP::Delete
      }.fetch(method)

      req = request_class.new(uri)
      req['Accept'] = 'application/json'
      req['Content-Type'] = 'application/json'

      if body && !body.empty? && %w[POST PUT].include?(method)
        req.body = JSON.generate(body)
      end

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
