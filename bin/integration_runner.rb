# frozen_string_literal: true

# Integration runner for all LMW SDK endpoints (mirrors .NET LmwSdk.IntegrationRunner).
#
# Required env:
#   LMW_STORE_URL, LMW_CONSUMER_KEY, LMW_CONSUMER_SECRET
#
# Optional:
#   LMW_LICENSE_KEY, LMW_GENERATOR_ID, LMW_CUSTOMER_ID, LMW_APPLICATION_ID
#   LMW_ACTIVATION_TOKEN, LMW_PUBLIC_KEY, LMW_PUBLIC_DOMAIN
#   LMW_RUN_MUTATIONS=1
#   LMW_HTTP_TIMEOUT_SECONDS=120
#   LMW_POST_LICENSE_JSON, LMW_PUT_LICENSE_JSON, LMW_DELETE_LICENSE_KEY
#   LMW_POST_GENERATOR_JSON, LMW_PUT_GENERATOR_JSON, LMW_DELETE_GENERATOR_ID
#
# Run from repo root (CMD):
#   call run-local-env.bat
#   ruby bin/integration_runner.rb

$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'json'
require 'net/http'
require 'socket'
require 'lmw_sdk'

def truthy?(value)
  return false if value.nil? || value.strip.empty?

  %w[1 true yes].include?(value.strip.downcase)
end

def env(name)
  v = ENV[name]
  v&.strip&.empty? ? nil : v&.strip
end

# activationData.token from v2 licenses.activate (camelCase or snake_case).
def extract_activation_token(data)
  return nil unless data.is_a?(Hash)

  activation = data['activationData'] || data['activation_data']
  if activation.is_a?(Hash)
    token = activation['token']
    return token.to_s.strip unless token.nil? || token.to_s.strip.empty?
  end

  token = data['token']
  token.to_s.strip unless token.nil? || token.to_s.strip.empty?
end

# Plugin versions before the getPackageUrl slash fix return .../v2application/download/...
def normalize_application_download_path(path)
  path.to_s.sub(%r{/lmfwc/v2application/}, '/lmfwc/v2/application/')
end

def print_usage
  warn <<~HELP
    Missing required environment variables (never commit secrets to git):
      LMW_STORE_URL
      LMW_CONSUMER_KEY
      LMW_CONSUMER_SECRET

    Optional:
      LMW_LICENSE_KEY
      LMW_GENERATOR_ID
      LMW_CUSTOMER_ID
      LMW_APPLICATION_ID
      LMW_ACTIVATION_TOKEN
      LMW_PUBLIC_KEY          (required for v1/public/*)
      LMW_PUBLIC_DOMAIN       (default: this machine's hostname)
      LMW_RUN_MUTATIONS=1
      LMW_HTTP_TIMEOUT_SECONDS
      LMW_POST_LICENSE_JSON, LMW_PUT_LICENSE_JSON, LMW_DELETE_LICENSE_KEY
      LMW_POST_GENERATOR_JSON, LMW_PUT_GENERATOR_JSON, LMW_DELETE_GENERATOR_ID
  HELP
end

def run_test(name, stats)
  print "[#{name}] "
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  yield
  ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
  puts "OK (#{ms} ms)"
  stats[:passed] += 1
rescue LmwSdk::LicenseManagerError => e
  ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
  puts "FAIL (#{ms} ms)"
  puts "    #{e.class}: #{e.message}"
  puts "    ApiErrorCode: #{e.api_error_code}" if e.api_error_code
  puts "    ApiErrorMessage: #{e.api_error_message}" if e.api_error_message
  puts "    HttpStatusCode: #{e.http_status_code}" if e.http_status_code.positive?
  stats[:failed] += 1
end

def run_skip_404(name, stats, hint)
  print "[#{name}] "
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  yield
  ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
  puts "OK (#{ms} ms)"
  stats[:passed] += 1
rescue LmwSdk::LicenseManagerError => e
  ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
  if e.http_status_code == 404
    puts "SKIP (#{ms} ms) — HTTP 404."
    puts "    #{hint}"
    stats[:skipped] += 1
  else
    puts "FAIL (#{ms} ms)"
    puts "    #{e.class}: #{e.message}"
    puts "    ApiErrorCode: #{e.api_error_code}" if e.api_error_code
    puts "    ApiErrorMessage: #{e.api_error_message}" if e.api_error_message
    puts "    HttpStatusCode: #{e.http_status_code}" if e.http_status_code.positive?
    stats[:failed] += 1
  end
rescue StandardError => e
  ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
  puts "FAIL (#{ms} ms)"
  puts "    #{e.class}: #{e.message}"
  stats[:failed] += 1
end

def http_get_status(url, timeout: 30)
  uri = URI(url)
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = (uri.scheme == 'https')
  http.open_timeout = timeout
  http.read_timeout = timeout
  req = Net::HTTP::Get.new(uri)
  response = http.request(req)
  response.body.to_s
  response.code.to_i
end

store = env('LMW_STORE_URL')
ck = env('LMW_CONSUMER_KEY')
cs = env('LMW_CONSUMER_SECRET')

if store.nil? || ck.nil? || cs.nil?
  print_usage
  exit 2
end

PLACEHOLDER_KEYS = [
  'ck_your_key', 'cs_your_secret', 'ck_CHANGE_ME', 'cs_CHANGE_ME'
].freeze
if PLACEHOLDER_KEYS.include?(ck) || PLACEHOLDER_KEYS.include?(cs) ||
   ck.include?('CHANGE_ME') || cs.include?('CHANGE_ME')
  warn <<~WARN
    ERROR: LMW_CONSUMER_KEY / LMW_CONSUMER_SECRET are still placeholders in run-local-env.bat.
    WooCommerce → Settings → Advanced → REST API → Add key (Read/Write as needed).
    Edit run-local-env.bat with the real ck_… and cs_… values, then:
      call run-local-env.bat
      ruby bin\\integration_runner.rb
  WARN
  exit 2
end

license_key = env('LMW_LICENSE_KEY')
gen_id = env('LMW_GENERATOR_ID')&.to_i
customer_id = env('LMW_CUSTOMER_ID')&.to_i
app_id = env('LMW_APPLICATION_ID')&.to_i
activation_token = env('LMW_ACTIVATION_TOKEN')
public_key = env('LMW_PUBLIC_KEY')
public_domain = env('LMW_PUBLIC_DOMAIN') || Socket.gethostname
run_mutations = truthy?(env('LMW_RUN_MUTATIONS'))
timeout = (env('LMW_HTTP_TIMEOUT_SECONDS') || '30').to_i
timeout = 30 if timeout < 1

post_license_json = env('LMW_POST_LICENSE_JSON')
put_license_json = env('LMW_PUT_LICENSE_JSON')
delete_license_key = env('LMW_DELETE_LICENSE_KEY')
post_generator_json = env('LMW_POST_GENERATOR_JSON')
put_generator_json = env('LMW_PUT_GENERATOR_JSON')
delete_generator_id = env('LMW_DELETE_GENERATOR_ID')&.to_i

client = LmwSdk::LicenseManagerClient.new(
  store_url: store,
  consumer_key: ck,
  consumer_secret: cs,
  timeout: timeout
)
public_client = LmwSdk::LicenseManagerPublicClient.new(store_url: store, timeout: timeout)

# Filled from v2 activate when mutations run; used for application download + v1 reactivate.
runtime_activation_token = activation_token

stats = { passed: 0, failed: 0, skipped: 0 }

puts "Store: #{store}"
puts "Mutations: #{run_mutations}"
puts "Http timeout: #{timeout} s"
puts 'Note: Application file download is GET /application/download/{activation_token}; the runner validates download_url (streaming may return HTTP 500 to API clients).'
puts '--- v2 (WooCommerce query-string auth) ---'

run_test('GET v2/licenses', stats) { client.licenses.list }

if license_key
  run_test('GET v2/licenses/{license_key}', stats) { client.licenses.get(license_key) }
  run_test('GET v2/licenses/validate/{license_key}', stats) { client.licenses.validate(license_key) }

  if run_mutations
    run_test('GET v2/licenses/activate/{license_key}', stats) do
      result = client.licenses.activate(license_key)
      runtime_activation_token = extract_activation_token(result) || runtime_activation_token
      result
    end
  end
else
  puts '[skip] license-specific v2 routes need LMW_LICENSE_KEY'
end

if post_license_json && run_mutations
  run_test('POST v2/licenses', stats) do
    client.licenses.create(JSON.parse(post_license_json))
  end
elsif run_mutations
  puts '[skip] POST v2/licenses — set LMW_POST_LICENSE_JSON'
end

if put_license_json && run_mutations && license_key
  run_test('PUT v2/licenses/{license_key}', stats) do
    client.licenses.update(license_key, JSON.parse(put_license_json))
  end
elsif run_mutations && license_key
  puts '[skip] PUT v2/licenses — set LMW_PUT_LICENSE_JSON'
end

if delete_license_key && run_mutations
  run_test('DELETE v2/licenses/{license_key}', stats) { client.licenses.delete(delete_license_key) }
elsif run_mutations
  puts '[skip] DELETE v2/licenses — set LMW_DELETE_LICENSE_KEY to a disposable key'
end

run_test('GET v2/generators', stats) { client.generators.list }

if gen_id && gen_id.positive?
  run_test('GET v2/generators/{id}', stats) { client.generators.get(gen_id) }

  if run_mutations
    run_test('POST v2/generators/{id}/generate', stats) do
      client.generators.generate(gen_id, { 'amount' => 1, 'save' => false })
    end
  end

  if post_generator_json && run_mutations
    run_test('POST v2/generators', stats) { client.generators.create(JSON.parse(post_generator_json)) }
  elsif run_mutations
    puts '[skip] POST v2/generators — set LMW_POST_GENERATOR_JSON'
  end

  if put_generator_json && run_mutations
    run_test('PUT v2/generators/{id}', stats) { client.generators.update(gen_id, JSON.parse(put_generator_json)) }
  elsif run_mutations
    puts '[skip] PUT v2/generators/{id} — set LMW_PUT_GENERATOR_JSON'
  end

  if delete_generator_id && delete_generator_id.positive? && run_mutations
    run_test('DELETE v2/generators/{id}', stats) { client.generators.delete(delete_generator_id) }
  elsif run_mutations
    puts '[skip] DELETE v2/generators/{id} — set LMW_DELETE_GENERATOR_ID'
  end
else
  puts '[skip] generator id routes need LMW_GENERATOR_ID'
end

if customer_id && customer_id.positive?
  run_test('GET v2/customers/{id}/licenses', stats) { client.customers.get_licenses(customer_id) }
else
  puts '[skip] GET v2/customers/{id}/licenses needs LMW_CUSTOMER_ID'
end

if license_key
  run_skip_404(
    'GET v2/products/update/{license_key}',
    stats,
    '404 = no update package configured for this license/product.'
  ) { client.products.update(license_key) }

  run_skip_404(
    'GET v2/products/download/latest/{license_key}',
    stats,
    '404 = no download package for this license/product.'
  ) do
    url = client.products.download_url(license_key)
    code = http_get_status(url, timeout: timeout)
    raise LmwSdk::LicenseManagerError.new('No download package.', http_status_code: 404) if code == 404
    raise "GET returned #{code}" if code < 200 || code >= 400
  end
end

if run_mutations && license_key
  run_test('POST v2/products/ping', stats) do
    client.products.ping(
      'license_key' => license_key,
      'product_name' => 'IntegrationRunner',
      'host' => Socket.gethostname
    )
  end
end

if app_id && app_id.positive?
  run_test('GET v2/application/{id}', stats) { client.applications.get(app_id) }

  token_for_download = runtime_activation_token
  if token_for_download
    run_test('GET v2/application/download/{activation_token}', stats) do
      token = token_for_download
      sdk_url = client.applications.download_url(app_id, token)
      info = client.applications.get(app_id, { 'activation_token' => token })
      api_url = info.is_a?(Hash) ? (info['download_url'] || info['downloadUrl']) : nil
      if api_url.nil? || api_url.to_s.strip.empty?
        raise LmwSdk::LicenseManagerError.new(
          'No download_url in application response (activate license first).',
          api_error_code: 'missing_download_url',
          http_status_code: 404
        )
      end

      sdk_path = normalize_application_download_path(URI.parse(sdk_url).path)
      api_path = normalize_application_download_path(URI.parse(api_url).path)
      suffix = "/application/download/#{token}"
      unless sdk_path.end_with?(suffix) && api_path.end_with?(suffix)
        raise "Expected download path ending with #{suffix}; SDK=#{sdk_path}, API=#{api_path}"
      end
      unless sdk_path == api_path
        warn "    [info] Normalized download paths differ (SDK uses correct REST path; compare after plugin update)."
      end

      { 'sdk_download_url' => sdk_url, 'api_download_url' => api_url }
    end
  else
    puts '[skip] application download needs LMW_ACTIVATION_TOKEN (or run mutations so activate provides one)'
    stats[:skipped] += 1
  end
else
  puts '[skip] GET v2/application/{id} needs LMW_APPLICATION_ID'
end

if run_mutations && license_key
  run_test('GET v2/licenses/deactivate/{license_key}', stats) { client.licenses.deactivate(license_key) }
end

puts '--- v1 public (no consumer query auth) ---'

if license_key.nil?
  puts '[skip] v1/public/* needs LMW_LICENSE_KEY'
elsif public_key.nil?
  puts '[skip] v1/public/* — set LMW_PUBLIC_KEY (public_key + license_key + domain)'
  stats[:skipped] += 1
else
  public_core = {
    'public_key' => public_key,
    'license_key' => license_key,
    'domain' => public_domain
  }

  run_test('POST v1/public/validate', stats) { public_client.validate(public_core) }

  if run_mutations
    run_test('POST v1/public/activate', stats) { public_client.activate(public_core) }
    run_test('POST v1/public/deactivate', stats) { public_client.deactivate(public_core) }

    if runtime_activation_token
      run_test('POST v1/public/reactivate', stats) do
        public_client.reactivate(public_core.merge('token' => runtime_activation_token))
      end
    else
      puts '[skip] POST v1/public/reactivate — set LMW_ACTIVATION_TOKEN or run v2 activate first'
      stats[:skipped] += 1
    end

    run_test('POST v1/public/installed', stats) do
      public_client.installed(
        public_core.merge('product_name' => 'IntegrationRunner')
      )
    end
  else
    puts '[info] Set LMW_RUN_MUTATIONS=1 to run public activate/deactivate/reactivate/installed'
  end
end

puts '---'
puts "Passed: #{stats[:passed]}, Failed: #{stats[:failed]}, Skipped: #{stats[:skipped]}"
exit(stats[:failed].positive? ? 1 : 0)
