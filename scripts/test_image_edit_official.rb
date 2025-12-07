# scripts/test_image_edit_official.rb
# frozen_string_literal: true

require_relative "shared_image_file"

require "openai"
require "pathname"
require "rbconfig"
require "net/http"
require "uri"

api_key = ENV["OPENAI_API_KEY"] or abort "[ERROR] OPENAI_API_KEY が設定されていません"

puts "=== Official openai-ruby Image Edit Test ==="
puts "Ruby version: #{RUBY_VERSION} (#{RbConfig::CONFIG['host_os']})"
puts "Gem version : #{Gem.loaded_specs['openai']&.version}"
puts "----------------------------------------------"

input_image_path = prepare_input_image
ensure_tmp_dir

client = OpenAI::Client.new(
  api_key: api_key
)

begin
  puts "Editing image via **official** openai gem..."
  puts "あああ"
  image_part = OpenAI::FilePart.new(
    File.read(input_image_path),
    content_type: "image/jpeg",
    filename: "IMG_0942.jpeg"
  )

  edited = client.images.edit(
    prompt: "振袖姿にして",
    model: "gpt-image-1",
    size:  "1024x1024",
    image: image_part
  )

  first = edited.data.first
  url =
    if first.respond_to?(:url)
      first.url
    elsif first.respond_to?(:b64_json)
      nil # b64_json の場合は別途処理を書く
    else
      nil
    end

  if url.nil?
    puts "[WARN] URL が取得できませんでした。レスポンスをそのまま表示します。"
    p first
    exit 0
  end

  puts "Image URL: #{url}"

  # 生成画像をダウンロードして保存
  uri = URI.parse(url)
  res  = Net::HTTP.get_response(uri)

  if res.is_a?(Net::HTTPSuccess)
    output_path = File.join(TMP_DIR, "edited_official.png")
    File.binwrite(output_path, res.body)
    puts "Saved edited image to: #{output_path}"
  else
    puts "[WARN] 画像のダウンロードに失敗しました: #{res.code} #{res.message}"
  end
rescue => e
  warn "[official] Image edit failed: #{e.class} - #{e.message}"
  e.backtrace.each { |l| warn "  #{l}" }
  exit 1
end
