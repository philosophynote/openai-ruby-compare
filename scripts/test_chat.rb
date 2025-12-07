# scripts/test_chat.rb
# frozen_string_literal: true
client_type = ENV.fetch("OPENAI_CLIENT_TYPE", "official")
api_key     = ENV.fetch("OPENAI_API_KEY")

puts "=== Ruby OpenAI SDK Comparison Test ==="
puts "Client type : #{client_type}"
puts "Ruby version: #{RUBY_VERSION}"
puts "----------------------------------------"

case client_type
when "official"
  # Official SDK: openai/openai-ruby
  #   gem "openai", "~> 0.36.1" をインストールしている前提
  require "openai"

  client = OpenAI::Client.new(
    api_key: api_key # READMEのデフォルトに合わせる:contentReference[oaicite:1]{index=1}
  )

  puts "Sending request via **official** openai gem..."
  response = client.responses.create(
    model: :"gpt-4.1-mini",
    input: [
      { role: :user,
        content: "Rubyからの疎通テストです。1行で短く自己紹介してください。" }
    ]
  )

  # 公式SDKは型付きオブジェクトなのでメソッドでたどる
  text =
    begin
      response.output.first.content.first.text
    rescue StandardError
      nil
    end

  puts "Response text:"
  puts(text || response.inspect)

when "community"
  # Community SDK: alexrudall/ruby-openai
  #   gem "ruby-openai" をインストールしている前提
  require "openai"

  client = OpenAI::Client.new(
    access_token: api_key,
    log_errors: true
  )

  puts "Sending request via **ruby-openai** gem..."
  response = client.responses.create(
    parameters: {
      model: "gpt-4.1-mini",
      input: [
        {
          role: "user",
          content: "Rubyからの疎通テストです。1行で短く自己紹介してください。"
        }
      ]
    }
  )

  # ruby-openai は生の Hash を返す
  text = response.dig("output", 0, "content", 0, "text")

  puts "Response text:"
  puts(text || response.inspect)

else
  warn "Unknown OPENAI_CLIENT_TYPE=#{client_type.inspect} (use 'official' or 'community')"
  exit 1
end
