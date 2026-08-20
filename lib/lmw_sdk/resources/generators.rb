# frozen_string_literal: true

module LmwSdk
  module Resources
    # Mirrors PHP LicenseManagerSDK\Resources\Generators.
    class Generators
      def initialize(http)
        @http = http
      end

      def list
        @http.get('generators')
      end

      def get(generator_id)
        @http.get("generators/#{generator_id.to_i}")
      end

      def create(data)
        @http.post('generators', data)
      end

      def update(generator_id, data)
        @http.put("generators/#{generator_id.to_i}", data)
      end

      def delete(generator_id)
        @http.delete("generators/#{generator_id.to_i}")
      end

      def generate(generator_id, data)
        @http.post("generators/#{generator_id.to_i}/generate", data)
      end
    end
  end
end
