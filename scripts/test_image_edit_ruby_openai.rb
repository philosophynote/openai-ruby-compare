# scripts/test_image_edit_ruby_openai.rb
# frozen_string_literal: true

require_relative "shared_image_file"

require "openai"
require "json"
require "rbconfig"
require "net/http"
require "uri"

access_token = ENV["OPENAI_ACCESS_TOKEN"] || ENV["OPENAI_API_KEY"]
abort "[ERROR] OPENAI_ACCESS_TOKEN or OPENAI_API_KEY が必要です" if access_token.nil?

puts "=== ruby-openai Image Edit Test ==="
puts "Ruby version: #{RUBY_VERSION} (#{RbConfig::CONFIG['host_os']})"
puts "Gem version : #{Gem.loaded_specs['ruby-openai']&.version}"
puts "----------------------------------------------"

input_image_path = prepare_input_image
ensure_tmp_dir

OpenAI.configure do |config|
  config.access_token = access_token
  config.log_errors   = true
end

client = OpenAI::Client.new

begin
  puts "Editing image via **ruby-openai** gem..."

  response = client.images.edit(
    parameters: {
      prompt: "振袖姿にして",
      model:  "gpt-image-1",
      size:   "1024x1024",
      image:  input_image_path
      # mask: "mask.png" # 必要ならマスクも追加
    }
  )

  body = JSON.parse(response.body)
  data = body["data"]&.first

  if data.nil?
    puts "[WARN] data が空です。レスポンス全体:"
    pp body
    exit 0
  end

  url = data["url"]

  if url.nil?
    puts "[WARN] URL が取得できませんでした。data:"
    pp data
    exit 0
  end

  puts "Image URL: #{url}"

  # 生成画像をダウンロードして保存
  uri = URI.parse(url)
  res  = Net::HTTP.get_response(uri)

  if res.is_a?(Net::HTTPSuccess)
    output_path = File.join(TMP_DIR, "edited_ruby_openai.png")
    File.binwrite(output_path, res.body)
    puts "Saved edited image to: #{output_path}"
  else
    puts "[WARN] 画像のダウンロードに失敗しました: #{res.code} #{res.message}"
  end
rescue => e
  warn "[ruby-openai] Image edit failed: #{e.class} - #{e.message}"
  e.backtrace.each { |l| warn "  #{l}" }
  exit 1
end
