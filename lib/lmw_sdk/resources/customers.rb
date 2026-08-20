# frozen_string_literal: true

module LmwSdk
  module Resources
    # Mirrors PHP LicenseManagerSDK\Resources\Customers (Pro).
    class Customers
      def initialize(http)
        @http = http
      end

      def get_licenses(customer_id)
        @http.get("customers/#{customer_id.to_i}/licenses")
      end
    end
  end
end
