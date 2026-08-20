# 🛡️ License Manager for WooCommerce (Pro) SDK

**The Ultimate Ruby Licensing Engine for SaaS, Cloud, and Custom Software.**
Stop building custom Licensing APIs. This framework-agnostic SDK is the native Ruby bridge between your application and your [License Manager for WooCommerce (Pro)](https://licensemanager.at/pricing/) backend.

<div align="center">

[![SDK Version](https://img.shields.io/badge/Release-v1.0.0-blue.svg?style=for-the-badge)](https://licensemanager.at/)
[![Platform](https://img.shields.io/badge/Platform-Ruby%202.7%2B-green.svg?style=for-the-badge)](https://licensemanager.at/)
[![Commercial](https://img.shields.io/badge/Monetization-SaaS%20Ready-gold.svg?style=for-the-badge)](https://licensemanager.at/pricing/)

</div>

---

## 🚀 Accelerate Your Software Monetization
If you are building a SaaS, cloud service, or custom software, your focus should be on your product—not building complex REST API integrations for licensing.

This SDK provides native Ruby access to the [License Manager for WooCommerce (Pro)](https://licensemanager.at/pricing/) ecosystem. Integrate robust activation, validation, update, and download management into your software in minutes.

### 🛡️ Why Choose This SDK?
- **Zero API Manual Coding**: REST endpoints are mapped to simple Ruby methods.
- **Framework Agnostic**: Works with Rails, Sinatra, background workers, CLIs, and standalone Ruby applications.
- **Secure Client API**: Distributed applications can use the public API without shipping WooCommerce consumer secrets.
- **Enterprise Ready**: Designed for license management and multi-tier SaaS fulfillment.

---

## 💎 Professional API Support Matrix
This SDK provides native coverage for the License Manager for WooCommerce (Pro) REST APIs.

### 🔑 Core Licensing
| Feature | SDK Method | API Endpoint |
| :--- | :--- | :--- |
| **List Licenses** | `client.licenses.list(params)` | `GET /licenses` |
| **Retrieve License** | `client.licenses.get(key)` | `GET /licenses/{key}` |
| **Create License** | `client.licenses.create(data)` | `POST /licenses` |
| **Update License** | `client.licenses.update(key, data)` | `PUT /licenses/{key}` |
| **Delete License** | `client.licenses.delete(key)` | `DELETE /licenses/{key}` |
| **Activate License** | `client.licenses.activate(key)` | `GET /licenses/activate/{key}` |
| **Reactivate License** | `client.licenses.reactivate(key, params)` | `GET /licenses/activate/{key}` |
| **Deactivate License** | `client.licenses.deactivate(key)` | `GET /licenses/deactivate/{key}` |
| **Validate License** | `client.licenses.validate(key)` | `GET /licenses/validate/{key}` |

### ⚙️ License Generators
| Feature | SDK Method | API Endpoint |
| :--- | :--- | :--- |
| **List Generators** | `client.generators.list(params)` | `GET /generators` |
| **Retrieve Generator** | `client.generators.get(id)` | `GET /generators/{id}` |
| **Create Generator** | `client.generators.create(data)` | `POST /generators` |
| **Update Generator** | `client.generators.update(id, data)` | `PUT /generators/{id}` |
| **Delete Generator** | `client.generators.delete(id)` | `DELETE /generators/{id}` |
| **Generate Keys (Pro)** | `client.generators.generate(id, data)` | `POST /generators/{id}/generate` |

### 🚀 Merchant & SaaS (Pro)
| Feature | SDK Method | API Endpoint |
| :--- | :--- | :--- |
| **Customer Licenses** | `client.customers.get_licenses(id)` | `GET /customers/{id}/licenses` |
| **Products/Ping** | `client.products.ping(data)` | `POST /products/ping` |
| **Products/Update** | `client.products.update(key)` | `GET /products/update/{key}` |
| **Download Products** | `client.products.download_url(key)` | `GET /products/download/latest/{key}` |
| **Retrieve Application** | `client.applications.get(id, params)` | `GET /application/{id}` |
| **Download Application** | `client.applications.download_url(id, token)` | Signed application download URL |

### 🌐 Public Client API
| Feature | SDK Method | API Endpoint |
| :--- | :--- | :--- |
| **Activate** | `public_client.activate(body)` | `POST /wp-json/lmfwc/v1/public/activate` |
| **Reactivate** | `public_client.reactivate(body)` | `POST /wp-json/lmfwc/v1/public/reactivate` |
| **Deactivate** | `public_client.deactivate(body)` | `POST /wp-json/lmfwc/v1/public/deactivate` |
| **Validate** | `public_client.validate(body)` | `POST /wp-json/lmfwc/v1/public/validate` |
| **Installed Check** | `public_client.installed(body)` | `POST /wp-json/lmfwc/v1/public/installed` |

---

## 💎 The Revenue Model: Free SDK + Pro Engine
The SDK is your client-side tool to bundle with your software. To serve as the merchant backend, you **must** have the Pro Engine.

| Phase | **Client SDK (This Free Repo)** | **Pro Engine (Your WooCommerce Store)** |
| :--- | :--- | :--- |
| **Purpose** | Connects your Ruby application to your store. | Handles orders, payments, and keys. |
| **Availability** | Free for developers. | **[Purchase Required Here](https://licensemanager.at/pricing/)** |

---

## 📦 3-Minute Developer Quick Start

### Step 1: Install the SDK
The SDK supports **Ruby 2.7** or newer and uses Ruby's standard `net/http` and `json` libraries:

```bash
gem install lmw-sdk-ruby
```

Alternatively, add it to your `Gemfile`:

```ruby
gem 'lmw-sdk-ruby', git: 'https://github.com/YOUR_ORG/lmw-sdk-ruby.git'
```

Then run:

```bash
bundle install
```

### Step 2: Initialize the client
Create the client with credentials stored in environment variables:

```ruby
require 'lmw_sdk'

client = LmwSdk::LicenseManagerClient.new(
  store_url: ENV['LMW_STORE_URL'],
  consumer_key: ENV['LMW_CONSUMER_KEY'],
  consumer_secret: ENV['LMW_CONSUMER_SECRET']
)
```

### 3. Basic Activation Pattern
```ruby
begin
  result = client.licenses.activate('ABCD-1234-EFGH-5678')
  # Store the activation token from result for future validation.
rescue LmwSdk::LicenseManagerError => error
  puts "Error: #{error.api_error_message}"
end
```

Successful calls return parsed JSON as a `Hash` or `Array`. Failures raise `LmwSdk::LicenseManagerError`.

---

## 🏗️ Application Integration

### Rails, Sinatra, and Server-side Applications
Use the Pro REST API with WooCommerce `consumer_key` and `consumer_secret` credentials stored in environment variables, encrypted configuration, or a secrets manager.

### Desktop, Mobile, and Distributed Software
Use the separate public client API with the product public key. Never ship the WooCommerce consumer secret in end-user software.

```ruby
require 'lmw_sdk'

public_client = LmwSdk::LicenseManagerPublicClient.new(
  store_url: ENV['LMW_STORE_URL']
)

result = public_client.validate(
  'public_key' => ENV['LMW_PUBLIC_KEY'],
  'license_key' => 'ABCD-1234-EFGH-5678',
  'domain' => 'my-app.example.com'
)
```

---

## 🚀 Get the Pro Merchant Engine Today
Unlock 100% of the SDK's power by upgrading to the Pro edition of License Manager for WooCommerce.

<p align="center">
  <a href="https://licensemanager.at/pricing/">
    <img src="https://img.shields.io/badge/UPGRADE_TO_PRO_BACKEND-7e22ce?style=for-the-badge&logo=wordpress" alt="Buy License Manager for WooCommerce Pro" height="60">
  </a>
</p>

<p align="center">
  <a href="https://licensemanager.at/">Live Demo</a> • 
  <a href="https://licensemanager.at/docs/">Official Documentation</a> • 
  <a href="https://licensemanager.at/contact/">Premium Support</a>
</p>

---
**Standard for Modern Software Monetization.** Native Ruby. 0% Commission. Total Control.
