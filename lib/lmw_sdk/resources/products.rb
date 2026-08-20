# frozen_string_literal: true

require_relative '../encoding'

module LmwSdk
  module Resources
    # Mirrors PHP LicenseManagerSDK\Resources\Products (Pro).
    class Products
      def initialize(http)
        @http = http
      end

      def ping(data)
        @http.post('products/ping', data)
      end

      def update(license_key)
        @http.get("products/update/#{Encoding.encode_path_component(license_key)}")
      end

      # Returns signed download URL without issuing the HTTP request (PHP SDK behavior).
      def download_url(license_key)
        @http.build_url("products/download/latest/#{Encoding.encode_path_component(license_key)}")
      end
    end
  end
end
