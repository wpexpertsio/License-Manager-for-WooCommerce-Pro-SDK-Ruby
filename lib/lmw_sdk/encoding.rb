# frozen_string_literal: true

require 'cgi'

module LmwSdk
  module Encoding
    module_function

    # Path segment encoding (PHP rawurlencode).
    def encode_path_component(value)
      CGI.escape(value.to_s).tr('+', '%20')
    end
  end
end
