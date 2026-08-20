# frozen_string_literal: true

require_relative '../encoding'

module LmwSdk
  module Resources
    # Mirrors PHP LicenseManagerSDK\Resources\Applications (Pro).
    class Applications
      def initialize(http)
        @http = http
      end

      def get(application_id, params = {})
        @http.get("application/#{application_id.to_i}", params)
      end

      # Plugin route: GET /lmfwc/v2/application/download/{activation_token}
      # (not /application/{id}/download?token=…). application_id is kept for SDK parity.
      def download_url(_application_id, access_token)
        token = Encoding.encode_path_component(access_token.to_s)
        @http.build_url("application/download/#{token}")
      end
    end
  end
end
