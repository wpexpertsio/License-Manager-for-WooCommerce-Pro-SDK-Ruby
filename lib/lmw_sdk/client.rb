# frozen_string_literal: true

require_relative 'http_client'
require_relative 'resources/licenses'
require_relative 'resources/generators'
require_relative 'resources/products'
require_relative 'resources/customers'
require_relative 'resources/applications'

module LmwSdk
  # Main entry point — mirrors PHP LicenseManagerClient.
  class LicenseManagerClient
    VERSION = LmwSdk::VERSION
    DEFAULT_API_NAMESPACE = HttpClient::DEFAULT_API_NAMESPACE

    attr_reader :http, :store_url

    def initialize(config = nil, **options)
      config = normalize_config((config || {}).merge(options))
      validate_config!(config)

      @store_url = config[:store_url].to_s.chomp('/')
      @http = HttpClient.new(
        store_url: config[:store_url],
        consumer_key: config[:consumer_key],
        consumer_secret: config[:consumer_secret],
        api_namespace: config.fetch(:api_namespace, DEFAULT_API_NAMESPACE),
        timeout: config.fetch(:timeout, 30)
      )

      @licenses = nil
      @generators = nil
      @products = nil
      @customers = nil
      @applications = nil
    end

    def licenses
      @licenses ||= Resources::Licenses.new(@http)
    end

    def generators
      @generators ||= Resources::Generators.new(@http)
    end

    def products
      @products ||= Resources::Products.new(@http)
    end

    def customers
      @customers ||= Resources::Customers.new(@http)
    end

    def applications
      @applications ||= Resources::Applications.new(@http)
    end

    private

    def normalize_config(config)
      raise ArgumentError, 'License Manager SDK: config must be a Hash.' unless config.is_a?(Hash)

      config.transform_keys(&:to_sym)
    end

    def validate_config!(config)
      %i[store_url consumer_key consumer_secret].each do |key|
        if config[key].nil? || config[key].to_s.strip.empty?
          raise ArgumentError, %(License Manager SDK: Missing required config key "#{key}".)
        end
      end
    end
  end
end
