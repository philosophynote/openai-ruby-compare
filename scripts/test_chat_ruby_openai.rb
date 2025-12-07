# scripts/test_chat_ruby_openai.rb
# frozen_string_literal: true

require "openai"  # gem名は ruby-openai, require は "openai"

api_key = ENV["OPENAI_API_KEY"] or abort "OPENAI_API_KEY is not set"

client = OpenAI::Client.new(
  access_token: api_key
)

response = client.responses.create(
  parameters: {
    model: "gpt-5.1",
    input: [
      {
        role: "user",
        content: "テストです。1行で名前を述べて自己紹介してください。"
      }
    ]
  }
)

puts "レスポンス全体："
puts response.class
puts response.inspect

text = response.dig("output", 0, "content", 0, "text")

puts "Response:"
puts text
