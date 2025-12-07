# scripts/test_file_upload_official.rb
# frozen_string_literal: true

require_relative "shared_test_file"

require "openai"
require "pathname"
require "rbconfig"

api_key = ENV["OPENAI_API_KEY"] or abort "[ERROR] OPENAI_API_KEY が設定されていません"

puts "=== Official openai-ruby File Upload Test ==="
puts "Ruby version: #{RUBY_VERSION} (#{RbConfig::CONFIG['host_os']})"
puts "Gem version : #{Gem.loaded_specs['openai']&.version}"
puts "----------------------------------------------"

file_path = prepare_test_file

client = OpenAI::Client.new(
  api_key: api_key
)

begin
  puts "Uploading file via **official** gem..."
  response = client.files.create(
    file: Pathname.new(file_path),
    purpose: "fine-tune"
  )

  puts "\n=== Upload result (official gem) ==="
  puts "id       : #{response.id}"
  puts "filename : #{response.filename}"
  puts "purpose  : #{response.purpose}"
  puts "status   : #{response.status if response.respond_to?(:status)}"
rescue => e
  warn "[official] File upload failed: #{e.class} - #{e.message}"
  e.backtrace.each { |l| warn "  #{l}" }
  exit 1
end
