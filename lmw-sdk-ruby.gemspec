# frozen_string_literal: true

require_relative 'lib/lmw_sdk/version'

Gem::Specification.new do |spec|
  spec.name          = 'lmw-sdk-ruby'
  spec.version       = LmwSdk::VERSION
  spec.authors       = ['License Manager SDK']
  spec.summary       = 'Ruby client for the License Manager for WooCommerce (lmfwc/v2) REST API.'
  spec.description   = 'Mirrors the official PHP SDK endpoints for licenses, generators, products, customers, and applications.'
  spec.homepage      = 'https://licensemanager.at/'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 2.7.0'

  spec.files = Dir.chdir(__dir__) do
    lib_files = Dir['lib/**/*.rb']
    bin_files = Dir['bin/**/*'].select { |f| File.file?(f) }
    root_files = %w[lmw-sdk-ruby.gemspec .gitignore README.md run-local-env.bat.example]
    (lib_files + bin_files + root_files).select { |f| File.file?(f) }
  end

  spec.require_paths = ['lib']
  spec.metadata = {
    'homepage_uri' => 'https://licensemanager.at/',
    'source_code_uri' => 'https://licensemanager.at/docs/'
  }
end
