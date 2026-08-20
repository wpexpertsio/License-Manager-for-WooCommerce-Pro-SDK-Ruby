# frozen_string_literal: true

require_relative '../encoding'

module LmwSdk
  module Resources
    # Mirrors PHP LicenseManagerSDK\Resources\Licenses.
    class Licenses
      def initialize(http)
        @http = http
      end

      def list(params = {})
        @http.get('licenses', params)
      end

      def get(license_key)
        @http.get("licenses/#{Encoding.encode_path_component(license_key)}")
      end

      def create(data)
        @http.post('licenses', data)
      end

      def update(license_key, data)
        @http.put("licenses/#{Encoding.encode_path_component(license_key)}", data)
      end

      def delete(license_key)
        @http.delete("licenses/#{Encoding.encode_path_component(license_key)}")
      end

      def activate(license_key, params = {})
        @http.get("licenses/activate/#{Encoding.encode_path_component(license_key)}", params)
      end

      def deactivate(license_key, params = {})
        @http.get("licenses/deactivate/#{Encoding.encode_path_component(license_key)}", params)
      end

      def reactivate(license_key, params = {})
        @http.get("licenses/activate/#{Encoding.encode_path_component(license_key)}", params)
      end

      def validate(license_key)
        @http.get("licenses/validate/#{Encoding.encode_path_component(license_key)}")
      end
    end
  end
end
