# scripts/test_file_upload_ruby_openai.rb
# frozen_string_literal: true

require_relative "shared_test_file"

require "openai"
require "json"
require "rbconfig"

access_token = ENV["OPENAI_ACCESS_TOKEN"] || ENV["OPENAI_API_KEY"]
abort "[ERROR] OPENAI_ACCESS_TOKEN or OPENAI_API_KEY が必要です" if access_token.nil?

puts "=== ruby-openai File Upload Test ==="
puts "Ruby version: #{RUBY_VERSION} (#{RbConfig::CONFIG['host_os']})"
puts "Gem version : #{Gem.loaded_specs['ruby-openai']&.version}"
puts "----------------------------------------------"

file_path = prepare_test_file

OpenAI.configure do |config|
  config.access_token = access_token
  config.log_errors   = true
end

client = OpenAI::Client.new

begin
  puts "Uploading file via **ruby-openai** gem..."
  response = client.files.upload(
    parameters: {
      file: file_path,
      purpose: "fine-tune"
    }
  )

  body = JSON.parse(response.body)

  puts "\n=== Upload result (ruby-openai gem) ==="
  puts "id       : #{body['id']}"
  puts "filename : #{body['filename']}"
  puts "purpose  : #{body['purpose']}"
  puts "status   : #{body['status']}" if body.key?("status")
rescue => e
  warn "[ruby-openai] File upload failed: #{e.class} - #{e.message}"
  e.backtrace.each { |l| warn "  #{l}" }
  exit 1
end
